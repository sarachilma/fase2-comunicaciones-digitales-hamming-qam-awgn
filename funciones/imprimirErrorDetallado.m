function imprimirErrorDetallado(ME)
%IMPRIMIRERRORDETALLADO Muestra mensaje y pila de llamadas.
    fprintf(2, 'Identificador: %s\n', ME.identifier);
    fprintf(2, 'Mensaje      : %s\n', ME.message);
    for k = 1:numel(ME.stack)
        fprintf(2, '  en %s, funcion %s, linea %d\n', ME.stack(k).file, ME.stack(k).name, ME.stack(k).line);
    end
end
