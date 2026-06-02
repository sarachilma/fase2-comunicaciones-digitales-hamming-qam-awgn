# Fase II - Sistema de Comunicaciones Digital sobre AWGN

Proyecto MATLAB para la Fase II: audio PCM, codigo Hamming(7,4), modulacion 16-QAM manual, canal AWGN, recuperacion de audio y curvas BER codificadas/sin codificar.

## Que contiene

- `main_fase2_hamming_qam_audio.m`: ejecucion principal.
- `run_tests_fase2.m`: pruebas automaticas cortas.
- `funciones/`: modulos del transmisor, canal, receptor, PCM, Hamming, graficas y manejo de errores.
- `data/`: coloque aqui `audio_entrada.wav` si desea usar un audio propio.
- `resultados/`: se crea al ejecutar; contiene audios recuperados, graficas, CSV y log.

## Como ejecutar

1. Abra MATLAB en esta carpeta.
2. Opcional: ponga un audio de minimo 10 segundos en `data/audio_entrada.wav`.
3. Ejecute primero:

```matlab
run_tests_fase2
```

4. Si las pruebas pasan, ejecute:

```matlab
main_fase2_hamming_qam_audio
```

5. Revise la carpeta `resultados/`.

Si no existe `data/audio_entrada.wav`, el programa genera `data/audio_demo_10s.wav` para que la simulacion pueda correr de forma reproducible.

## Archivos generados

- `audio_original_usado.wav`
- `audio_pcm_reconstruido.wav`
- `audio_recuperado_sin_codificar.wav`
- `audio_recuperado_hamming74.wav`
- `resultados_BER.csv`
- `resumen_ejecucion.txt`
- `fig01_BER_codificada_sin_codificar.png`
- `fig02_audio_original_pcm_recuperado.png`
- `fig03_constelacion_pasabanda.png`
- `fig04_diagrama_ojo_manual.png`
- `fig05_espectro_pasabanda.png`
- `log_ejecucion_*.txt`

## Decision tecnica importante

Las curvas BER se calculan en banda base equivalente para comparar correctamente con la teoria de 16-QAM sobre AWGN. La cadena pasabanda se incluye como demostracion de granularidad: mapeo, conformacion SRRC, modulacion I/Q, canal AWGN pasabanda, demodulacion coherente, filtro adaptado, muestreo y decision.

## Funciones evitadas

No se usa `qammod`, `qamdemod`, `awgn`, `rcosdesign`, `eyediagram`, `de2bi` ni `bi2de`.
