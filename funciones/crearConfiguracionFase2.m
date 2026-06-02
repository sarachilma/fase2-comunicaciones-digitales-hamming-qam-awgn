function cfg = crearConfiguracionFase2(projectRoot)
%CREARCONFIGURACIONFASE2 Define todos los parametros del proyecto.
% Centralizar parametros evita numeros escondidos y facilita la sustentacion.

    if nargin < 1 || isempty(projectRoot)
        thisFile = mfilename('fullpath');
        projectRoot = fileparts(fileparts(thisFile));
    end

    cfg.projectRoot = projectRoot;
    cfg.dataDir = fullfile(projectRoot, 'data');
    cfg.outputDir = fullfile(projectRoot, 'resultados');

    % Entrada de audio. Si no existe, el programa genera un WAV de prueba.
    cfg.inputAudioFile = fullfile(cfg.dataDir, 'audio_entrada.wav');
    cfg.demoAudioFile = fullfile(cfg.dataDir, 'audio_demo_10s.wav');
    cfg.audioSeconds = 10;         % El requerimiento pide minimo 10 segundos.
    cfg.demoFs = 44100;            % Se genera demo a 44.1 kHz para alinearse con clase.

    % PCM uniforme de longitud fija.
    cfg.nBitsPCM = 8;              % 8 bits/muestra => 256 niveles.

    % Modulacion.
    cfg.M = 16;
    cfg.k = log2(cfg.M);
    cfg.RcHamming = 4/7;           % Tasa del codigo Hamming(7,4).

    % Curvas BER.
    cfg.EbNoVecDb = 0:2:20;
    cfg.EbNoAudioDb = 12;
    cfg.maxBitsCurva = 240000;     % Para que la curva no tarde demasiado.

    % Demostracion de forma de onda pasabanda.
    cfg.rolloff = 0.35;
    cfg.sps = 16;
    cfg.span = 8;
    cfg.Rs = 1000;
    cfg.fsWave = cfg.Rs * cfg.sps;
    cfg.fc = 3000;
    cfg.maxSymbolsWaveform = 1600;

    % Semillas para reproducibilidad.
    cfg.seedAudioChannel = 20260601;
    cfg.seedCurves = 20260602;
    cfg.seedPassband = 20260603;

    % Opciones de salida.
    cfg.saveFigures = true;
    cfg.closeFiguresAtEnd = false;

    validarConfiguracionFase2(cfg);
end
