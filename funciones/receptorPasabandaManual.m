function rx = receptorPasabandaManual(r, tx, cfg, C)
%RECEPTORPASABANDAMANUAL Demodulacion coherente + filtro adaptado + decision.
    [zMf, sampleIdx, zMix] = salidaFiltroAdaptadoPasabanda(r, tx, cfg);
    symbolsHat = zMf(sampleIdx);
    bitsHat = demapearSimbolos16QAM(symbolsHat, C);
    rx.zMix = zMix;
    rx.zMf = zMf;
    rx.sampleIdx = sampleIdx;
    rx.symbolsHat = symbolsHat;
    rx.bits = bitsHat(1:numel(tx.bits));
end
