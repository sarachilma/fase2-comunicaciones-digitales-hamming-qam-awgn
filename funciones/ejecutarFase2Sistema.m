function resultados = ejecutarFase2Sistema(cfg)
%EJECUTARFASE2SISTEMA Orquesta todo el sistema pedido en la Fase II.

    validarHamming74Exhaustivo();

    C = construirConstelacion16QAM();
    fprintf('[OK] Constelacion 16-QAM Gray manual creada. Es = %.12f\n', C.Es);

    [audio, infoAudio] = cargarOGenerarAudio(cfg);
    fprintf('[OK] Audio cargado/preparado: Fs = %.0f Hz | muestras = %d | canales = %d | duracion = %.2f s\n', ...
        audio.Fs, size(audio.x,1), size(audio.x,2), size(audio.x,1)/audio.Fs);

    [bitsInfo, pcmInfo] = cuantificarCodificarPCM(audio.x, cfg.nBitsPCM);
    audioPCM = reconstruirAudioDesdeBitsPCM(bitsInfo, pcmInfo);
    fprintf('[OK] PCM uniforme: %d bits/muestra | bits informacion = %d | Rb PCM = %.2f bit/s\n', ...
        cfg.nBitsPCM, numel(bitsInfo), numel(bitsInfo)/cfg.audioSeconds);

    bitsCoded = hamming74Codificar(bitsInfo);
    fprintf('[OK] Hamming(7,4): bits codificados = %d | tasa Rc = %.6f\n', numel(bitsCoded), cfg.RcHamming);

    % Recuperacion de audio en un punto Eb/N0.
    rng(cfg.seedAudioChannel, 'twister');
    [bitsRxUncoded, canalUncoded] = transmitirBaseband16QAM(bitsInfo, cfg.EbNoAudioDb, cfg, C, 1.0);
    audioUncoded = reconstruirAudioDesdeBitsPCM(bitsRxUncoded, pcmInfo);

    rng(cfg.seedAudioChannel, 'twister');
    [bitsRxCodedRaw, canalCodedRaw] = transmitirBaseband16QAM(bitsCoded, cfg.EbNoAudioDb, cfg, C, cfg.RcHamming);
    [bitsDecoded, decInfo] = hamming74Decodificar(bitsRxCodedRaw);
    bitsDecoded = bitsDecoded(1:numel(bitsInfo));
    audioCoded = reconstruirAudioDesdeBitsPCM(bitsDecoded, pcmInfo);

    berAudioUncoded = mean(double(bitsInfo ~= bitsRxUncoded));
    berAudioCoded = mean(double(bitsInfo ~= bitsDecoded));
    fprintf('[AUDIO] Eb/N0 = %.1f dB | BER sin codigo = %.6e | BER con Hamming = %.6e\n', ...
        cfg.EbNoAudioDb, berAudioUncoded, berAudioCoded);
    fprintf('[HAMMING] bloques = %d | corregidos = %d | sindromes no cero = %d\n', ...
        decInfo.numBloques, decInfo.numCorregidos, decInfo.numSyndromeNoCero);

    curvas = simularCurvasBER(bitsInfo, cfg, C);
    fprintf('[OK] Curvas BER simuladas y teoricas calculadas.\n');

    bitsDemoWave = bitsInfo(1:min(numel(bitsInfo), cfg.maxSymbolsWaveform*cfg.k));
    bitsDemoWave = bitsDemoWave(1:floor(numel(bitsDemoWave)/cfg.k)*cfg.k);
    demoPB = simularDemoPasabanda(bitsDemoWave, cfg, C, cfg.EbNoAudioDb);
    fprintf('[OK] Demo pasabanda: simbolos = %d | BER demo = %.6e | BW teorico = %.2f Hz\n', ...
        demoPB.Nsym, demoPB.ber, demoPB.BWTeorico);

    paths = guardarSalidasFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, infoAudio, curvas, ...
        berAudioUncoded, berAudioCoded, canalUncoded, canalCodedRaw, decInfo);

    graficarResultadosFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, C, curvas, demoPB, berAudioUncoded, berAudioCoded);

    resultados.audio.berUncoded = berAudioUncoded;
    resultados.audio.berCoded = berAudioCoded;
    resultados.audio.infoAudio = infoAudio;
    resultados.audio.pcmInfo = pcmInfo;
    resultados.audio.decodificador = decInfo;
    resultados.curvas = curvas;
    resultados.demoPB = demoPB;
    resultados.paths = paths;
end
