function guardarFiguraActual(cfg, nombre)
%GUARDARFIGURAACTUAL Guarda la figura activa si cfg.saveFigures es verdadero.
    if cfg.saveFigures
        archivo = fullfile(cfg.outputDir, nombre);
        try
            saveas(gcf, archivo);
        catch ME
            warning('Figura:Guardar', 'No se pudo guardar %s. Detalle: %s', archivo, ME.message);
        end
    end
end
