function validarConfiguracionFase2(cfg)
%VALIDARCONFIGURACIONFASE2 Detiene la ejecucion si un parametro no es valido.

    assertCond(isfield(cfg, 'projectRoot') && ~isempty(cfg.projectRoot), 'Config:Root', 'projectRoot no puede estar vacio.');
    assertCond(cfg.M == 16 && cfg.k == 4, 'Config:Mod', 'Esta version esta disenada para 16-QAM: M=16, k=4.');
    assertCond(cfg.nBitsPCM >= 4 && cfg.nBitsPCM <= 16 && mod(cfg.nBitsPCM,1)==0, ...
        'Config:PCM', 'nBitsPCM debe ser entero entre 4 y 16.');
    assertCond(cfg.audioSeconds >= 10, 'Config:Audio', 'audioSeconds debe ser al menos 10.');
    assertCond(all(cfg.EbNoVecDb >= 0), 'Config:EbNo', 'Los valores Eb/N0 deben ser no negativos.');
    assertCond(cfg.EbNoAudioDb >= 0, 'Config:EbNoAudio', 'EbNoAudioDb debe ser no negativo.');
    assertCond(cfg.rolloff >= 0 && cfg.rolloff <= 1, 'Config:Rolloff', 'rolloff debe estar entre 0 y 1.');
    assertCond(cfg.sps >= 8 && mod(cfg.sps,1)==0, 'Config:SPS', 'sps debe ser entero mayor o igual a 8.');
    assertCond(cfg.span >= 4 && mod(cfg.span,1)==0, 'Config:Span', 'span debe ser entero mayor o igual a 4.');
    assertCond(abs(cfg.fsWave - cfg.Rs*cfg.sps) < 1e-12, 'Config:FsWave', 'Debe cumplirse fsWave = Rs*sps.');

    BW = (1 + cfg.rolloff) * cfg.Rs;
    assertCond(cfg.fc > BW/2, 'Config:FcBaja', 'fc es demasiado baja: el espectro se acerca a DC.');
    assertCond((cfg.fc + BW/2) < cfg.fsWave/2, 'Config:FcAlta', 'fc es demasiado alta: supera Nyquist.');
    assertCond(abs(cfg.fc/cfg.Rs - round(cfg.fc/cfg.Rs)) < 1e-12, 'Config:FcRs', ...
        'Para esta demo se exige fc/Rs entero; facilita la demodulacion coherente discreta.');
end
