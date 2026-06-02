function guardarFiguraActual(cfg, nombre)
%GUARDARFIGURAACTUAL Guarda la figura activa en resultados/.
%
% Se intenta usar exportgraphics porque produce PNG mas limpio. Si la version
% de MATLAB no lo soporta, se usa saveas como plan B.

    if ~cfg.saveFigures
        return;
    end

    ruta = fullfile(cfg.outputDir, nombre);
    fig = gcf;
    set(fig, 'Color', cfg.figBackground);

    try
        exportgraphics(fig, ruta, 'Resolution', cfg.exportResolutionDpi, 'BackgroundColor', cfg.figBackground);
    catch
        saveas(fig, ruta);
    end
end
