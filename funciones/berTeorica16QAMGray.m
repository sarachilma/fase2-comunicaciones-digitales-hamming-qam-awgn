function ber = berTeorica16QAMGray(EbNoLin, M, k)
%BERTEORICA16QAMGRAY Aproximacion teorica BER para M-QAM cuadrada Gray en AWGN.
    argumento = sqrt((3*k/(M - 1)) * EbNoLin);
    Q = 0.5 * erfc(argumento / sqrt(2));
    ber = (4/k) * (1 - 1/sqrt(M)) * Q;
    ber = min(max(ber, 0), 1);
end
