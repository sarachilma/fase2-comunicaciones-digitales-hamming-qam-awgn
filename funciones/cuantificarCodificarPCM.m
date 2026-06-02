function [bits, pcmInfo] = cuantificarCodificarPCM(x, nBits)
%CUANTIFICARCODIFICARPCM Cuantifica audio y lo codifica en bits fijos.
%
% Entrada:
%   x     : matriz de audio en rango aproximado [-1,1]. Filas=muestras.
%   nBits : bits por muestra PCM.
%
% Salida:
%   bits    : vector fila con la secuencia binaria transmitible.
%   pcmInfo : datos necesarios para reconstruir forma y niveles.
%
% Metodo:
%   1. Saturar a [-1,1].
%   2. Mapear amplitud continua a indice entero entre 0 y 2^nBits-1.
%   3. Convertir cada entero a palabra binaria de longitud fija.

    assertCond(nBits >= 1 && mod(nBits,1)==0, 'PCM:Bits', 'nBits debe ser entero positivo.');
    assertCond(all(isfinite(x(:))), 'PCM:Finito', 'El audio contiene NaN o Inf.');

    % Saturacion defensiva. Evita indices fuera de rango.
    xClip = max(min(x, 1), -1);
    if any(abs(xClip(:) - x(:)) > 0)
        warning('PCM:Clip', 'Se aplico saturacion a muestras fuera de [-1,1].');
    end

    % Numero de niveles PCM. Con 8 bits hay 256 niveles.
    L = 2^nBits;

    % Cuantificador uniforme: -1 -> 0, +1 -> L-1.
    indices = round((xClip + 1) * (L - 1) / 2);
    indices = max(min(indices, L-1), 0);
    indices = uint32(indices(:).');

    % Conversion manual de enteros a bits. No usa de2bi.
    bits = enterosABitsFijos(indices, nBits);

    % Se guarda informacion de forma y niveles para poder reconstruir.
    pcmInfo.nBits = nBits;
    pcmInfo.niveles = L;
    pcmInfo.sizeOriginal = size(x);
    pcmInfo.numMuestrasTotales = numel(x);
    pcmInfo.bitsPorMuestra = nBits;
    pcmInfo.indices = indices;
end
