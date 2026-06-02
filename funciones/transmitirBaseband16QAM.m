function [bitsRx, info] = transmitirBaseband16QAM(bitsTx, EbNoDb, cfg, C, codeRate)
%TRANSMITIRBASEBAND16QAM Canal AWGN discreto equivalente para 16-QAM.
%
% Modelo teorico usado:
%   y_n = s_n + z_n
%
% Donde:
%   s_n es el simbolo 16-QAM transmitido.
%   z_n es ruido complejo gaussiano con partes I y Q independientes.
%
% La simulacion principal de BER se hace en banda base equivalente porque es
% el modelo que se compara directamente contra la teoria de 16-QAM en AWGN.
%
% codeRate:
%   1       -> rama sin codificar.
%   4/7     -> rama codificada con Hamming(7,4).

    bitsTx = uint8(bitsTx(:).');
    assertCond(codeRate > 0 && codeRate <= 1, 'Canal:Rate', 'codeRate debe estar en (0,1].');

    % 16-QAM necesita grupos de 4 bits. Si falta algun bit, se rellena con
    % ceros y al final se recorta para regresar a la longitud original.
    nOriginal = numel(bitsTx);
    pad = mod(cfg.k - mod(nOriginal, cfg.k), cfg.k);
    if pad > 0
        bitsPadded = [bitsTx zeros(1, pad, 'uint8')];
    else
        bitsPadded = bitsTx;
    end

    % Transmisor: bits -> simbolos complejos 16-QAM.
    symbolsTx = mapearBits16QAM(bitsPadded, C);

    % Relacion Eb/N0 en escala lineal.
    EbNoLin = 10^(EbNoDb/10);
    Es = C.Es;

    % Energia por bit de informacion. Si hay codigo con tasa Rc<1, la energia
    % por bit de informacion se reparte considerando esa tasa.
    EbInfo = Es / (cfg.k * codeRate);
    N0 = EbInfo / EbNoLin;

    % Ruido complejo: cada dimension I/Q tiene varianza N0/2.
    sigma = sqrt(N0/2);
    noise = sigma * (randn(1, numel(symbolsTx)) + 1j*randn(1, numel(symbolsTx)));

    % Canal AWGN discreto equivalente.
    symbolsRx = symbolsTx + noise;

    % Receptor: decision por distancia minima -> bits estimados.
    bitsRxPad = demapearSimbolos16QAM(symbolsRx, C);
    bitsRx = bitsRxPad(1:nOriginal);

    % Informacion de diagnostico para guardar en resumen/log.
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
