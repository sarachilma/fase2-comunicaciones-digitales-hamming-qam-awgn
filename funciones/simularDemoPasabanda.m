function demo = simularDemoPasabanda(bitsDemo, cfg, C, EbNoDb)
%SIMULARDEMOPASABANDA Demostracion completa de transmision en pasabanda.
%
% Esta demo muestra los bloques fisicos/digitales del sistema:
%   bits -> 16-QAM -> SRRC -> modulacion I/Q pasabanda -> AWGN real
%        -> demodulacion coherente -> filtro adaptado -> muestreo -> decision
%
% La BER principal se calcula en banda base equivalente; esta demo se incluye
% para evidenciar granularidad y relacionar el codigo con el diagrama de clase.

    bitsDemo = uint8(bitsDemo(:).');
    bitsDemo = bitsDemo(1:floor(numel(bitsDemo)/cfg.k)*cfg.k);

    % Bits a simbolos complejos.
    symbols = mapearBits16QAM(bitsDemo, C);

    % Pulso SRRC manual. gd es el retardo de grupo del filtro.
    h = srrcManual(cfg.rolloff, cfg.span, cfg.sps);
    gd = (numel(h)-1)/2;

    % Sobremuestreo por insercion de ceros y conformacion de pulso.
    up = insertarCerosManual(symbols, cfg.sps);
    xbb = conv(up, h, 'full');

    % Modulacion a pasabanda real: 2*Re{s(t)*exp(j2*pi*fc*t)}.
    [s, t] = moduladorPasabandaManual(xbb, cfg);

    tx.bits = bitsDemo;
    tx.symbols = symbols;
    tx.h = h;
    tx.gd = gd;
    tx.xbb = xbb;
    tx.t = t;
    tx.Nsym = numel(symbols);

    % Primero se verifica que sin ruido la cadena pasabanda recupere todo.
    rxClean = receptorPasabandaManual(s, tx, cfg, C);
    [berClean, errClean, ~] = calcularBER(tx.bits, rxClean.bits);
    assertCond(errClean == 0, 'Passband:Noiseless', 'La demo pasabanda fallo sin ruido. Revise retardo, fc o filtro.');

    % Calibracion del ruido pasabanda: se pasa ruido puro por el receptor y se
    % escala para que las muestras antes del decisor tengan la varianza deseada.
    rng(cfg.seedPassband, 'twister');
    ruidoRef = randn(size(s));
    muestrasRef = muestrasRuidoPasabanda(ruidoRef, tx, cfg);
    muestrasRef = muestrasRef - mean(muestrasRef);
    varRef = mean(abs(muestrasRef).^2);

    EbNoLin = 10^(EbNoDb/10);
    N0 = C.Es/(cfg.k*EbNoLin);
    sigmaPass = sqrt(N0/varRef);

    % Canal AWGN pasabanda real.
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
    demo.N0 = N0;
    demo.varRefRuido = varRef;
    demo.BWTeorico = (1 + cfg.rolloff)*cfg.Rs;
end
