function validarHamming74Exhaustivo()
%VALIDARHAMMING74EXHAUSTIVO Prueba los 16 mensajes y los 7 errores simples.

    for valor = 0:15
        d = enterosABitsFijos(uint32(valor), 4);
        c = hamming74Codificar(d);
        [d0, ~] = hamming74Decodificar(c);
        assertCond(isequal(d, d0), 'Test:HammingSinError', 'Hamming fallo sin error.');
        for pos = 1:7
            r = c;
            r(pos) = uint8(1 - r(pos));
            [dh, ~] = hamming74Decodificar(r);
            assertCond(isequal(d, dh), 'Test:Hamming1Error', 'Hamming no corrigio un error simple.');
        end
    end
end
