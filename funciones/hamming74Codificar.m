function codedBits = hamming74Codificar(dataBits)
%HAMMING74CODIFICAR Codificador Hamming(7,4) sistematico.
% Posiciones: [p1 p2 d1 p4 d2 d3 d4]

    dataBits = uint8(dataBits(:).');
    assertCond(all(dataBits==0 | dataBits==1), 'Hamming:Bits', 'Los datos deben ser bits 0/1.');
    assertCond(mod(numel(dataBits),4)==0, 'Hamming:Longitud', 'Hamming(7,4) necesita multiplos de 4 bits.');

    N = numel(dataBits)/4;
    codedBits = zeros(1, N*7, 'uint8');

    for n = 1:N
        d = dataBits((n-1)*4 + 1 : n*4);
        d1 = d(1); d2 = d(2); d3 = d(3); d4 = d(4);
        p1 = uint8(xor(xor(logical(d1), logical(d2)), logical(d4)));
        p2 = uint8(xor(xor(logical(d1), logical(d3)), logical(d4)));
        p4 = uint8(xor(xor(logical(d2), logical(d3)), logical(d4)));
        codedBits((n-1)*7 + 1 : n*7) = [p1 p2 d1 p4 d2 d3 d4];
    end
end
