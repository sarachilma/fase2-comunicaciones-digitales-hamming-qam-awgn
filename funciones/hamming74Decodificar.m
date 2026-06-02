function [dataBits, info] = hamming74Decodificar(codedBits)
%HAMMING74DECODIFICAR Decodifica Hamming(7,4) y corrige 1 error por bloque.
%
% Entrada:
%   codedBits : vector de bits recibidos. Longitud multiplo de 7.
%
% Salidas:
%   dataBits  : bits de informacion recuperados.
%   info      : estructura con estadisticas del proceso de correccion.
%
% Idea del sindrome:
%   s1, s2 y s4 indican si fallan las paridades de las posiciones 1,2 y 4.
%   La posicion estimada del error se calcula como pos = s1 + 2*s2 + 4*s4.
%   Si pos = 0, no se detecta error. Si pos esta entre 1 y 7, se invierte
%   ese bit. Esto corrige exactamente un error por bloque.

    codedBits = uint8(codedBits(:).');
    assertCond(all(codedBits==0 | codedBits==1), 'Hamming:BitsRx', 'La entrada debe contener bits 0/1.');
    assertCond(mod(numel(codedBits),7)==0, 'Hamming:LongitudRx', 'La longitud codificada debe ser multiplo de 7.');

    N = numel(codedBits)/7;
    dataBits = zeros(1, N*4, 'uint8');
    numCorregidos = 0;
    numSyndromeNoCero = 0;
    syndromeCounts = zeros(1,7);

    for n = 1:N
        % Bloque recibido: [p1 p2 d1 p4 d2 d3 d4]
        c = codedBits((n-1)*7 + 1 : n*7);

        % Verificaciones de paridad. Si la suma modulo 2 no da cero, la
        % respectiva paridad fallo.
        s1 = mod(double(c(1)+c(3)+c(5)+c(7)), 2);
        s2 = mod(double(c(2)+c(3)+c(6)+c(7)), 2);
        s4 = mod(double(c(4)+c(5)+c(6)+c(7)), 2);

        % El sindrome convertido a decimal da la posicion del bit erroneo.
        pos = s1 + 2*s2 + 4*s4;

        if pos ~= 0
            numSyndromeNoCero = numSyndromeNoCero + 1;
            syndromeCounts(pos) = syndromeCounts(pos) + 1;

            % Correccion: invertir el bit sospechoso.
            c(pos) = uint8(1 - c(pos));
            numCorregidos = numCorregidos + 1;
        end

        % Se extraen solo los bits de informacion.
        dataBits((n-1)*4 + 1 : n*4) = [c(3) c(5) c(6) c(7)];
    end

    info.numBloques = N;
    info.numCorregidos = numCorregidos;
    info.numSyndromeNoCero = numSyndromeNoCero;
    info.syndromeCounts = syndromeCounts;
end
