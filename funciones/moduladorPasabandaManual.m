function [s, t] = moduladorPasabandaManual(xbb, cfg)
%MODULADORPASABANDAMANUAL Envolvente compleja -> senal real pasabanda.
    N = numel(xbb);
    t = (0:N-1) / cfg.fsWave;
    I = real(xbb);
    Q = imag(xbb);
    s = sqrt(2) * (I .* cos(2*pi*cfg.fc*t) - Q .* sin(2*pi*cfg.fc*t));
end
