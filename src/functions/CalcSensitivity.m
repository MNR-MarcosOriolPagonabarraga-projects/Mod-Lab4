function [sensitivity, diff] = CalcSensitivity(p1,p2, y1, y2)
    diff = y1 - y2;
    sensitivity = 100 * abs( (y1 - y2) / y1 ) / ((p1 - p2)/p1);
end