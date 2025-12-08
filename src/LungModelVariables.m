clear; clc; close all;

%% Model Parameters
Rc = 1.0;      % [cmH2O�s/L] 
Rp = 0.5;      % [cmH2O�s/L]  
Cs = 0.005;    % [L/cmH2O]
Cl = 0.2;      % [L/cmH2O] 
Cw = 0.2;      % [L/cmH2O]

%% Ventilator Parameters (Sine Wave = Pao(t))
bpm   = 12;             % brethings per minute
Pao_amp  = 5;           % pression amplitude [cmH2O]
Pao_bias = 0;           % base pressure [cmH2O]
omega = 2*pi*bpm/60;    % frequency in rad/s


