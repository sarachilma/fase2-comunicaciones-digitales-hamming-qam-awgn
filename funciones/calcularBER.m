function [ber, errores, ncmp] = calcularBER(bitsTx, bitsRx)
%CALCULARBER Compara dos vectores de bits.
    ncmp = min(numel(bitsTx), numel(bitsRx));
    assertCond(ncmp > 0, 'BER:Vacio', 'No hay bits para calcular BER.');
    errores = sum(bitsTx(1:ncmp) ~= bitsRx(1:ncmp));
    ber = errores / ncmp;
end
