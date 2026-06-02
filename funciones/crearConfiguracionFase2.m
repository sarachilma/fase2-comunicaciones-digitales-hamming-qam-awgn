function cfg = crearConfiguracionFase2(projectRoot)
%CREARCONFIGURACIONFASE2 Define todos los parametros de la simulacion.
%
% Esta funcion es importante para sustentar el codigo porque concentra las
% decisiones del sistema en un solo lugar. Asi se evita tener "numeros
% magicos" escondidos en varias funciones.
%
% Flujo que configura:
%   audio -> PCM -> Hamming(7,4) -> 16-QAM -> AWGN -> receptor -> audio
%
% Salida:
%   cfg : estructura con rutas, parametros de audio, modulacion, canal,
%         semillas de reproducibilidad y opciones de graficacion.

    % Si no se entrega la raiz del proyecto, se calcula desde la ubicacion
    % de esta funcion. Esto permite ejecutar desde MATLAB Online o local.
    if nargin < 1 || isempty(projectRoot)
        thisFile = mfilename('fullpath');
        projectRoot = fileparts(fileparts(thisFile));
    end

    % --------------------------- RUTAS ---------------------------------
    cfg.projectRoot = projectRoot;
    cfg.dataDir = fullfile(projectRoot, 'data');
    cfg.outputDir = fullfile(projectRoot, 'resultados');

    % --------------------------- AUDIO ---------------------------------
    % Si data/audio_entrada.wav no existe, se crea un audio de prueba. Para
    % entrega, lo mejor es usar audio real de minimo 10 segundos.
    cfg.inputAudioFile = fullfile(cfg.dataDir, 'audio_entrada.wav');
    cfg.demoAudioFile = fullfile(cfg.dataDir, 'audio_demo_10s.wav');
    cfg.audioSeconds = 10;       % Requisito: minimo 10 segundos.
    cfg.demoFs = 44100;          % Audio demo alineado con 44.1 kHz.

    % ---------------------------- PCM ----------------------------------
    % PCM uniforme de longitud fija: cada muestra queda con nBitsPCM bits.
    cfg.nBitsPCM = 8;            % 8 bits/muestra => 256 niveles.

    % ------------------------- MODULACION ------------------------------
    % La practica se implementa con 16-QAM manual y codificacion Gray.
    cfg.M = 16;
    cfg.k = log2(cfg.M);         % 4 bits por simbolo para 16-QAM.
    cfg.RcHamming = 4/7;         % Tasa de codigo Hamming(7,4).

    % ------------------------- CURVAS BER ------------------------------
    cfg.EbNoVecDb = 0:2:20;      % Puntos para curvas BER vs Eb/N0.
    cfg.EbNoAudioDb = 12;        % Punto usado para recuperar audio.
    cfg.maxBitsCurva = 240000;   % Limite para que MATLAB Online no tarde demasiado.

    % ---------------------- DEMO PASABANDA -----------------------------
    % Esta parte no reemplaza el canal equivalente, solo demuestra
    % granularidad: SRRC, subida a pasabanda, bajada coherente y filtro adaptado.
    cfg.rolloff = 0.35;          % Factor de roll-off del SRRC.
    cfg.sps = 16;                % Muestras por simbolo.
    cfg.span = 8;                % Duracion del filtro en simbolos.
    cfg.Rs = 1000;               % Tasa de simbolos de la demo [simbolos/s].
    cfg.fsWave = cfg.Rs * cfg.sps;
    cfg.fc = 3000;               % Portadora de la demo pasabanda [Hz].
    cfg.maxSymbolsWaveform = 1600;

    % ---------------------- REPRODUCIBILIDAD ---------------------------
    % Las semillas permiten repetir exactamente la misma simulacion. Esto es
    % clave para que el profesor pueda ejecutar varias veces y obtener lo mismo.
    cfg.seedMaster = 20260602;
    cfg.seedAudioChannel = 20260601;
    cfg.seedCurves = 20260602;
    cfg.seedPassband = 20260603;

    % ------------------------- GRAFICAS --------------------------------
    cfg.saveFigures = true;
    cfg.closeFiguresAtEnd = false;
    cfg.figBackground = 'w';                 % Figuras con fondo blanco.
    cfg.audioPlotWindowSeconds = 0.04;       % Ventana temporal para figura de audio.
    cfg.audioPlotMode = 'auto_energy';       % Busca segmento con energia alta.
    cfg.exportResolutionDpi = 180;

    % Validacion temprana: si algo esta mal, se detiene antes de simular.
    validarConfiguracionFase2(cfg);
end
