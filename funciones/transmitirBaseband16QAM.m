function [bitsRx, info] = transmitirBaseband16QAM(bitsTx, EbNoDb, cfg, C, codeRate)
%TRANSMITIRBASEBAND16QAM Modelo equivalente AWGN: y = s + n.
% codeRate = 1 para sin codificar, 4/7 para bits codificados Hamming.

    bitsTx = uint8(bitsTx(:).');
    assertCond(codeRate > 0 && codeRate <= 1, 'Canal:Rate', 'codeRate debe estar en (0,1].');

    nOriginal = numel(bitsTx);
    pad = mod(cfg.k - mod(nOriginal, cfg.k), cfg.k);
    if pad > 0
        bitsPadded = [bitsTx zeros(1, pad, 'uint8')];
    else
        bitsPadded = bitsTx;
    end

    symbolsTx = mapearBits16QAM(bitsPadded, C);
    EbNoLin = 10^(EbNoDb/10);
    Es = C.Es;
    EbInfo = Es / (cfg.k * codeRate);
    N0 = EbInfo / EbNoLin;
    sigma = sqrt(N0/2);

    noise = sigma * (randn(1, numel(symbolsTx)) + 1j*randn(1, numel(symbolsTx)));
    symbolsRx = symbolsTx + noise;
    bitsRxPad = demapearSimbolos16QAM(symbolsRx, C);
    bitsRx = bitsRxPad(1:nOriginal);

    info.EbNoDb = EbNoDb;
    info.EbNoLin = EbNoLin;
    info.Es = Es;
    info.EbInfo = EbInfo;
    info.N0 = N0;
    info.sigma = sigma;
    info.padBits = pad;
    info.numSymbols = numel(symbolsTx);
    info.symbolsTx = symbolsTx;
    info.symbolsRx = symbolsRx;
end
