function simOut = runSimWithInput(modelName, params, time, inputSignal)
    % Create SimulationInput object
    simIn = Simulink.SimulationInput(modelName);
    
    % Set Parameters
    paramFields = fieldnames(params);
    for k = 1:numel(paramFields)
        simIn = simIn.setVariable(paramFields{k}, params.(paramFields{k}));
    end
    
    % Set External Input
    u = timeseries(inputSignal', time');
    ds = Simulink.SimulationData.Dataset();
    ds = ds.addElement(u, 'In1'); % 'In1' must match the Inport block name in Simulink
    
    % Assign the dataset to the SimulationInput object
    simIn = simIn.setExternalInput(ds);
    
    % Set Simulation Duration
    simIn = simIn.setModelParameter('StopTime', num2str(time(end)));
    
    simOut = sim(simIn);
end