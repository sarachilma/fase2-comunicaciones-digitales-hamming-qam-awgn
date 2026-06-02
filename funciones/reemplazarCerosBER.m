function y = reemplazarCerosBER(x, minVal)
%REEMPLAZARCEROSBER Evita ceros en escala logaritmica.
    y = x;
    y(y == 0) = minVal;
end
