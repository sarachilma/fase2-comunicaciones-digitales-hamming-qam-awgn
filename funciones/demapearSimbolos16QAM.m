function bits = demapearSimbolos16QAM(symbolsRx, C)
%DEMAPEARSIMBOLOS16QAM Decision por distancia minima en I y Q.

    Nsym = numel(symbolsRx);
    bits = zeros(1, 4*Nsym, 'uint8');
    for n = 1:Nsym
        [~, idxI] = min(abs(real(symbolsRx(n)) - C.levels));
        [~, idxQ] = min(abs(imag(symbolsRx(n)) - C.levels));
        bits((n-1)*4 + 1 : n*4) = [C.gray4(idxI,:), C.gray4(idxQ,:)];
    end
end
