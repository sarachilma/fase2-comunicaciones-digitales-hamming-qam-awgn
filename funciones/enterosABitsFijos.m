function bits = enterosABitsFijos(valores, nBits)
%ENTEROSABITSFIJOS Convierte enteros no negativos a bits MSB primero.
% No usa de2bi. Cada entero queda representado con longitud fija nBits.

    valores = uint32(valores(:).');
    N = numel(valores);
    bits = zeros(1, N*nBits, 'uint8');

    for i = 1:N
        v = valores(i);
        for b = 1:nBits
            peso = uint32(2^(nBits-b));
            if v >= peso
                bits((i-1)*nBits + b) = 1;
                v = v - peso;
            end
        end
    end
end
