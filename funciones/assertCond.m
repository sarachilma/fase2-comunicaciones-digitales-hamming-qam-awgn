function assertCond(condicion, identificador, mensaje)
%ASSERTCOND Error controlado con identificador propio.
    if ~condicion
        error(identificador, '%s', mensaje);
    end
end
