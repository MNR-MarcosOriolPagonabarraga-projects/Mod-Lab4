clc; clear; close all;

modelName = 'LungModel'; 
Fs = 100;
Tsim = 10; 
t = 0:1/Fs:Tsim; % time vector

% Input Signal
Pao_amp = 5; 
freq = 15/60; 
Pao_signal = Pao_amp * sin(2*pi*freq*t);

% Real Patient
RealParams.Rc = 1.0; 
RealParams.Rp = 0.5; 
RealParams.Cl = 0.2;
RealParams.Cs = 0.005; 
RealParams.Cw = 0.2;

% Simulation
simReal = runSimWithInput(modelName, RealParams, t, Pao_signal);

raw_time = simReal.yout{1}.Values.Time;
raw_data = simReal.yout{1}.Values.Data;
Q_real = interp1(raw_time, raw_data, t, 'linear', 0); 

% Optimization Setup
InitialGuess_Rc = 0.2; 
param_to_estimate = 'Rc';

options = optimset('Display','iter', ...
                   'TolX', 1e-3, ...
                   'TolFun', 1e-3, ...
                   'PlotFcns', @optimplotfval); 

% Run Optimization (fminsearch)
tic;
[Est_Rc, fval, exitflag, output] = fminsearch(@(x) cost_function(x, param_to_estimate, RealParams, modelName, t, Pao_signal, Q_real), InitialGuess_Rc, options);
elapsed_time = toc;

% Results
fprintf('\n--- RESULTS ---\n');
fprintf('Target Rc: %.4f\n', RealParams.Rc);
fprintf('Estimated Rc: %.4f\n', Est_Rc);
fprintf('Final Cost: %.6f\n', fval);
fprintf('Iterations: %d\n', output.iterations);
fprintf('Time: %.2f s\n', elapsed_time);

%% Signal Verification Plot

EstParams = RealParams;
EstParams.(param_to_estimate) = Est_Rc;
simEst = runSimWithInput(modelName, EstParams, t, Pao_signal);

% Interpolate estimate
Q_est_raw = simEst.yout{1}.Values.Data;
Q_est_time = simEst.yout{1}.Values.Time;
Q_est = interp1(Q_est_time, Q_est_raw, t, 'linear', 0);

figure('Name', 'Final Fit', 'Color', 'w');
plot(t, Q_real, 'k', 'LineWidth', 1.5); hold on;
plot(t, Q_est, 'r--', 'LineWidth', 1.5);
legend('Real Patient', 'Estimated Model');
title(sprintf('Fit Comparison (Rc_{est} = %.3f)', Est_Rc));
xlabel('Time (s)'); ylabel('Flow Q (L/s)');
grid on;

if ~exist('report/img', 'dir'), mkdir('report/img'); end
saveas(gcf, 'report/img/estimation_result.png');

%% Cost Function
function cost = cost_function(x, paramName, baseParams, modelName, t, input, y_real_fixed)
    % Update Parameter
    currentParams = baseParams;
    currentParams.(paramName) = x;
    
    % Run Simulation
    simOut = runSimWithInput(modelName, currentParams, t, input);
    y_model_raw = simOut.yout{1}.Values.Data;
    t_model_raw = simOut.yout{1}.Values.Time;
    
    % match 't'
    y_model_fixed = interp1(t_model_raw, y_model_raw, t, 'linear', 0);
    
    y_real_col = y_real_fixed(:);
    y_model_col = y_model_fixed(:);
    
    % Calculate Cost
    numerator = sum((y_real_col - y_model_col).^2);
    denominator = sum(y_real_col.^2);
    
    if denominator == 0
        cost = 1e9;
    else
        cost = (numerator / denominator) * 10;
    end
    
end