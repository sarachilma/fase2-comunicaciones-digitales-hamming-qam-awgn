function imprimirErrorEnArchivo(ME, logFile)
%IMPRIMIRERRORENARCHIVO Agrega error al log incluso si diary falla.
    fid = fopen(logFile, 'a');
    if fid > 0
        fprintf(fid, '\nERROR CRITICO\n');
        fprintf(fid, 'Identificador: %s\n', ME.identifier);
        fprintf(fid, 'Mensaje: %s\n', ME.message);
        for k = 1:numel(ME.stack)
            fprintf(fid, 'en %s, funcion %s, linea %d\n', ME.stack(k).file, ME.stack(k).name, ME.stack(k).line);
        end
        fclose(fid);
    end
end
