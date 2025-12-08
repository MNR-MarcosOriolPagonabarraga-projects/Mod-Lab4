function fun_opt = FunctionEstima(param_to_estimate)
    % control parameters
    startT=0;
    stopT=10;

    Rc=param_to_estimate;

    % simulate model & obtain the final value of the cost function:
    simopt = simset('SrcWorkspace','Current');
    [time,~,errorRespiratorymodel]=sim('LungModel',[startT,stopT],simopt);
    h=figure
    plot(time,errorRespiratorymodel); hold on;
    title('object function evolution')
    xlabel('simulation time')
    ylabel('object function(%)')
    length_error=length(errorRespiratorymodel);
    fun_opt=errorRespiratorymodel(length_error)
end