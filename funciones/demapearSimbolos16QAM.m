function bits = demapearSimbolos16QAM(symbolsRx, C)
%DEMAPEARSIMBOLOS16QAM Decide los simbolos recibidos por distancia minima.
%
% En 16-QAM cuadrada la decision se puede separar por ejes:
%   - Se busca el nivel I mas cercano.
%   - Se busca el nivel Q mas cercano.
%   - Luego se recuperan los pares Gray correspondientes.

    symbolsRx = symbolsRx(:).';
    N = numel(symbolsRx);
    bits = zeros(1, 4*N, 'uint8');

    for n = 1:N
        % Distancia absoluta al conjunto de niveles posibles.
        [~, idxI] = min(abs(real(symbolsRx(n)) - C.levels));
        [~, idxQ] = min(abs(imag(symbolsRx(n)) - C.levels));

        % Regresar de indices de niveles a bits Gray.
        bI = C.grayPairs(idxI,:);
        bQ = C.grayPairs(idxQ,:);
        bits((n-1)*4 + 1 : n*4) = [bI bQ];
    end
end
