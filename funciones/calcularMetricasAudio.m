function metricas = calcularMetricasAudio(audioOriginal, audioPCM, audioUncoded, audioCoded)
%CALCULARMETRICASAUDIO Calcula indicadores numericos de recuperacion de audio.
%
% Por que se compara contra audioPCM?
%   El audioPCM ya contiene el error inevitable de cuantificacion. Por eso,
%   para medir el dano producido por el canal, la referencia justa es el PCM
%   reconstruido antes de transmitir, no el audio analogico original.

    % Asegurar forma vector/ matriz compatible.
    audioOriginal = double(audioOriginal);
    audioPCM = double(audioPCM);
    audioUncoded = double(audioUncoded);
    audioCoded = double(audioCoded);

    % Potencia de referencia. eps evita division por cero si el audio tiene silencio.
    pOriginal = mean(audioOriginal(:).^2) + eps;
    pPCM = mean(audioPCM(:).^2) + eps;

    % Errores de cuantificacion y de transmision.
    ePCM = audioOriginal - audioPCM;
    eUncoded = audioPCM - audioUncoded;
    eCoded = audioPCM - audioCoded;

    metricas.snrPCMvsOriginal_dB = 10*log10(pOriginal/(mean(ePCM(:).^2) + eps));
    metricas.snrUncodedVsPCM_dB = 10*log10(pPCM/(mean(eUncoded(:).^2) + eps));
    metricas.snrCodedVsPCM_dB = 10*log10(pPCM/(mean(eCoded(:).^2) + eps));

    % Correlaciones: si el audio recuperado se parece mucho al PCM, se acercan a 1.
    metricas.corrPCMvsOriginal = correlacionManual(audioOriginal(:), audioPCM(:));
    metricas.corrUncodedVsPCM = correlacionManual(audioPCM(:), audioUncoded(:));
    metricas.corrCodedVsPCM = correlacionManual(audioPCM(:), audioCoded(:));

    % Numero de muestras alteradas por el canal. Una muestra cuenta como alterada
    % si al menos un canal tiene diferencia numerica apreciable.
    tol = 1e-12;
    difU = abs(audioPCM - audioUncoded) > tol;
    difC = abs(audioPCM - audioCoded) > tol;
    if isvector(difU)
        metricas.muestrasAlteradasUncoded = sum(difU(:));
        metricas.muestrasAlteradasCoded = sum(difC(:));
    else
        metricas.muestrasAlteradasUncoded = sum(any(difU, 2));
        metricas.muestrasAlteradasCoded = sum(any(difC, 2));
    end

    metricas.reduccionMuestrasAlteradas_pct = 100*(1 - metricas.muestrasAlteradasCoded/max(metricas.muestrasAlteradasUncoded,1));
    metricas.msePCMvsOriginal = mean(ePCM(:).^2);
    metricas.mseUncodedVsPCM = mean(eUncoded(:).^2);
    metricas.mseCodedVsPCM = mean(eCoded(:).^2);
end

function r = correlacionManual(x, y)
%CORRELACIONMANUAL Correlacion de Pearson sin usar corrcoef.
    x = double(x(:));
    y = double(y(:));
    x = x - mean(x);
    y = y - mean(y);
    den = sqrt(sum(x.^2)*sum(y.^2)) + eps;
    r = sum(x.*y)/den;
end
