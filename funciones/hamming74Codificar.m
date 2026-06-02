function codedBits = hamming74Codificar(dataBits)
%HAMMING74CODIFICAR Codificador Hamming(7,4) sistematico.
%
% Entrada:
%   dataBits : vector fila/columna con bits 0/1. Longitud multiplo de 4.
%
% Salida:
%   codedBits: por cada 4 bits de datos se producen 7 bits codificados.
%
% Estructura usada:
%   [p1 p2 d1 p4 d2 d3 d4]
%
% Donde p1, p2 y p4 son bits de paridad. Esta ubicacion permite que el
% sindrome binario indique directamente la posicion del error en el bloque.

    dataBits = uint8(dataBits(:).');
    assertCond(all(dataBits==0 | dataBits==1), 'Hamming:Bits', 'Los datos deben ser bits 0/1.');
    assertCond(mod(numel(dataBits),4)==0, 'Hamming:Longitud', 'Hamming(7,4) necesita multiplos de 4 bits.');

    % Numero de palabras de 4 bits que se van a codificar.
    N = numel(dataBits)/4;
    codedBits = zeros(1, N*7, 'uint8');

    for n = 1:N
        % Extraer el bloque de datos actual: d1 d2 d3 d4.
        d = dataBits((n-1)*4 + 1 : n*4);
        d1 = d(1); d2 = d(2); d3 = d(3); d4 = d(4);

        % Paridades pares. Se usa xor para suma modulo 2.
        % p1 revisa posiciones 1,3,5,7 -> p1,d1,d2,d4
        % p2 revisa posiciones 2,3,6,7 -> p2,d1,d3,d4
        % p4 revisa posiciones 4,5,6,7 -> p4,d2,d3,d4
        p1 = uint8(xor(xor(logical(d1), logical(d2)), logical(d4)));
        p2 = uint8(xor(xor(logical(d1), logical(d3)), logical(d4)));
        p4 = uint8(xor(xor(logical(d2), logical(d3)), logical(d4)));

        % Bloque final de 7 bits.
        codedBits((n-1)*7 + 1 : n*7) = [p1 p2 d1 p4 d2 d3 d4];
    end
end
