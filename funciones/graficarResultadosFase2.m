function graficarResultadosFase2(cfg, audio, audioPCM, audioUncoded, audioCoded, C, curvas, demoPB, berAudioUncoded, berAudioCoded)
%GRAFICARRESULTADOSFASE2 Genera graficas finales de la practica.

    % Figura 1: curvas BER.
    figure('Name', 'BER vs EbNo - codificado y sin codificar', 'Position', [60 60 900 560]);
    minVal = 0.5 / max(curvas.numBitsInfo, 1);
    simU = reemplazarCerosBER(curvas.berSimUncoded, minVal);
    simC = reemplazarCerosBER(curvas.berSimCoded, minVal);
    teoU = reemplazarCerosBER(curvas.berTeoUncoded, minVal);
    teoC = reemplazarCerosBER(curvas.berTeoCoded, minVal);
    semilogy(curvas.EbNoDb, teoU, 'b-o', 'LineWidth', 2, 'DisplayName', 'Teorica sin codificar'); hold on;
    semilogy(curvas.EbNoDb, simU, 'r--s', 'LineWidth', 2, 'DisplayName', 'Simulada sin codificar');
    semilogy(curvas.EbNoDb, teoC, 'k-o', 'LineWidth', 2, 'DisplayName', 'Teorica aprox. Hamming(7,4)');
    semilogy(curvas.EbNoDb, simC, 'm--d', 'LineWidth', 2, 'DisplayName', 'Simulada Hamming(7,4)');
    grid on; xlabel('E_b/N_0 [dB]'); ylabel('BER');
    title('Curvas de desempeno BER vs E_b/N_0');
    legend('Location', 'southwest'); ylim([max(minVal/2, 1e-7) 1]);
    guardarFiguraActual(cfg, 'fig01_BER_codificada_sin_codificar.png');

    % Figura 2: comparacion temporal del audio.
    figure('Name', 'Audio original y recuperado', 'Position', [100 100 950 560]);
    Fs = audio.Fs;
    Nplot = min(round(0.04*Fs), size(audio.x,1));
    t = (0:Nplot-1)/Fs;
    canal = 1;
    plot(t, audio.x(1:Nplot, canal), 'LineWidth', 1.4, 'DisplayName', 'Original'); hold on;
    plot(t, audioPCM(1:Nplot, canal), '--', 'LineWidth', 1.2, 'DisplayName', 'PCM reconstruido');
    plot(t, audioUncoded(1:Nplot, canal), ':', 'LineWidth', 1.2, 'DisplayName', 'Recuperado sin codigo');
    plot(t, audioCoded(1:Nplot, canal), '-.', 'LineWidth', 1.2, 'DisplayName', 'Recuperado Hamming');
    grid on; xlabel('Tiempo [s]'); ylabel('Amplitud');
    title(sprintf('Comparacion de audio - Eb/N0 %.1f dB | BER sin codigo %.2e | BER Hamming %.2e', cfg.EbNoAudioDb, berAudioUncoded, berAudioCoded));
    legend('Location', 'best');
    guardarFiguraActual(cfg, 'fig02_audio_original_pcm_recuperado.png');

    % Figura 3: constelacion recibida en demo pasabanda.
    figure('Name', 'Constelacion recibida pasabanda', 'Position', [130 130 720 600]);
    N = min(3000, numel(demoPB.rx.symbolsHat));
    scatter(real(demoPB.rx.symbolsHat(1:N)), imag(demoPB.rx.symbolsHat(1:N)), 10, 'filled', 'DisplayName', 'Muestras recibidas'); hold on;
    scatter(real(C.symbols), imag(C.symbols), 110, 'r', 'filled', 'DisplayName', 'Simbolos ideales');
    th = (C.levels(1:end-1) + C.levels(2:end))/2;
    margen = 1.3*max(abs(C.levels));
    for i = 1:numel(th)
        plot([th(i) th(i)], [-margen margen], 'k:');
        plot([-margen margen], [th(i) th(i)], 'k:');
    end
    grid on; axis equal; xlabel('I'); ylabel('Q');
    title(sprintf('Constelacion 16-QAM recibida - demo pasabanda - BER %.2e', demoPB.ber));
    legend('Location', 'northeastoutside'); xlim([-margen margen]); ylim([-margen margen]);
    guardarFiguraActual(cfg, 'fig03_constelacion_pasabanda.png');

    % Figura 4: diagrama del ojo manual de la componente I.
    figure('Name', 'Diagrama del ojo manual', 'Position', [160 160 850 550]); hold on;
    muestras = real(demoPB.rx.zMf);
    tEye = (-cfg.sps:cfg.sps-1)/cfg.sps;
    maxTrazas = min(250, numel(demoPB.rx.sampleIdx));
    trazas = 0;
    for n = 1:maxTrazas
        c = demoPB.rx.sampleIdx(n);
        i1 = c - cfg.sps;
        i2 = c + cfg.sps - 1;
        if i1 >= 1 && i2 <= numel(muestras)
            plot(tEye, muestras(i1:i2), 'LineWidth', 0.45);
            trazas = trazas + 1;
        end
    end
    grid on; xlabel('Tiempo normalizado t/T'); ylabel('Componente I filtrada');
    title(sprintf('Diagrama del ojo manual - %d trazas', trazas));
    yl = ylim; plot([0 0], yl, 'r--', 'LineWidth', 1.5);
    guardarFiguraActual(cfg, 'fig04_diagrama_ojo_manual.png');

    % Figura 5: espectro pasabanda.
    figure('Name', 'Espectro pasabanda', 'Position', [190 190 850 550]);
    [f, psdDb] = espectroManual(demoPB.sPassband, cfg.fsWave);
    plot(f, psdDb, 'LineWidth', 1.2); grid on; hold on;
    yl = [-80 5]; ylim(yl); xlim([-cfg.fsWave/2 cfg.fsWave/2]);
    bw = demoPB.BWTeorico;
    bordes = [cfg.fc-bw/2 cfg.fc+bw/2 -cfg.fc-bw/2 -cfg.fc+bw/2];
    for i = 1:numel(bordes)
        plot([bordes(i) bordes(i)], yl, 'r--');
    end
    plot([cfg.fc cfg.fc], yl, 'g-'); plot([-cfg.fc -cfg.fc], yl, 'g-');
    xlabel('Frecuencia [Hz]'); ylabel('PSD normalizada [dB]');
    title(sprintf('Espectro pasabanda normalizado - BW teorico %.1f Hz', bw));
    guardarFiguraActual(cfg, 'fig05_espectro_pasabanda.png');

    if cfg.closeFiguresAtEnd
        close all;
    end
end
