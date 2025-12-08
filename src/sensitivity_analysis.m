%% Sensitivity Analysis with runSimWithInput
clc; clear; close all;

% 1. Configuration
modelName = 'LungModel'; % Ensure this matches your .slx file name
Tsim = 200;
perturbation = 0.20; 

% Ventilator Signal Generation
Pao_amp = 8;
freq = 1; 
Fs = 100;
t = 0:1/Fs:Tsim;
Pao_signal = Pao_amp * sin(2*pi*freq*t);

% Parameter Definitions
paramNames = {'Rc', 'Rp', 'Cs', 'Cl', 'Cw'};
nomValues  = [1.0,  0.5,  0.005, 0.2,  0.2 ];

%% 2. Nominal Simulation
fprintf('Running Nominal Simulation...\n');
paramsNom = cell2struct(num2cell(nomValues), paramNames, 2);

% Run Sim
outNom = runSimWithInput(modelName, paramsNom, t, Pao_signal);

% Extract Data
% Assuming Output is 'yout' Dataset. Adjust index {1} if multiple outports.
q_nom = outNom.yout{1}.Values.Data;
t_nom = outNom.yout{1}.Values.Time;

% Compute Y (Steady State Amplitude)
% Create struct compatible with your function
Q_struct_nom.time = t_nom;
Q_struct_nom.Data = q_nom;
Y_nom = compute_Y_from_Q(Q_struct_nom);

fprintf('Nominal Y (Amplitude): %.4f\n\n', Y_nom);

%% 3. Sensitivity Loop
results = table('Size',[5,4], 'VariableTypes',{'string','double','double','double'}, ...
    'VariableNames',{'Parameter','Nominal_Y','New_Y','Sensitivity_Percent'});

figDiff = figure('Name', 'Signal Differences', 'Color', 'w');

for i = 1:length(paramNames)
    currentParam = paramNames{i};
    nominalVal   = nomValues(i);
    newVal       = nominalVal * (1 + perturbation);
    
    % Update Parameters
    paramsPert = paramsNom;
    paramsPert.(currentParam) = newVal;
    
    % Run Simulation
    fprintf('Simulating perturbation for %s (%.4f -> %.4f)...\n', currentParam, nominalVal, newVal);
    outPert = runSimWithInput(modelName, paramsPert, t, Pao_signal);
    
    % Extract Data
    q_pert = outPert.yout{1}.Values.Data;
    t_pert = outPert.yout{1}.Values.Time;
    
    % Compute New Y
    Q_struct_pert.time = t_pert;
    Q_struct_pert.Data = q_pert;
    Y_new = compute_Y_from_Q(Q_struct_pert);
    
    % Calculate Sensitivity
    S_percent = CalcSensitivity(nominalVal, newVal, Y_nom, Y_new);
    
    % Store Results
    results.Parameter(i)           = currentParam;
    results.Nominal_Y(i)           = Y_nom;
    results.New_Y(i)               = Y_new;
    results.Sensitivity_Percent(i) = S_percent;
    
    % Plot Difference
    % Interpolate to ensure time vectors match for subtraction
    if length(t_nom) ~= length(t_pert) || any(t_nom ~= t_pert)
        q_pert_interp = interp1(t_pert, q_pert, t_nom, 'linear');
        diff_signal = q_nom - q_pert_interp;
    else
        diff_signal = q_nom - q_pert;
    end
    
    figure(figDiff);
    subplot(2,3,i);
    % Plot last 5 seconds
    plot_idx = t_nom > (Tsim - 5);
    plot(t_nom(plot_idx), diff_signal(plot_idx), 'r', 'LineWidth', 1.5);
    title(['\Delta Q for \Delta ' currentParam]);
    xlabel('Time (s)'); ylabel('Diff (L/s)'); grid on;
    xlim([Tsim-5, Tsim]);
end

% Check dir exists
if ~exist('report/img', 'dir'), mkdir('report/img'); end
saveas(gcf, 'report/img/params_diff.png');

%% Summary
disp('------------------------------------------------');
disp(results);
[maxS, maxIdx] = max(results.Sensitivity_Percent);
[minS, minIdx] = min(results.Sensitivity_Percent);
fprintf('Highest Sensitivity: %s (%.2f%%)\n', results.Parameter(maxIdx), maxS);
fprintf('Lowest Sensitivity:  %s (%.2f%%)\n', results.Parameter(minIdx), minS);

figure('Name', 'Sensitivity Bar Chart', 'Color', 'w');
bar(results.Sensitivity_Percent);
xticklabels(results.Parameter);
ylabel('Sensitivity (%)'); title('Parameter Sensitivity Comparison'); grid on;
saveas(gcf, "report/img/params_sensitivity.png");
