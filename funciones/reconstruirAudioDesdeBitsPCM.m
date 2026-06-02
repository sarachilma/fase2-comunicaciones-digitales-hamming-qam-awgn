function xRec = reconstruirAudioDesdeBitsPCM(bits, pcmInfo)
%RECONSTRUIRAUDIODESDEBITSPCM Reconstruye el audio desde bits PCM.
%
% Esta funcion realiza el proceso inverso de cuantificarCodificarPCM:
%   bits -> enteros -> amplitudes aproximadas -> matriz de audio original.

    nBits = pcmInfo.nBits;
    nValores = prod(pcmInfo.sizeOriginal);
    nNecesarios = nValores * nBits;
    assertCond(numel(bits) >= nNecesarios, 'PCM:BitsInsuficientes', 'No hay bits suficientes para reconstruir el audio.');

    % Recortar posibles bits de relleno.
    bits = bits(1:nNecesarios);

    % Bits de longitud fija a enteros. No usa bi2de.
    indices = bitsFijosAEnteros(bits, nBits);
    L = 2^nBits;

    % Conversion inversa del indice a amplitud en [-1,1].
    xVec = (double(indices) / (L - 1)) * 2 - 1;
    xRec = reshape(xVec, pcmInfo.sizeOriginal);
    xRec = max(min(xRec, 1), -1);
end
