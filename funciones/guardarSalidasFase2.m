function paths = guardarSalidasFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, infoAudio, curvas, berAudioUncoded, berAudioCoded, canalUncoded, canalCodedRaw, decInfo, C, demoPB, metricasAudio)
%GUARDARSALIDASFASE2 Guarda audios, CSV, resumen, configuracion y MAT.
%
% Esta funcion deja evidencia reproducible de la simulacion:
%   - Audios WAV para escuchar la recuperacion.
%   - CSV para revisar numericamente las curvas BER.
%   - TXT con resumen humano para sustentacion.
%   - TXT/MAT con configuracion completa para reproducibilidad.

    % ------------------------ RUTAS DE SALIDA --------------------------
    paths.audioOriginalUsado = fullfile(cfg.outputDir, 'audio_original_usado.wav');
    paths.audioPCM = fullfile(cfg.outputDir, 'audio_pcm_reconstruido.wav');
    paths.audioUncoded = fullfile(cfg.outputDir, 'audio_recuperado_sin_codificar.wav');
    paths.audioCoded = fullfile(cfg.outputDir, 'audio_recuperado_hamming74.wav');
    paths.csvResultados = fullfile(cfg.outputDir, 'resultados_BER.csv');
    paths.resumenTxt = fullfile(cfg.outputDir, 'resumen_ejecucion.txt');
    paths.configTxt = fullfile(cfg.outputDir, 'configuracion_ejecucion.txt');
    paths.configMat = fullfile(cfg.outputDir, 'configuracion_ejecucion.mat');

    % ------------------------ AUDIOS -----------------------------------
    try
        audiowrite(paths.audioOriginalUsado, audio.x, audio.Fs);
        audiowrite(paths.audioPCM, audioPCM, audio.Fs);
        audiowrite(paths.audioUncoded, audioUncoded, audio.Fs);
        audiowrite(paths.audioCoded, audioCoded, audio.Fs);
    catch ME
        error('Salida:AudioWrite', 'No se pudieron escribir los audios de salida. Detalle: %s', ME.message);
    end

    % ------------------------ CSV DE CURVAS ----------------------------
    fid = fopen(paths.csvResultados, 'w');
    assertCond(fid > 0, 'Salida:CSV', 'No se pudo crear resultados_BER.csv.');
    fprintf(fid, 'EbNo_dB,BER_sim_sin_codigo,BER_teo_sin_codigo,BER_sim_Hamming74,BER_teo_Hamming74_aprox,BER_raw_codificado,num_bits_info,num_bits_codificados\n');
    for i = 1:numel(curvas.EbNoDb)
        fprintf(fid, '%.6f,%.12e,%.12e,%.12e,%.12e,%.12e,%d,%d\n', ...
            curvas.EbNoDb(i), curvas.berSimUncoded(i), curvas.berTeoUncoded(i), ...
            curvas.berSimCoded(i), curvas.berTeoCoded(i), curvas.berRawCoded(i), ...
            curvas.numBitsInfo, curvas.numBitsCoded);
    end
    fclose(fid);

    % ------------------------ RESUMEN PARA SUSTENTAR -------------------
    fid = fopen(paths.resumenTxt, 'w');
    assertCond(fid > 0, 'Salida:Resumen', 'No se pudo crear resumen_ejecucion.txt.');
    fprintf(fid, 'FASE II - Resumen de ejecucion\n');
    fprintf(fid, '================================\n');
    fprintf(fid, 'Audio usado: %s\n', infoAudio.archivo);
    fprintf(fid, 'Audio generado automaticamente: %d\n', infoAudio.generado);
    fprintf(fid, 'Fs: %.0f Hz\n', infoAudio.Fs);
    fprintf(fid, 'Duracion analizada: %.3f s\n', infoAudio.duracion);
    fprintf(fid, 'Canales: %d\n', infoAudio.canales);
    fprintf(fid, 'Muestras por canal: %d\n', infoAudio.muestras);
    fprintf(fid, 'PCM: %d bits/muestra\n', cfg.nBitsPCM);
    fprintf(fid, 'Rb PCM: %.3f bit/s\n', (infoAudio.muestras*infoAudio.canales*cfg.nBitsPCM)/infoAudio.duracion);
    fprintf(fid, 'Modulacion: %d-QAM Gray manual\n', cfg.M);
    fprintf(fid, 'Bits por simbolo k: %d\n', cfg.k);
    fprintf(fid, 'Hamming(7,4) Rc: %.8f\n', cfg.RcHamming);
    fprintf(fid, 'EbNo audio: %.3f dB\n', cfg.EbNoAudioDb);
    fprintf(fid, 'BER audio sin codigo: %.12e\n', berAudioUncoded);
    fprintf(fid, 'BER audio Hamming: %.12e\n', berAudioCoded);
    fprintf(fid, 'Canal sin codigo N0: %.12e sigma: %.12e\n', canalUncoded.N0, canalUncoded.sigma);
    fprintf(fid, 'Canal codificado N0: %.12e sigma: %.12e\n', canalCodedRaw.N0, canalCodedRaw.sigma);
    fprintf(fid, 'Bloques Hamming decodificados: %d\n', decInfo.numBloques);
    fprintf(fid, 'Bloques con sindrome no cero: %d\n', decInfo.numSyndromeNoCero);
    fprintf(fid, 'Correcciones aplicadas: %d\n', decInfo.numCorregidos);
    fprintf(fid, 'SNR PCM vs original: %.6f dB\n', metricasAudio.snrPCMvsOriginal_dB);
    fprintf(fid, 'SNR recuperado sin codigo vs PCM: %.6f dB\n', metricasAudio.snrUncodedVsPCM_dB);
    fprintf(fid, 'SNR recuperado Hamming vs PCM: %.6f dB\n', metricasAudio.snrCodedVsPCM_dB);
    fprintf(fid, 'Correlacion recuperado sin codigo vs PCM: %.12f\n', metricasAudio.corrUncodedVsPCM);
    fprintf(fid, 'Correlacion recuperado Hamming vs PCM: %.12f\n', metricasAudio.corrCodedVsPCM);
    fprintf(fid, 'Muestras alteradas sin codigo: %d\n', metricasAudio.muestrasAlteradasUncoded);
    fprintf(fid, 'Muestras alteradas con Hamming: %d\n', metricasAudio.muestrasAlteradasCoded);
    fprintf(fid, 'Reduccion de muestras alteradas: %.6f %%\n', metricasAudio.reduccionMuestrasAlteradas_pct);
    fprintf(fid, 'Demo pasabanda BER: %.12e\n', demoPB.ber);
    fprintf(fid, 'Demo pasabanda BW teorico: %.6f Hz\n', demoPB.BWTeorico);
    fprintf(fid, 'Semilla audio/canal: %d\n', cfg.seedAudioChannel);
    fprintf(fid, 'Semilla curvas: %d\n', cfg.seedCurves);
    fprintf(fid, 'Semilla pasabanda: %d\n', cfg.seedPassband);
    fprintf(fid, '\nNota: cuando la BER simulada vale cero, significa que no se observaron errores\n');
    fprintf(fid, 'en la cantidad finita de bits simulados; no significa probabilidad real igual a cero.\n');
    fclose(fid);

    % ------------------------ CONFIGURACION TXT ------------------------
    fid = fopen(paths.configTxt, 'w');
    assertCond(fid > 0, 'Salida:ConfigTXT', 'No se pudo crear configuracion_ejecucion.txt.');
    fprintf(fid, 'CONFIGURACION COMPLETA DE LA SIMULACION\n');
    fprintf(fid, '======================================\n');
    fprintf(fid, 'projectRoot=%s\n', cfg.projectRoot);
    fprintf(fid, 'inputAudioFile=%s\n', cfg.inputAudioFile);
    fprintf(fid, 'audioSeconds=%g\n', cfg.audioSeconds);
    fprintf(fid, 'nBitsPCM=%d\n', cfg.nBitsPCM);
    fprintf(fid, 'M=%d\n', cfg.M);
    fprintf(fid, 'k=%d\n', cfg.k);
    fprintf(fid, 'RcHamming=%.12f\n', cfg.RcHamming);
    fprintf(fid, 'EbNoVecDb=%s\n', mat2str(cfg.EbNoVecDb));
    fprintf(fid, 'EbNoAudioDb=%.12f\n', cfg.EbNoAudioDb);
    fprintf(fid, 'maxBitsCurva=%d\n', cfg.maxBitsCurva);
    fprintf(fid, 'rolloff=%.12f\n', cfg.rolloff);
    fprintf(fid, 'sps=%d\n', cfg.sps);
    fprintf(fid, 'span=%d\n', cfg.span);
    fprintf(fid, 'Rs=%.12f\n', cfg.Rs);
    fprintf(fid, 'fsWave=%.12f\n', cfg.fsWave);
    fprintf(fid, 'fc=%.12f\n', cfg.fc);
    fprintf(fid, 'maxSymbolsWaveform=%d\n', cfg.maxSymbolsWaveform);
    fprintf(fid, 'seedMaster=%d\n', cfg.seedMaster);
    fprintf(fid, 'seedAudioChannel=%d\n', cfg.seedAudioChannel);
    fprintf(fid, 'seedCurves=%d\n', cfg.seedCurves);
    fprintf(fid, 'seedPassband=%d\n', cfg.seedPassband);
    fprintf(fid, 'constelacion_levels=%s\n', mat2str(C.levels));
    fprintf(fid, 'constelacion_Es=%.12f\n', C.Es);
    fclose(fid);

    % ------------------------ CONFIGURACION MAT ------------------------
    % Permite cargar todo despues con: load('resultados/configuracion_ejecucion.mat')
    try
        save(paths.configMat, 'cfg', 'infoAudio', 'curvas', 'metricasAudio', 'decInfo', 'C', 'demoPB');
    catch ME
        warning('Salida:ConfigMAT', 'No se pudo guardar configuracion_ejecucion.mat: %s', ME.message);
    end
end
