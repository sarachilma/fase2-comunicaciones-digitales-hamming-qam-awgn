function [f, psdDb] = espectroManual(x, Fs)
%ESPECTROMANUAL Calcula PSD normalizada usando FFT y ventana Hann manual.
    Nfft = 2^floor(log2(min(32768, numel(x))));
    if Nfft < 1024
        Nfft = 2^nextpow2(numel(x));
    end
    x = x(1:Nfft);
    w = ventanaHannManual(Nfft);
    X = fftshift(fft(x(:).' .* w, Nfft));
    psd = abs(X).^2 / sum(w.^2);
    psdDb = 10*log10(psd/max(psd) + eps);
    f = (-Nfft/2:Nfft/2-1) * (Fs/Nfft);
end
