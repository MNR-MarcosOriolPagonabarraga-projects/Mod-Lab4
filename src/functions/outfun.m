function stop = outfun(C, optimValues, state)
    stop = false;
    hold on;
    optimValues
    plot(C,'.');
    drawnow;