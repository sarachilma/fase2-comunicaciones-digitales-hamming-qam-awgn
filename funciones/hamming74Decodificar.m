function [dataBits, info] = hamming74Decodificar(codedBits)
%HAMMING74DECODIFICAR Decodifica Hamming(7,4) y corrige 1 error por bloque.

    codedBits = uint8(codedBits(:).');
    assertCond(all(codedBits==0 | codedBits==1), 'Hamming:BitsRx', 'La entrada debe contener bits 0/1.');
    assertCond(mod(numel(codedBits),7)==0, 'Hamming:LongitudRx', 'La longitud codificada debe ser multiplo de 7.');

    N = numel(codedBits)/7;
    dataBits = zeros(1, N*4, 'uint8');
    numCorregidos = 0;
    numSyndromeNoCero = 0;
    syndromeCounts = zeros(1,7);

    for n = 1:N
        c = codedBits((n-1)*7 + 1 : n*7);
        s1 = mod(double(c(1)+c(3)+c(5)+c(7)), 2);
        s2 = mod(double(c(2)+c(3)+c(6)+c(7)), 2);
        s4 = mod(double(c(4)+c(5)+c(6)+c(7)), 2);
        pos = s1 + 2*s2 + 4*s4;
        if pos ~= 0
            numSyndromeNoCero = numSyndromeNoCero + 1;
            syndromeCounts(pos) = syndromeCounts(pos) + 1;
            c(pos) = uint8(1 - c(pos));
            numCorregidos = numCorregidos + 1;
        end
        dataBits((n-1)*4 + 1 : n*4) = [c(3) c(5) c(6) c(7)];
    end

    info.numBloques = N;
    info.numCorregidos = numCorregidos;
    info.numSyndromeNoCero = numSyndromeNoCero;
    info.syndromeCounts = syndromeCounts;
end
