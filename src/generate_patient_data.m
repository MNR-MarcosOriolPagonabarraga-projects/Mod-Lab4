clc; clear; close all;

% Nominal Parameters
modelName = 'LungModel'; 
params.Rc = 1.0;      
params.Rp = 0.5;    
params.Cs = 0.005;  
params.Cl = 0.2;    
params.Cw = 0.2;    

% Simulation Settings
Fs = 100;               % (Hz)
num_breaths = 2000;

%% Patient States 
% State A: Rest (Normal breathing)
% ~15 bpm = 0.25 Hz.
stateA.name = 'Rest';
stateA.bpm = 15;
stateA.freq = stateA.bpm / 60; 
stateA.amp = 5; 
stateA.Tsim = num_breaths / stateA.freq;

% State B: Exercise (Increased frequency and amplitude)
% ~30-40 bpm. Higher pressure required.
stateB.name = 'Exercise';
stateB.bpm = 40;
stateB.freq = stateB.bpm / 60;
stateB.amp = 10;
stateB.Tsim = num_breaths / stateB.freq;

states = [stateA, stateB];

%% 3. Simulation Loop
figure('Name', 'Patient States Preview', 'Color', 'w');

for i = 1:length(states)
    st = states(i);
    fprintf('Simulating %s State: %d bpm, %.1f cmH2O (%d seconds)...\n', ...
        st.name, st.bpm, st.amp, ceil(st.Tsim));
    
    % Generate Input Signal
    t = 0:1/Fs:st.Tsim;
    Pao_signal = st.amp * sin(2*pi*st.freq*t);
    
    % Run Simulation
    simOut = runSimWithInput(modelName, params, t, Pao_signal);
    Q_data = simOut.yout{1}.Values.Data;
    Q_time = simOut.yout{1}.Values.Time;


    % Save Data 
    filename = sprintf('data_%s.mat', st.name);
    save(filename, 't', 'Pao_signal', 'Q_time', 'Q_data', 'params', 'st');
    
    % 10-second window to verify behavior
    subplot(2,1,i);
    plot_idx = t <= 15; % Look at first 15 seconds
    yyaxis left
    plot(t(plot_idx), Pao_signal(plot_idx), 'b', 'LineWidth', 1.5);
    ylabel('P_{ao} (cmH_2O)');
    
    yyaxis right
    % Align Q vectors if size mismatch due to variable step (interp usually handled by runSim but safe to check)
    if length(Q_time) ~= length(t)
        Q_plot = interp1(Q_time, Q_data, t(plot_idx));
    else
        Q_plot = Q_data(plot_idx);
    end
    plot(t(plot_idx), Q_plot, 'r--', 'LineWidth', 1.5);
    ylabel('Flow Q (L/s)');
    
    title(sprintf('%s (%d bpm)', st.name, st.bpm));
    xlabel('Time (s)');
    legend('Input P_{ao}', 'Output Q');
    grid on;
end

saveas(gcf, 'report/img/rest_vs_exercise.png')