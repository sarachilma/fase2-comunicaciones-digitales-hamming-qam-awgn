function resultados = ejecutarFase2Sistema(cfg)
%EJECUTARFASE2SISTEMA Ejecuta la cadena completa de la Fase II.
%
% Esta funcion actua como "controlador" del proyecto. No hace todo el
% procesamiento directamente; llama funciones pequenas y especificas para que
% el codigo sea modular y facil de sustentar.
%
% Bloques del sistema:
%   1) Validacion Hamming
%   2) Audio y PCM
%   3) Codificacion Hamming(7,4)
%   4) Transmision 16-QAM sobre AWGN equivalente
%   5) Decodificacion y reconstruccion de audio
%   6) Curvas BER
%   7) Demo pasabanda
%   8) Guardado de salidas y graficas

    % Se prueba exhaustivamente Hamming(7,4) antes de usarlo en el audio.
    validarHamming74Exhaustivo();

    % Constelacion 16-QAM Gray manual. C.Es debe ser 1 por normalizacion.
    C = construirConstelacion16QAM();
    fprintf('[OK] Constelacion 16-QAM Gray manual creada. Es = %.12f\n', C.Es);

    % Carga audio real si existe; si no, genera audio de prueba reproducible.
    [audio, infoAudio] = cargarOGenerarAudio(cfg);
    fprintf('[OK] Audio cargado/preparado: Fs = %.0f Hz | muestras = %d | canales = %d | duracion = %.2f s\n', ...
        audio.Fs, size(audio.x,1), size(audio.x,2), size(audio.x,1)/audio.Fs);

    % PCM: convierte las muestras normalizadas [-1,1] en bits de longitud fija.
    [bitsInfo, pcmInfo] = cuantificarCodificarPCM(audio.x, cfg.nBitsPCM);
    audioPCM = reconstruirAudioDesdeBitsPCM(bitsInfo, pcmInfo);
    fprintf('[OK] PCM uniforme: %d bits/muestra | bits informacion = %d | Rb PCM = %.2f bit/s\n', ...
        cfg.nBitsPCM, numel(bitsInfo), numel(bitsInfo)/cfg.audioSeconds);

    % Hamming(7,4): cada bloque de 4 bits se convierte en 7 bits.
    bitsCoded = hamming74Codificar(bitsInfo);
    fprintf('[OK] Hamming(7,4): bits codificados = %d | tasa Rc = %.6f\n', numel(bitsCoded), cfg.RcHamming);

    % ------------------ RECUPERACION DE AUDIO EN UN Eb/N0 ---------------
    % Rama sin codificar: transmite directamente bits PCM por 16-QAM.
    rng(cfg.seedAudioChannel, 'twister');
    [bitsRxUncoded, canalUncoded] = transmitirBaseband16QAM(bitsInfo, cfg.EbNoAudioDb, cfg, C, 1.0);
    audioUncoded = reconstruirAudioDesdeBitsPCM(bitsRxUncoded, pcmInfo);

    % Rama codificada: primero transmite los bits de Hamming, luego decodifica.
    % Se usa la misma semilla de ruido para que la comparacion sea repetible.
    rng(cfg.seedAudioChannel, 'twister');
    [bitsRxCodedRaw, canalCodedRaw] = transmitirBaseband16QAM(bitsCoded, cfg.EbNoAudioDb, cfg, C, cfg.RcHamming);
    [bitsDecoded, decInfo] = hamming74Decodificar(bitsRxCodedRaw);
    bitsDecoded = bitsDecoded(1:numel(bitsInfo));
    audioCoded = reconstruirAudioDesdeBitsPCM(bitsDecoded, pcmInfo);

    % BER del audio reconstruido. Se compara contra los bits PCM originales.
    berAudioUncoded = mean(double(bitsInfo ~= bitsRxUncoded));
    berAudioCoded = mean(double(bitsInfo ~= bitsDecoded));

    % Metricas extra: utiles para sustentar que no solo bajo la BER, sino que
    % tambien mejoro la recuperacion de la forma de onda de audio.
    metricasAudio = calcularMetricasAudio(audio.x, audioPCM, audioUncoded, audioCoded);

    fprintf('[AUDIO] Eb/N0 = %.1f dB | BER sin codigo = %.6e | BER con Hamming = %.6e\n', ...
        cfg.EbNoAudioDb, berAudioUncoded, berAudioCoded);
    fprintf('[AUDIO] SNR vs PCM: sin codigo = %.2f dB | Hamming = %.2f dB\n', ...
        metricasAudio.snrUncodedVsPCM_dB, metricasAudio.snrCodedVsPCM_dB);
    fprintf('[HAMMING] bloques = %d | corregidos = %d | sindromes no cero = %d\n', ...
        decInfo.numBloques, decInfo.numCorregidos, decInfo.numSyndromeNoCero);

    % --------------------------- CURVAS BER -----------------------------
    curvas = simularCurvasBER(bitsInfo, cfg, C);
    fprintf('[OK] Curvas BER simuladas y teoricas calculadas. Bits usados = %d\n', curvas.numBitsInfo);

    % -------------------------- DEMO PASABANDA --------------------------
    % Se toma solo una fraccion de bits para no hacer pesada la figura.
    bitsDemoWave = bitsInfo(1:min(numel(bitsInfo), cfg.maxSymbolsWaveform*cfg.k));
    bitsDemoWave = bitsDemoWave(1:floor(numel(bitsDemoWave)/cfg.k)*cfg.k);
    demoPB = simularDemoPasabanda(bitsDemoWave, cfg, C, cfg.EbNoAudioDb);
    fprintf('[OK] Demo pasabanda: simbolos = %d | BER demo = %.6e | BW teorico = %.2f Hz\n', ...
        demoPB.Nsym, demoPB.ber, demoPB.BWTeorico);

    % -------------------------- SALIDAS ---------------------------------
    paths = guardarSalidasFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, infoAudio, curvas, ...
        berAudioUncoded, berAudioCoded, canalUncoded, canalCodedRaw, decInfo, C, demoPB, metricasAudio);

    graficarResultadosFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, C, curvas, demoPB, berAudioUncoded, berAudioCoded);

    % Estructura final que queda disponible en el workspace si se ejecuta main.
    resultados.audio.berUncoded = berAudioUncoded;
    resultados.audio.berCoded = berAudioCoded;
    resultados.audio.infoAudio = infoAudio;
    resultados.audio.pcmInfo = pcmInfo;
    resultados.audio.decodificador = decInfo;
    resultados.audio.metricas = metricasAudio;
    resultados.curvas = curvas;
    resultados.demoPB = demoPB;
    resultados.paths = paths;
end
