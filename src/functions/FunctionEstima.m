function fun_opt = FunctionEstima(param_to_estimate)
    % control parameters
    startT=0
    stopT= ???
    f=???
    %Parameter values
    Rc_estim=param_to_estimate;???
    %Real system
    Rc =
    Rp=
    Cs=
    CL=
    Cw=
    % simulate model & obtain the final value of the cost function:
    simopt = simset('solver','???','SrcWorkspace','Current');
    [time,stateVar,errorRespiratorymodel]=sim('RealSystem&Model',[startT,stopT],simopt);
    h=figure
    plot(time,errorRespiratorymodel); hold on;
    title('object function evolution')
    xlabel('simulation time')
    ylabel('object function(%)')
    length_error=length(errorRespiratorymodel);
    fun_opt=errorRespiratorymodel(length_error)
end