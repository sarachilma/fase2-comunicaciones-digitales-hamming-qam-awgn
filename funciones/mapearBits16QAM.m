function symbols = mapearBits16QAM(bits, C)
%MAPEARBITS16QAM Bits -> simbolos 16-QAM Gray manual.

    bits = uint8(bits(:).');
    assertCond(mod(numel(bits), 4)==0, 'QAM:Bits', '16-QAM necesita multiplos de 4 bits.');
    Nsym = numel(bits)/4;
    symbols = zeros(1, Nsym);

    for n = 1:Nsym
        b = bits((n-1)*4 + 1 : n*4);
        idxI = indiceGray4PAM(b(1), b(2));
        idxQ = indiceGray4PAM(b(3), b(4));
        symbols(n) = C.levels(idxI) + 1j*C.levels(idxQ);
    end
end
