function valores = bitsFijosAEnteros(bits, nBits)
%BITSFIJOSAENTEROS Convierte grupos de bits MSB primero a enteros.
% No usa bi2de.

    bits = uint8(bits(:).');
    assertCond(mod(numel(bits), nBits)==0, 'Bits:Longitud', 'La longitud de bits no es multiplo de nBits.');

    N = numel(bits)/nBits;
    valores = zeros(1, N, 'uint32');
    pesos = uint32(2.^(nBits-1:-1:0));

    for i = 1:N
        grupo = bits((i-1)*nBits + 1 : i*nBits);
        acc = uint32(0);
        for b = 1:nBits
            if grupo(b) ~= 0
                acc = acc + pesos(b);
            end
        end
        valores(i) = acc;
    end
end
