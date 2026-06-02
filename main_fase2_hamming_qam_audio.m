% =========================================================================
% FASE II - SISTEMA DE COMUNICACIONES DIGITAL SOBRE CANAL AWGN
% Audio PCM + Hamming(7,4) + 16-QAM manual + BER codificada/sin codificar
% Universidad del Cauca - Comunicaciones Digitales
%
% Forma de uso:
%   1) Coloque un audio WAV/MP3/M4A de minimo 10 s en data/audio_entrada.wav
%      o ejecute el codigo sin audio: se generara un audio_demo_10s.wav.
%   2) Ejecute este archivo desde MATLAB.
%   3) Revise la carpeta resultados/.
%
% Restricciones respetadas:
%   - No se usa qammod, qamdemod, awgn, rcosdesign, eyediagram, de2bi ni bi2de.
%   - La cuantificacion PCM, Hamming(7,4), mapeo/demapeo 16-QAM,
%     SRRC, canal AWGN y diagrama del ojo se implementan manualmente.
% =========================================================================

clear; clc; close all;

projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot, 'funciones')));

logFile = '';
try
    cfg = crearConfiguracionFase2(projectRoot);
    prepararCarpetasFase2(cfg);

    logFile = fullfile(cfg.outputDir, ['log_ejecucion_' datestr(now, 'yyyymmdd_HHMMSS') '.txt']);
    diary(logFile);

    fprintf('\n============================================================\n');
    fprintf(' FASE II - AUDIO PCM + HAMMING(7,4) + 16-QAM + AWGN\n');
    fprintf('============================================================\n');
    fprintf('Raiz del proyecto : %s\n', cfg.projectRoot);
    fprintf('Audio de entrada  : %s\n', cfg.inputAudioFile);
    fprintf('Resultados        : %s\n', cfg.outputDir);
    fprintf('M = %d | k = %d bits/simbolo | PCM = %d bits/muestra\n', cfg.M, cfg.k, cfg.nBitsPCM);
    fprintf('Eb/N0 audio = %.1f dB | Eb/N0 curvas = %s dB\n', cfg.EbNoAudioDb, mat2str(cfg.EbNoVecDb));
    fprintf('============================================================\n\n');

    resultados = ejecutarFase2Sistema(cfg);

    fprintf('\n==================== EJECUCION FINALIZADA ====================\n');
    fprintf('BER audio sin codificar       : %.6e\n', resultados.audio.berUncoded);
    fprintf('BER audio codificada Hamming  : %.6e\n', resultados.audio.berCoded);
    fprintf('Archivo CSV de resultados     : %s\n', resultados.paths.csvResultados);
    fprintf('Audio original usado          : %s\n', resultados.paths.audioOriginalUsado);
    fprintf('Audio PCM reconstruido        : %s\n', resultados.paths.audioPCM);
    fprintf('Audio recuperado sin codigo   : %s\n', resultados.paths.audioUncoded);
    fprintf('Audio recuperado con Hamming  : %s\n', resultados.paths.audioCoded);
    fprintf('Graficas en carpeta           : %s\n', cfg.outputDir);
    fprintf('Log de ejecucion              : %s\n', logFile);
    fprintf('==============================================================\n');

    diary off;
catch ME
    fprintf(2, '\nERROR CRITICO EN LA SIMULACION. Revise el detalle abajo.\n');
    imprimirErrorDetallado(ME);
    if ~isempty(logFile)
        try
            imprimirErrorEnArchivo(ME, logFile);
        catch
        end
    end
    try
        diary off;
    catch
    end
    rethrow(ME);
end
