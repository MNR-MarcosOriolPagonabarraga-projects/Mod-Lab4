%% Step7_ParameterEstimation.m
% Implements Exercise 7: Parameter Estimation of Rc
clc; clear; close all;

% 1. Setup Simulation Environment
modelName = 'LungModel'; 
Fs = 100;
Tsim = 10; 
t = 0:1/Fs:Tsim; % Target time vector (fixed step)

% Input Signal (Resting State)
Pao_amp = 5; 
freq = 15/60; 
Pao_signal = Pao_amp * sin(2*pi*freq*t);

% 2. Define "Real Patient" (Target)
RealParams.Rc = 1.0; 
RealParams.Rp = 0.5; RealParams.Cs = 0.005; 
RealParams.Cl = 0.2; RealParams.Cw = 0.2;

fprintf('Generating Real Patient Data (Target Rc = %.2f)...\n', RealParams.Rc);
simReal = runSimWithInput(modelName, RealParams, t, Pao_signal);

% --- FIX: Interpolate Real Data to match 't' immediately ---
% This ensures Q_real is exactly the same length as 't' for plotting and math
raw_time = simReal.yout{1}.Values.Time;
raw_data = simReal.yout{1}.Values.Data;
Q_real = interp1(raw_time, raw_data, t, 'linear', 0); 

% 3. Optimization Setup
InitialGuess_Rc = 0.2; 
param_to_estimate = 'Rc';

options = optimset('Display','iter', ...
                   'TolX', 1e-3, ...
                   'TolFun', 1e-3, ...
                   'PlotFcns', @optimplotfval); 

% 4. Run Optimization (fminsearch)
fprintf('\nStarting Optimization starting from Rc = %.2f...\n', InitialGuess_Rc);
tic;
% Pass the interpolated Q_real and fixed t
[Est_Rc, fval, exitflag, output] = fminsearch(@(x) cost_function(x, param_to_estimate, RealParams, modelName, t, Pao_signal, Q_real), InitialGuess_Rc, options);
elapsed_time = toc;

% 5. Results
fprintf('\n--- RESULTS ---\n');
fprintf('Target Rc: %.4f\n', RealParams.Rc);
fprintf('Estimated Rc: %.4f\n', Est_Rc);
fprintf('Final Cost: %.6f\n', fval);
fprintf('Iterations: %d\n', output.iterations);
fprintf('Time: %.2f s\n', elapsed_time);

% 6. Signal Verification Plot
EstParams = RealParams;
EstParams.(param_to_estimate) = Est_Rc;
simEst = runSimWithInput(modelName, EstParams, t, Pao_signal);

% Interpolate estimate for clean plotting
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
    
    try
        % Run Simulation
        simOut = runSimWithInput(modelName, currentParams, t, input);
        y_model_raw = simOut.yout{1}.Values.Data;
        t_model_raw = simOut.yout{1}.Values.Time;
        
        % Interpolate Model Output to match 't' (and thus y_real_fixed)
        y_model_fixed = interp1(t_model_raw, y_model_raw, t, 'linear', 0);
        
        % Force column vectors for math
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
        
    catch
        cost = 1e9; % Penalty if simulation fails
    end
end