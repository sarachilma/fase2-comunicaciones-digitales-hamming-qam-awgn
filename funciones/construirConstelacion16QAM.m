function C = construirConstelacion16QAM()
%CONSTRUIRCONSTELACION16QAM Crea la constelacion 16-QAM cuadrada Gray.
%
% 16-QAM se puede ver como dos modulaciones 4-PAM independientes:
%   eje I: niveles reales
%   eje Q: niveles imaginarios
%
% Se usa Gray por eje para que simbolos vecinos cambien solo 1 bit.
% Luego se normaliza la energia media de simbolo a Es = 1.

    % Niveles 4-PAM sin normalizar. La distancia entre niveles vecinos es 2.
    levelsRaw = [-3 -1 1 3];

    % Energia media de 16-QAM cuadrada con niveles ±1, ±3:
    % E[I^2] = 5, E[Q^2] = 5, entonces Es = 10.
    normFactor = sqrt(mean(levelsRaw.^2)*2);
    levels = levelsRaw / normFactor;

    % Orden Gray por eje:
    % 00 -> -3, 01 -> -1, 11 -> +1, 10 -> +3
    grayPairs = uint8([0 0; 0 1; 1 1; 1 0]);

    symbols = zeros(1,16);
    bits = zeros(16,4,'uint8');
    idx = 1;
    for i = 1:4
        for q = 1:4
            symbols(idx) = levels(i) + 1j*levels(q);
            bits(idx,:) = [grayPairs(i,:) grayPairs(q,:)];
            idx = idx + 1;
        end
    end

    C.levelsRaw = levelsRaw;
    C.levels = levels;
    C.grayPairs = grayPairs;
    C.symbols = symbols;
    C.bits = bits;
    C.Es = mean(abs(symbols).^2);
    C.normFactor = normFactor;
end
