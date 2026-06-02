function C = construirConstelacion16QAM()
%CONSTRUIRCONSTELACION16QAM Constelacion 16-QAM cuadrada con Gray por eje.

    gray4 = uint8([0 0; 0 1; 1 1; 1 0]);
    levels = [-3 -1 1 3] / sqrt(10);

    bitLabels = zeros(16, 4, 'uint8');
    symbols = zeros(1, 16);
    idx = 1;
    for q = 1:4
        for i = 1:4
            bitLabels(idx,:) = [gray4(i,:), gray4(q,:)];
            symbols(idx) = levels(i) + 1j*levels(q);
            idx = idx + 1;
        end
    end

    C.gray4 = gray4;
    C.levels = levels;
    C.bitLabels = bitLabels;
    C.symbols = symbols;
    C.Es = mean(abs(symbols).^2);
    assertCond(abs(C.Es - 1) < 1e-12, 'Constelacion:Es', 'La constelacion no quedo normalizada a Es=1.');
end
