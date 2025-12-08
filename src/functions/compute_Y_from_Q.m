function Y = compute_Y_from_Q(Q)
    t = Q.time;
    y = Q.Data;
   
    t_start = t(1) + (t(end)-t(1))/2;
    idx = t >= t_start;
   
    y_ss = y(idx);
    Y = (max(y_ss) - min(y_ss))/2;
end