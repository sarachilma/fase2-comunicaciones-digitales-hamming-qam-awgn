function curvas = simularCurvasBER(bitsInfo, cfg, C)
%SIMULARCURVASBER Calcula BER simulada y teorica para dos ramas.
%
% Ramas comparadas:
%   1) Sin codificacion de canal.
%   2) Con Hamming(7,4).
%
% Importante para sustentar:
%   Hamming no siempre mejora. A bajo Eb/N0 puede empeorar porque el canal
%   introduce varios errores en un mismo bloque de 7 bits. Hamming(7,4) solo
%   corrige un error por bloque.

    % Se limita la cantidad de bits para que MATLAB Online no tarde demasiado.
    % Tambien se fuerza multiplo de 4 para que Hamming(7,4) pueda operar.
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
    seedUncoded = zeros(size(EbNoDb));
    seedCoded = zeros(size(EbNoDb));

    for i = 1:numel(EbNoDb)
        % --------- Rama sin codificacion ---------
        seedUncoded(i) = cfg.seedCurves + i;
        rng(seedUncoded(i), 'twister');
        [bitsRx, ~] = transmitirBaseband16QAM(bits, EbNoDb(i), cfg, C, 1.0);
        berSimUncoded(i) = mean(double(bits ~= bitsRx));

        % --------- Rama codificada Hamming(7,4) ---------
        seedCoded(i) = cfg.seedCurves + 1000 + i;
        rng(seedCoded(i), 'twister');
        [bitsCodedRx, ~] = transmitirBaseband16QAM(bitsCoded, EbNoDb(i), cfg, C, cfg.RcHamming);
        berRawCoded(i) = mean(double(bitsCoded ~= bitsCodedRx));
        [bitsDecoded, ~] = hamming74Decodificar(bitsCodedRx);
        bitsDecoded = bitsDecoded(1:numel(bits));
        berSimCoded(i) = mean(double(bits ~= bitsDecoded));

        % --------- Teoria aproximada ---------
        ebnoLin = 10^(EbNoDb(i)/10);
        berTeoUncoded(i) = berTeorica16QAMGray(ebnoLin, cfg.M, cfg.k);

        % Para la rama codificada se aplica penalizacion por tasa Rc. Luego se
        % aproxima el efecto de Hamming suponiendo un canal binario simetrico.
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
    curvas.seedUncoded = seedUncoded;
    curvas.seedCoded = seedCoded;
end
