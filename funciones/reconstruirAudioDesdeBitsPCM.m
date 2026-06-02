function xRec = reconstruirAudioDesdeBitsPCM(bits, pcmInfo)
%RECONSTRUIRAUDIODESDEBITSPCM Reconstruye audio desde bits PCM de longitud fija.

    nBits = pcmInfo.nBits;
    nValores = prod(pcmInfo.sizeOriginal);
    nNecesarios = nValores * nBits;
    assertCond(numel(bits) >= nNecesarios, 'PCM:BitsInsuficientes', 'No hay bits suficientes para reconstruir el audio.');

    bits = bits(1:nNecesarios);
    indices = bitsFijosAEnteros(bits, nBits);
    L = 2^nBits;
    xVec = (double(indices) / (L - 1)) * 2 - 1;
    xRec = reshape(xVec, pcmInfo.sizeOriginal);
    xRec = max(min(xRec, 1), -1);
end
