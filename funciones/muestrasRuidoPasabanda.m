function muestras = muestrasRuidoPasabanda(noisePassband, tx, cfg)
%MUESTRASRUIDOPASABANDA Procesa ruido puro para calibrar sigma pasabanda.
    [zMf, sampleIdx] = salidaFiltroAdaptadoPasabanda(noisePassband, tx, cfg);
    muestras = zMf(sampleIdx);
end
