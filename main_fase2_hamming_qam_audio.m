% =========================================================================
% FASE II - SISTEMA DE COMUNICACIONES DIGITAL SOBRE CANAL AWGN
% Universidad del Cauca - Comunicaciones Digitales
%
% Proyecto: Audio PCM + Hamming(7,4) + 16-QAM manual + AWGN
%
% QUE HACE ESTE SCRIPT PRINCIPAL:
%   1. Agrega la carpeta funciones/ al path de MATLAB.
%   2. Carga todos los parametros desde crearConfiguracionFase2.m.
%   3. Prepara carpetas data/ y resultados/.
%   4. Ejecuta la cadena completa de comunicaciones digitales.
%   5. Guarda audios, curvas BER, graficas, resumen, configuracion y log.
%
% RESTRICCIONES RESPETADAS:
%   - No usa qammod, qamdemod, awgn, rcosdesign, eyediagram, de2bi ni bi2de.
%   - PCM, Hamming, 16-QAM, AWGN, SRRC, espectro y ojo se implementan manualmente.
%
% PARA EJECUTAR:
%   run_tests_fase2
%   main_fase2_hamming_qam_audio
% =========================================================================

clear; clc; close all;

% fileparts(mfilename('fullpath')) obtiene la carpeta donde esta este script.
% Esto evita depender de que el usuario este parado manualmente en la ruta correcta.
projectRoot = fileparts(mfilename('fullpath'));

% Agregamos todas las subcarpetas de funciones/. genpath incluye subcarpetas.
addpath(genpath(fullfile(projectRoot, 'funciones')));

% logFile se inicializa vacio para que el bloque catch pueda saber si ya se creo.
logFile = '';

try
    % La configuracion centraliza parametros y valida valores peligrosos.
    cfg = crearConfiguracionFase2(projectRoot);
    prepararCarpetasFase2(cfg);

    % diary guarda en un archivo todo lo que se imprime en consola.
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
    fprintf('Semillas RNG: audio=%d | curvas=%d | pasabanda=%d\n', cfg.seedAudioChannel, cfg.seedCurves, cfg.seedPassband);
    fprintf('============================================================\n\n');

    % Esta funcion contiene el transmisor, canal, receptor, graficas y salidas.
    resultados = ejecutarFase2Sistema(cfg);

    fprintf('\n==================== EJECUCION FINALIZADA ====================\n');
    fprintf('BER audio sin codificar       : %.6e\n', resultados.audio.berUncoded);
    fprintf('BER audio codificada Hamming  : %.6e\n', resultados.audio.berCoded);
    fprintf('SNR recuperado sin codigo     : %.3f dB\n', resultados.audio.metricas.snrUncodedVsPCM_dB);
    fprintf('SNR recuperado con Hamming    : %.3f dB\n', resultados.audio.metricas.snrCodedVsPCM_dB);
    fprintf('Archivo CSV de resultados     : %s\n', resultados.paths.csvResultados);
    fprintf('Resumen de ejecucion          : %s\n', resultados.paths.resumenTxt);
    fprintf('Configuracion TXT             : %s\n', resultados.paths.configTxt);
    fprintf('Configuracion MAT             : %s\n', resultados.paths.configMat);
    fprintf('Log de ejecucion              : %s\n', logFile);
    fprintf('==============================================================\n');

    diary off;
catch ME
    % El bloque catch evita que MATLAB falle "en silencio". Muestra el error,
    % lo agrega al log si existe y vuelve a lanzar el error para depuracion.
    fprintf(2, '\nERROR CRITICO EN LA SIMULACION. Revise el detalle abajo.\n');
    imprimirErrorDetallado(ME);
    if ~isempty(logFile)
        try
            imprimirErrorEnArchivo(ME, logFile);
        catch
            % Si incluso escribir el log falla, no ocultamos el error original.
        end
    end
    try
        diary off;
    catch
    end
    rethrow(ME);
end
