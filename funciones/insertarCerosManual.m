function y = insertarCerosManual(x, factor)
%INSERTARCEROSMANUAL Sobremuestreo por insercion de ceros.
    assertCond(factor >= 1 && mod(factor,1)==0, 'Upsample:Factor', 'El factor debe ser entero positivo.');
    y = zeros(1, numel(x)*factor);
    y(1:factor:end) = x;
end
