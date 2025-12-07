clear; clc; close all;

%% Parámetros del modelo 
Rc = 1.0;      % [cmH2O�s/L]  Resistencia central
Rp = 0.5;      % [cmH2O�s/L]  Resistencia perif�rica
Cs = 0.005;    % [L/cmH2O]    Compliance shunt
Cl = 0.2;      % [L/cmH2O]    Compliance pulmonar
Cw = 0.2;      % [L/cmH2O]    Compliance caja tor�cica

%% Par�metros del ventilador (Sine Wave = Pao(t))
bpm   = 12;             % respiraciones por minuto (puedes cambiarlo)
Pao_amp  = 5;          % amplitud de la presi�n [cmH2O]
Pao_bias = 0;           % presi�n de base [cmH2O]
omega = 2*pi*bpm/60;    % frecuencia en rad/s  -> ponerla en "Frequency" del Sine Wave


