function [bits, pcmInfo] = cuantificarCodificarPCM(x, nBits)
%CUANTIFICARCODIFICARPCM Cuantificacion uniforme y codificacion binaria fija.
% Entrada x debe estar en [-1,1]. Salida bits es vector fila uint8 con 0/1.

    assertCond(nBits >= 1 && mod(nBits,1)==0, 'PCM:Bits', 'nBits debe ser entero positivo.');
    assertCond(all(isfinite(x(:))), 'PCM:Finito', 'El audio contiene NaN o Inf.');

    xClip = max(min(x, 1), -1);
    if any(abs(xClip(:) - x(:)) > 0)
        warning('PCM:Clip', 'Se aplico saturacion a muestras fuera de [-1,1].');
    end

    L = 2^nBits;
    indices = round((xClip + 1) * (L - 1) / 2);
    indices = max(min(indices, L-1), 0);
    indices = uint32(indices(:).');

    bits = enterosABitsFijos(indices, nBits);

    pcmInfo.nBits = nBits;
    pcmInfo.niveles = L;
    pcmInfo.sizeOriginal = size(x);
    pcmInfo.numMuestrasTotales = numel(x);
    pcmInfo.bitsPorMuestra = nBits;
    pcmInfo.indices = indices;
end
