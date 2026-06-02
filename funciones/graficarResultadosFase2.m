function graficarResultadosFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, C, curvas, demoPB, berAudioUncoded, berAudioCoded)
%GRAFICARRESULTADOSFASE2 Genera las figuras principales de la simulacion.
%
% Las figuras se guardan con fondo blanco para que sean legibles en informe,
% presentacion o captura de pantalla. No se usa eyediagram ni funciones de
% graficacion especializadas de comunicaciones.

    % ----------------------- FIGURA 1: BER -----------------------------
    fig = figure('Name', 'BER vs EbNo - codificado y sin codificar', 'Position', [60 60 900 560], 'Color', cfg.figBackground);
    minVal = 0.5 / max(curvas.numBitsInfo, 1); % reemplazo visual para BER=0 en escala log.
    simU = reemplazarCerosBER(curvas.berSimUncoded, minVal);
    simC = reemplazarCerosBER(curvas.berSimCoded, minVal);
    teoU = reemplazarCerosBER(curvas.berTeoUncoded, minVal);
    teoC = reemplazarCerosBER(curvas.berTeoCoded, minVal);
    semilogy(curvas.EbNoDb, teoU, 'o-', 'LineWidth', 2, 'DisplayName', 'Teorica sin codificar'); hold on;
    semilogy(curvas.EbNoDb, simU, 's--', 'LineWidth', 2, 'DisplayName', 'Simulada sin codificar');
    semilogy(curvas.EbNoDb, teoC, 'o-', 'LineWidth', 2, 'DisplayName', 'Teorica aprox. Hamming(7,4)');
    semilogy(curvas.EbNoDb, simC, 'd--', 'LineWidth', 2, 'DisplayName', 'Simulada Hamming(7,4)');
    grid on; xlabel('E_b/N_0 [dB]'); ylabel('BER');
    title('Curvas de desempeno BER vs E_b/N_0');
    legend('Location', 'southwest'); ylim([max(minVal/2, 1e-7) 1]);
    set(gca, 'Color', 'w');
    guardarFiguraActual(cfg, 'fig01_BER_codificada_sin_codificar.png');

    % ----------------------- FIGURA 2: AUDIO ---------------------------
    % Ahora se elige automaticamente un tramo con energia alta; esto evita
    % mostrar solo silencio inicial y hace mas clara la sustentacion visual.
    fig = figure('Name', 'Audio original y recuperado', 'Position', [100 100 980 580], 'Color', cfg.figBackground);
    Fs = audio.Fs;
    [idx1, idx2, t0] = elegirSegmentoAudioRepresentativo(audioPCM(:,1), Fs, cfg.audioPlotWindowSeconds);
    idx = idx1:idx2;
    t = (idx-1)/Fs;
    canal = 1;
    plot(t, audio.x(idx, canal), 'LineWidth', 1.4, 'DisplayName', 'Original'); hold on;
    plot(t, audioPCM(idx, canal), '--', 'LineWidth', 1.2, 'DisplayName', 'PCM reconstruido');
    plot(t, audioUncoded(idx, canal), ':', 'LineWidth', 1.2, 'DisplayName', 'Recuperado sin codigo');
    plot(t, audioCoded(idx, canal), '-.', 'LineWidth', 1.2, 'DisplayName', 'Recuperado Hamming');
    grid on; xlabel('Tiempo [s]'); ylabel('Amplitud');
    title(sprintf('Audio recuperado - tramo desde %.3f s | Eb/N0 %.1f dB | BER sin codigo %.2e | BER Hamming %.2e', t0, cfg.EbNoAudioDb, berAudioUncoded, berAudioCoded));
    legend('Location', 'best');
    set(gca, 'Color', 'w');
    guardarFiguraActual(cfg, 'fig02_audio_original_pcm_recuperado.png');

    % ----------------------- FIGURA 3: CONSTELACION --------------------
    fig = figure('Name', 'Constelacion recibida pasabanda', 'Position', [130 130 760 620], 'Color', cfg.figBackground);
    N = min(3000, numel(demoPB.rx.symbolsHat));
    scatter(real(demoPB.rx.symbolsHat(1:N)), imag(demoPB.rx.symbolsHat(1:N)), 10, 'filled', 'DisplayName', 'Muestras recibidas'); hold on;
    scatter(real(C.symbols), imag(C.symbols), 110, 'filled', 'DisplayName', 'Simbolos ideales');
    th = (C.levels(1:end-1) + C.levels(2:end))/2;
    margen = 1.3*max(abs(C.levels));
    for i = 1:numel(th)
        if i == 1
            plot([th(i) th(i)], [-margen margen], 'k:', 'LineWidth', 1.1, 'DisplayName', 'Fronteras de decision');
        else
            plot([th(i) th(i)], [-margen margen], 'k:', 'LineWidth', 1.1, 'HandleVisibility', 'off');
        end
        plot([-margen margen], [th(i) th(i)], 'k:', 'LineWidth', 1.1, 'HandleVisibility', 'off');
    end
    grid on; axis equal; xlabel('Componente I'); ylabel('Componente Q');
    title(sprintf('Constelacion 16-QAM recibida - demo pasabanda - BER %.2e', demoPB.ber));
    legend('Location', 'northeastoutside'); xlim([-margen margen]); ylim([-margen margen]);
    set(gca, 'Color', 'w');
    guardarFiguraActual(cfg, 'fig03_constelacion_pasabanda.png');

    % ----------------------- FIGURA 4: OJO MANUAL ----------------------
    fig = figure('Name', 'Diagrama del ojo manual', 'Position', [160 160 870 560], 'Color', cfg.figBackground); hold on;
    muestras = real(demoPB.rx.zMf);
    tEye = (-cfg.sps:cfg.sps-1)/cfg.sps;
    maxTrazas = min(250, numel(demoPB.rx.sampleIdx));
    trazas = 0;
    for n = 1:maxTrazas
        c = demoPB.rx.sampleIdx(n);
        i1 = c - cfg.sps;
        i2 = c + cfg.sps - 1;
        if i1 >= 1 && i2 <= numel(muestras)
            plot(tEye, muestras(i1:i2), 'LineWidth', 0.45, 'HandleVisibility', 'off');
            trazas = trazas + 1;
        end
    end
    % Umbrales de decision de la componente I de 16-QAM.
    th = (C.levels(1:end-1) + C.levels(2:end))/2;
    for i = 1:numel(th)
        plot([min(tEye) max(tEye)], [th(i) th(i)], 'k:', 'LineWidth', 1.0, 'HandleVisibility', 'off');
    end
    grid on; xlabel('Tiempo normalizado t/T'); ylabel('Componente I filtrada');
    title(sprintf('Diagrama del ojo manual - %d trazas - linea roja: instante de muestreo', trazas));
    yl = ylim; plot([0 0], yl, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Instante optimo');
    legend('Location', 'best');
    set(gca, 'Color', 'w');
    guardarFiguraActual(cfg, 'fig04_diagrama_ojo_manual.png');

    % ----------------------- FIGURA 5: ESPECTRO ------------------------
    fig = figure('Name', 'Espectro pasabanda', 'Position', [190 190 870 560], 'Color', cfg.figBackground);
    [f, psdDb] = espectroManual(demoPB.sPassband, cfg.fsWave);
    plot(f, psdDb, 'LineWidth', 1.2, 'DisplayName', 'PSD estimada'); grid on; hold on;
    yl = [-80 5]; ylim(yl); xlim([-cfg.fsWave/2 cfg.fsWave/2]);
    bw = demoPB.BWTeorico;
    bordes = [cfg.fc-bw/2 cfg.fc+bw/2 -cfg.fc-bw/2 -cfg.fc+bw/2];
    for i = 1:numel(bordes)
        if i == 1
            plot([bordes(i) bordes(i)], yl, 'r--', 'DisplayName', 'Bordes BW teorico');
        else
            plot([bordes(i) bordes(i)], yl, 'r--', 'HandleVisibility', 'off');
        end
    end
    plot([cfg.fc cfg.fc], yl, 'k-', 'DisplayName', '+f_c');
    plot([-cfg.fc -cfg.fc], yl, 'k-', 'DisplayName', '-f_c');
    xlabel('Frecuencia [Hz]'); ylabel('PSD normalizada [dB]');
    title(sprintf('Espectro pasabanda normalizado - BW teorico %.1f Hz', bw));
    legend('Location', 'best');
    set(gca, 'Color', 'w');
    guardarFiguraActual(cfg, 'fig05_espectro_pasabanda.png');

    if cfg.closeFiguresAtEnd
        close all;
    end
end
