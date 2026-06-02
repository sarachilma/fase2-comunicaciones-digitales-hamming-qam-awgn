function demo = simularDemoPasabanda(bitsDemo, cfg, C, EbNoDb)
%SIMULARDEMOPASABANDA Muestra mapeo, SRRC, pasabanda, AWGN y recepcion coherente.

    bitsDemo = uint8(bitsDemo(:).');
    bitsDemo = bitsDemo(1:floor(numel(bitsDemo)/cfg.k)*cfg.k);
    symbols = mapearBits16QAM(bitsDemo, C);
    h = srrcManual(cfg.rolloff, cfg.span, cfg.sps);
    gd = (numel(h)-1)/2;

    up = insertarCerosManual(symbols, cfg.sps);
    xbb = conv(up, h, 'full');
    [s, t] = moduladorPasabandaManual(xbb, cfg);

    tx.bits = bitsDemo;
    tx.symbols = symbols;
    tx.h = h;
    tx.gd = gd;
    tx.xbb = xbb;
    tx.t = t;
    tx.Nsym = numel(symbols);

    rxClean = receptorPasabandaManual(s, tx, cfg, C);
    [berClean, errClean, ~] = calcularBER(tx.bits, rxClean.bits);
    assertCond(errClean == 0, 'Passband:Noiseless', 'La demo pasabanda fallo sin ruido. Revise retardo, fc o filtro.');

    rng(cfg.seedPassband, 'twister');
    ruidoRef = randn(size(s));
    muestrasRef = muestrasRuidoPasabanda(ruidoRef, tx, cfg);
    muestrasRef = muestrasRef - mean(muestrasRef);
    varRef = mean(abs(muestrasRef).^2);
    EbNoLin = 10^(EbNoDb/10);
    N0 = C.Es/(cfg.k*EbNoLin);
    sigmaPass = sqrt(N0/varRef);
    r = s + sigmaPass*randn(size(s));
    rx = receptorPasabandaManual(r, tx, cfg, C);
    [ber, err, ncmp] = calcularBER(tx.bits, rx.bits);

    demo.tx = tx;
    demo.rx = rx;
    demo.sPassband = s;
    demo.rPassband = r;
    demo.t = t;
    demo.h = h;
    demo.Nsym = numel(symbols);
    demo.berClean = berClean;
    demo.ber = ber;
    demo.err = err;
    demo.ncmp = ncmp;
    demo.EbNoDb = EbNoDb;
    demo.sigmaPass = sigmaPass;
    demo.BWTeorico = (1 + cfg.rolloff)*cfg.Rs;
end
