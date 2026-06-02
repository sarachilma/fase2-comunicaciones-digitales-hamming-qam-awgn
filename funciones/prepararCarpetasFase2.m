function prepararCarpetasFase2(cfg)
%PREPARARCARPETASFASE2 Crea carpetas requeridas si no existen.
    if ~exist(cfg.dataDir, 'dir')
        mkdir(cfg.dataDir);
    end
    if ~exist(cfg.outputDir, 'dir')
        mkdir(cfg.outputDir);
    end
end
