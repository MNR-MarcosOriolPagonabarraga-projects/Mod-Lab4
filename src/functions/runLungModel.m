function sim_out = runLungModel(modelName, params)

    simIn = Simulink.SimulationInput(modelName);

    paramNames = fieldnames(params);
    for i = 1:numel(paramNames)
        fieldName = paramNames{i};
        value = params.(fieldName);
        simIn = simIn.setVariable(fieldName, value);
    end

    sim_out = sim(simIn);

end