function symbols = mapearBits16QAM(bits, C)
%MAPEARBITS16QAM Convierte bits en simbolos complejos 16-QAM.
%
% Cada simbolo usa 4 bits:
%   b1 b2 -> componente I mediante 4-PAM Gray
%   b3 b4 -> componente Q mediante 4-PAM Gray

    bits = uint8(bits(:).');
    assertCond(all(bits==0 | bits==1), 'QAM:Bits', 'La entrada del modulador debe contener bits 0/1.');
    assertCond(mod(numel(bits),4)==0, 'QAM:Longitud', '16-QAM necesita multiplos de 4 bits.');

    N = numel(bits)/4;
    symbols = zeros(1,N);

    for n = 1:N
        b = bits((n-1)*4 + 1 : n*4);

        % indiceGray4PAM devuelve 1..4 segun el par de bits Gray.
        idxI = indiceGray4PAM(b(1), b(2));
        idxQ = indiceGray4PAM(b(3), b(4));

        % Simbolo complejo: I + jQ.
        symbols(n) = C.levels(idxI) + 1j*C.levels(idxQ);
    end
end
