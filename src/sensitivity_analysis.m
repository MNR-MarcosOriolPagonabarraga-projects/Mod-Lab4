%% 1. Configuration
modelName = 'LungModelValidation'; % Check if yours is named differently (e.g. _2023b)
Tsim = 200;          % Simulation time (seconds)
perturbation = 0.20; % 20% increase (Delta P / P = 0.2)

% Ventilator Parameters
Pao_amp = 8;
freq = 1; 
omega = 2*pi*freq;
Po = 0; 

% Parameter Definitions (Names and Nominal Values)
paramNames = {'Rc', 'Rp', 'Cs', 'Cl', 'Cw'};
nomValues  = [1.0,  0.5,  0.005, 0.2,  0.2 ];

%% 2. Nominal Simulation (Baseline)
% Set all parameters to nominal in the Workspace
Rc = nomValues(1);
Rp = nomValues(2);
Cs = nomValues(3);
Cl = nomValues(4);
Cw = nomValues(5);

fprintf('Running Nominal Simulation...\n');
outNom = sim(modelName, [0 Tsim]);

% Extract Nominal Data
t_nom = outNom.tout;
q_nom = outNom.Q.Data;

% Calculate Nominal Y (Steady State Amplitude)
Y_nom = compute_Y_from_Q(outNom.Q); 
fprintf('Nominal Y (Amplitude): %.4f\n\n', Y_nom);

%% 3. Sensitivity Loop
% Initialize results table
results = table('Size',[5,4], ...
    'VariableTypes',{'string','double','double','double'}, ...
    'VariableNames',{'Parameter','Nominal_Y','New_Y','Sensitivity_Percent'});

% Prepare a figure for the difference plots
figDiff = figure('Name', 'Signal Differences', 'Color', 'w');

for i = 1:length(paramNames)
    % Reset all to nominal first
    Rc = nomValues(1); Rp = nomValues(2); Cs = nomValues(3); 
    Cl = nomValues(4); Cw = nomValues(5);
    
    % Perturb ONLY the current parameter
    currentParam = paramNames{i};
    nominalVal   = nomValues(i);
    newVal       = nominalVal * (1 + perturbation);
    
    eval([currentParam ' = newVal;']); 
    
    % Run Simulation
    fprintf('Simulating perturbation for %s (Val: %.4f -> %.4f)...\n', currentParam, nominalVal, newVal);
    outPert = sim(modelName, [0 Tsim]);
    
    % Extract Perturbed Data
    t_pert = outPert.tout;
    q_pert = outPert.Q.Data;
    
    % Calculate New Y
    Y_new = compute_Y_from_Q(outPert.Q);
    
    % Calculate Sensitivity
    S_percent = CalcSensitivity(nominalVal, newVal, Y_nom, Y_new);
    
    % Store Results
    results.Parameter(i) = currentParam;
    results.Nominal_Y(i) = Y_nom;
    results.New_Y(i)     = Y_new;
    results.Sensitivity_Percent(i) = S_percent;
    
    % PLOTTING THE DIFFERENCE
    % Since time steps might vary slightly with variable step solvers, 
    % we interpolate q_pert to match t_nom for accurate subtraction.
    if length(t_nom) ~= length(t_pert) || any(t_nom ~= t_pert)
        q_pert_interp = interp1(t_pert, q_pert, t_nom, 'linear');
        diff_signal = q_nom - q_pert_interp;
    else
        diff_signal = q_nom - q_pert;
    end
    
    % Plot in the subplot
    figure(figDiff);
    subplot(2,3,i);
    
    plot_indices = t_nom > (Tsim - 5);
    plot(t_nom(plot_indices), diff_signal(plot_indices), 'r', 'LineWidth', 1.5);
    
    title(['\Delta Q for \Delta ' currentParam]);
    xlabel('Time (s)');
    ylabel('Difference (L/s)');
    grid on;
    xlim([Tsim-5, Tsim]);
end

saveas(gcf, 'report/img/params_diff.png')

%% Display and Plot Summary
disp('------------------------------------------------');
disp('SENSITIVITY ANALYSIS RESULTS');
disp('------------------------------------------------');
disp(results);

% Identify Max and Min
[maxS, maxIdx] = max(results.Sensitivity_Percent);
[minS, minIdx] = min(results.Sensitivity_Percent);

fprintf('Highest Sensitivity: %s (%.2f%%)\n', results.Parameter(maxIdx), maxS);
fprintf('Lowest Sensitivity:  %s (%.2f%%)\n', results.Parameter(minIdx), minS);

% Bar plot for sensitivity comparison
figure('Name', 'Sensitivity Bar Chart', 'Color', 'w');
bar(results.Sensitivity_Percent);
xticklabels(results.Parameter);
ylabel('Sensitivity (%)');
title('Parameter Sensitivity Comparison');
grid on;

saveas(gcf, "report/img/params_sensitivity.png");