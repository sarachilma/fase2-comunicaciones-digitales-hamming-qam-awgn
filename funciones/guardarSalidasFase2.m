function paths = guardarSalidasFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, infoAudio, curvas, berAudioUncoded, berAudioCoded, canalUncoded, canalCodedRaw, decInfo)
%GUARDARSALIDASFASE2 Guarda audios recuperados y CSV de resultados.

    paths.audioOriginalUsado = fullfile(cfg.outputDir, 'audio_original_usado.wav');
    paths.audioPCM = fullfile(cfg.outputDir, 'audio_pcm_reconstruido.wav');
    paths.audioUncoded = fullfile(cfg.outputDir, 'audio_recuperado_sin_codificar.wav');
    paths.audioCoded = fullfile(cfg.outputDir, 'audio_recuperado_hamming74.wav');
    paths.csvResultados = fullfile(cfg.outputDir, 'resultados_BER.csv');
    paths.resumenTxt = fullfile(cfg.outputDir, 'resumen_ejecucion.txt');

    try
        audiowrite(paths.audioOriginalUsado, audio.x, audio.Fs);
        audiowrite(paths.audioPCM, audioPCM, audio.Fs);
        audiowrite(paths.audioUncoded, audioUncoded, audio.Fs);
        audiowrite(paths.audioCoded, audioCoded, audio.Fs);
    catch ME
        error('Salida:AudioWrite', 'No se pudieron escribir los audios de salida. Detalle: %s', ME.message);
    end

    fid = fopen(paths.csvResultados, 'w');
    assertCond(fid > 0, 'Salida:CSV', 'No se pudo crear resultados_BER.csv.');
    fprintf(fid, 'EbNo_dB,BER_sim_sin_codigo,BER_teo_sin_codigo,BER_sim_Hamming74,BER_teo_Hamming74_aprox,BER_raw_codificado\n');
    for i = 1:numel(curvas.EbNoDb)
        fprintf(fid, '%.6f,%.12e,%.12e,%.12e,%.12e,%.12e\n', curvas.EbNoDb(i), curvas.berSimUncoded(i), curvas.berTeoUncoded(i), curvas.berSimCoded(i), curvas.berTeoCoded(i), curvas.berRawCoded(i));
    end
    fclose(fid);

    fid = fopen(paths.resumenTxt, 'w');
    assertCond(fid > 0, 'Salida:Resumen', 'No se pudo crear resumen_ejecucion.txt.');
    fprintf(fid, 'FASE II - Resumen de ejecucion\n');
    fprintf(fid, 'Audio usado: %s\n', infoAudio.archivo);
    fprintf(fid, 'Audio generado automaticamente: %d\n', infoAudio.generado);
    fprintf(fid, 'Fs: %.0f Hz\n', infoAudio.Fs);
    fprintf(fid, 'Duracion analizada: %.3f s\n', infoAudio.duracion);
    fprintf(fid, 'Canales: %d\n', infoAudio.canales);
    fprintf(fid, 'PCM: %d bits/muestra\n', cfg.nBitsPCM);
    fprintf(fid, 'Rb PCM: %.3f bit/s\n', (infoAudio.muestras*infoAudio.canales*cfg.nBitsPCM)/infoAudio.duracion);
    fprintf(fid, 'Hamming(7,4) Rc: %.8f\n', cfg.RcHamming);
    fprintf(fid, 'EbNo audio: %.3f dB\n', cfg.EbNoAudioDb);
    fprintf(fid, 'BER audio sin codigo: %.12e\n', berAudioUncoded);
    fprintf(fid, 'BER audio Hamming: %.12e\n', berAudioCoded);
    fprintf(fid, 'Canal sin codigo N0: %.12e sigma: %.12e\n', canalUncoded.N0, canalUncoded.sigma);
    fprintf(fid, 'Canal codificado N0: %.12e sigma: %.12e\n', canalCodedRaw.N0, canalCodedRaw.sigma);
    fprintf(fid, 'Bloques Hamming decodificados: %d\n', decInfo.numBloques);
    fprintf(fid, 'Bloques con sindrome no cero: %d\n', decInfo.numSyndromeNoCero);
    fprintf(fid, 'Correcciones aplicadas: %d\n', decInfo.numCorregidos);
    fclose(fid);
end
