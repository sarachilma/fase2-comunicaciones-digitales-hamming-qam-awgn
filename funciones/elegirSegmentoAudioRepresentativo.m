function [idxInicio, idxFin, tInicio] = elegirSegmentoAudioRepresentativo(x, Fs, ventanaSeg)
%ELEGIRSEGMENTOAUDIOREPRESENTATIVO Escoge un tramo con energia alta.
%
% En la primera version se graficaban los primeros 0.04 s. Si el audio
% empezaba en silencio, la figura no explicaba bien el resultado. Esta funcion
% recorre el audio por ventanas y elige la de mayor energia RMS.

    x = double(x);
    N = size(x,1);
    L = max(8, min(round(ventanaSeg*Fs), N));

    % Si el audio es muy corto, se grafica todo.
    if N <= L
        idxInicio = 1;
        idxFin = N;
        tInicio = 0;
        return;
    end

    % Energia por muestra sumando canales. Se usa convolucion con una ventana
    % rectangular para calcular energia local de forma sencilla.
    energiaInstantanea = mean(x.^2, 2);
    energiaVentana = conv(energiaInstantanea, ones(L,1), 'valid')/L;

    % Evita escoger exactamente el inicio si hay empate numerico.
    [~, pos] = max(energiaVentana);
    idxInicio = pos;
    idxFin = min(pos + L - 1, N);
    tInicio = (idxInicio - 1)/Fs;
end
