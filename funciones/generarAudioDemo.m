function generarAudioDemo(nombreArchivo, Fs, duracion)
%GENERARAUDIODEMO Crea una senal de prueba de 10 s si no hay audio real.
% La senal mezcla tonos y una envolvente suave para que la recuperacion sea audible.

    t = (0:round(Fs*duracion)-1).' / Fs;
    envolvente = 0.65 + 0.25*sin(2*pi*0.5*t);
    x1 = 0.38*envolvente.*sin(2*pi*440*t) + 0.18*sin(2*pi*660*t);
    x2 = 0.32*envolvente.*sin(2*pi*330*t) + 0.15*sin(2*pi*550*t);
    x = [x1 x2];
    x = x / max(abs(x(:))) * 0.9;

    carpeta = fileparts(nombreArchivo);
    if ~exist(carpeta, 'dir')
        mkdir(carpeta);
    end
    audiowrite(nombreArchivo, x, Fs);
end
