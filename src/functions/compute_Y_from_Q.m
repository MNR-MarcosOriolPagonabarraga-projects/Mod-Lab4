function Y = compute_Y_from_Q(Q)
    % Q: estructura con Q.time y Q.signals.values
    t = Q.time;
    y = Q.Data;
   
    % Tomar solo la segunda mitad del tiempo (régimen estacionario)
    t_start = t(1) + (t(end)-t(1))/2;
    idx = t >= t_start;
   
    y_ss = y(idx);
    Y = (max(y_ss) - min(y_ss))/2;   % amplitud
end