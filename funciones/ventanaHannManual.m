function w = ventanaHannManual(N)
%VENTANAHANNMANUAL Ventana Hann sin llamar hann/hanning.
    if N <= 1
        w = ones(1,N);
    else
        n = 0:N-1;
        w = 0.5 - 0.5*cos(2*pi*n/(N-1));
    end
end
