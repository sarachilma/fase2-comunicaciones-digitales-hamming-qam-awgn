function [zMf, sampleIdx, zMix] = salidaFiltroAdaptadoPasabanda(r, tx, cfg)
%SALIDAFILTROADAPTADOPASABANDA Baja a banda base y filtra con SRRC.
    assertCond(numel(r) == numel(tx.t), 'RX:Longitud', 'La senal recibida y el tiempo no coinciden.');
    t = tx.t;
    I = sqrt(2) * r .* cos(2*pi*cfg.fc*t);
    Q = -sqrt(2) * r .* sin(2*pi*cfg.fc*t);
    zMix = I + 1j*Q;
    zMf = conv(zMix, tx.h, 'full');
    idx0 = 2*tx.gd + 1;
    sampleIdx = idx0 : cfg.sps : idx0 + (tx.Nsym - 1)*cfg.sps;
    assertCond(all(sampleIdx >= 1) && all(sampleIdx <= numel(zMf)), 'RX:Muestreo', 'Indices de muestreo fuera de rango.');
end
