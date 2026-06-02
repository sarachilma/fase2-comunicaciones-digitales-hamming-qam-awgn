function berOut = berTeoricaHamming74Aprox(p)
%BERTEORICAHAMMING74APROX BER esperada luego de Hamming(7,4) sobre un BSC.
% p es la BER de los bits codificados antes de decodificar.
% Se enumeran todos los mensajes y todos los patrones de error de 7 bits.

    p = min(max(p, 0), 1);
    totalErr = 0;
    totalBits = 0;

    for msg = 0:15
        d = enterosABitsFijos(uint32(msg), 4);
        c = hamming74Codificar(d);
        for ep = 0:127
            e = enterosABitsFijos(uint32(ep), 7);
            w = sum(double(e));
            prob = (p^w) * ((1-p)^(7-w));
            r = uint8(xor(logical(c), logical(e)));
            [dh, ~] = hamming74Decodificar(r);
            totalErr = totalErr + prob * sum(double(d ~= dh));
        end
        totalBits = totalBits + 4;
    end

    berOut = totalErr / totalBits;
    berOut = min(max(berOut, 0), 1);
end
