function [audio, info] = cargarOGenerarAudio(cfg)
%CARGAROGENERARAUDIO Lee audio de minimo 10 s o genera uno de prueba.

    if exist(cfg.inputAudioFile, 'file')
        archivo = cfg.inputAudioFile;
        generado = false;
    else
        archivo = cfg.demoAudioFile;
        generado = true;
        generarAudioDemo(archivo, cfg.demoFs, cfg.audioSeconds);
        warning('Audio:DemoGenerado', 'No se encontro data/audio_entrada.wav. Se genero audio_demo_10s.wav para ejecutar la simulacion.');
    end

    try
        [x, Fs] = audioread(archivo);
    catch ME
        error('Audio:Lectura', 'No se pudo leer el audio "%s". Detalle: %s', archivo, ME.message);
    end

    assertCond(~isempty(x), 'Audio:Vacio', 'El archivo de audio esta vacio.');
    assertCond(isnumeric(x), 'Audio:Tipo', 'El audio leido no es numerico.');
    assertCond(Fs > 0, 'Audio:Fs', 'La frecuencia de muestreo del audio es invalida.');

    duracion = size(x,1)/Fs;
    assertCond(duracion >= cfg.audioSeconds, 'Audio:Duracion', ...
        sprintf('El audio debe durar minimo %.1f s. Duracion encontrada: %.3f s.', cfg.audioSeconds, duracion));

    N = round(cfg.audioSeconds * Fs);
    if size(x,1) > N
        x = x(1:N, :);
        warning('Audio:Truncado', 'El audio tenia mas de %.1f s. Se usaron los primeros %.1f s para acelerar la simulacion.', cfg.audioSeconds, cfg.audioSeconds);
    end

    if max(abs(x(:))) > 1
        warning('Audio:Normalizado', 'El audio tenia amplitudes fuera de [-1,1]. Se normalizo por seguridad.');
        x = x / max(abs(x(:)));
    end
    x = max(min(x, 1), -1);

    audio.x = x;
    audio.Fs = Fs;
    audio.archivo = archivo;

    info.archivo = archivo;
    info.generado = generado;
    info.Fs = Fs;
    info.muestras = size(x,1);
    info.canales = size(x,2);
    info.duracion = size(x,1)/Fs;
end
