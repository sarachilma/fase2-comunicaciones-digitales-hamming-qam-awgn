function curvas = simularCurvasBER(bitsInfo, cfg, C)
%SIMULARCURVASBER Calcula BER simulada y teorica, codificada y sin codificar.

    N = min(numel(bitsInfo), cfg.maxBitsCurva);
    N = floor(N/4)*4;
    bits = bitsInfo(1:N);
    bitsCoded = hamming74Codificar(bits);

    EbNoDb = cfg.EbNoVecDb(:).';
    berSimUncoded = zeros(size(EbNoDb));
    berTeoUncoded = zeros(size(EbNoDb));
    berSimCoded = zeros(size(EbNoDb));
    berTeoCoded = zeros(size(EbNoDb));
    berRawCoded = zeros(size(EbNoDb));

    for i = 1:numel(EbNoDb)
        rng(cfg.seedCurves + i, 'twister');
        [bitsRx, ~] = transmitirBaseband16QAM(bits, EbNoDb(i), cfg, C, 1.0);
        berSimUncoded(i) = mean(double(bits ~= bitsRx));

        rng(cfg.seedCurves + 1000 + i, 'twister');
        [bitsCodedRx, ~] = transmitirBaseband16QAM(bitsCoded, EbNoDb(i), cfg, C, cfg.RcHamming);
        berRawCoded(i) = mean(double(bitsCoded ~= bitsCodedRx));
        [bitsDecoded, ~] = hamming74Decodificar(bitsCodedRx);
        bitsDecoded = bitsDecoded(1:numel(bits));
        berSimCoded(i) = mean(double(bits ~= bitsDecoded));

        ebnoLin = 10^(EbNoDb(i)/10);
        berTeoUncoded(i) = berTeorica16QAMGray(ebnoLin, cfg.M, cfg.k);

        % Para el caso codificado se incluye la penalizacion de tasa Rc.
        pCanalCoded = berTeorica16QAMGray(cfg.RcHamming*ebnoLin, cfg.M, cfg.k);
        berTeoCoded(i) = berTeoricaHamming74Aprox(pCanalCoded);
    end

    curvas.EbNoDb = EbNoDb;
    curvas.berSimUncoded = berSimUncoded;
    curvas.berTeoUncoded = berTeoUncoded;
    curvas.berSimCoded = berSimCoded;
    curvas.berTeoCoded = berTeoCoded;
    curvas.berRawCoded = berRawCoded;
    curvas.numBitsInfo = numel(bits);
    curvas.numBitsCoded = numel(bitsCoded);
end
