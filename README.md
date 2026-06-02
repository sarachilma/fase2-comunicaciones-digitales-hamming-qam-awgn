# Fase II - Sistema de Comunicaciones Digital sobre AWGN

Proyecto MATLAB para sustentar una cadena de comunicaciones digitales con:

```text
Audio -> PCM -> Hamming(7,4) -> 16-QAM -> AWGN -> receptor -> audio recuperado
```

El codigo esta organizado por modulos y muy comentado para que se pueda explicar durante la sustentacion.

## Archivos principales

- `main_fase2_hamming_qam_audio.m`: script principal. Ejecuta todo el sistema y guarda resultados.
- `run_tests_fase2.m`: pruebas automaticas antes de correr la simulacion completa.
- `funciones/`: funciones del transmisor, canal, receptor, PCM, Hamming, graficas y errores.
- `data/`: aqui va el audio de entrada si se quiere usar audio propio.
- `resultados/`: se crea automaticamente al ejecutar el proyecto.
- `GUIA_SUSTENTACION_CODIGO.md`: explicacion corta de que decir sobre cada bloque del codigo.
- `CHANGELOG_CORRECCIONES.md`: resumen de mejoras hechas en esta version.

## Como ejecutar en MATLAB o MATLAB Online

1. Abra MATLAB en la carpeta del proyecto.
2. Opcional: coloque un audio WAV de minimo 10 s en:

```text
data/audio_entrada.wav
```

3. Ejecute las pruebas:

```matlab
run_tests_fase2
```

4. Si todas pasan, ejecute:

```matlab
main_fase2_hamming_qam_audio
```

5. Revise la carpeta `resultados/`.

Si no existe `data/audio_entrada.wav`, el programa genera automaticamente `data/audio_demo_10s.wav`.

## Archivos generados

- `audio_original_usado.wav`
- `audio_pcm_reconstruido.wav`
- `audio_recuperado_sin_codificar.wav`
- `audio_recuperado_hamming74.wav`
- `resultados_BER.csv`
- `resumen_ejecucion.txt`
- `configuracion_ejecucion.txt`
- `configuracion_ejecucion.mat`
- `fig01_BER_codificada_sin_codificar.png`
- `fig02_audio_original_pcm_recuperado.png`
- `fig03_constelacion_pasabanda.png`
- `fig04_diagrama_ojo_manual.png`
- `fig05_espectro_pasabanda.png`
- `log_ejecucion_*.txt`

## Restricciones respetadas

No se usan funciones especiales de modulacion digital como:

```text
qammod, qamdemod, awgn, rcosdesign, eyediagram, de2bi, bi2de
```

La lectura y escritura de audio se hace con `audioread` y `audiowrite`, que son funciones estandar para archivos de audio.

## Decision tecnica clave

Las curvas BER se calculan en banda base equivalente porque ese modelo corresponde directamente a:

```text
y_n = s_n + z_n
```

La demo pasabanda se incluye para mostrar granularidad: conformacion SRRC, modulacion I/Q, canal AWGN real, demodulacion coherente, filtro adaptado, muestreo y decision.

## Nota sobre BER cero

Si en la grafica aparece BER simulada igual a cero, no significa que la probabilidad real sea cero. Solo significa que no se observaron errores con la cantidad finita de bits simulados.
