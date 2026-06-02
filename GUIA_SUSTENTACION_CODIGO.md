# Guia rapida para sustentar el codigo

## 1. Archivo principal

`main_fase2_hamming_qam_audio.m` no contiene toda la matematica. Su tarea es organizar la ejecucion: carga parametros, prepara carpetas, activa el log, llama la simulacion y captura errores.

## 2. Configuracion

`crearConfiguracionFase2.m` concentra todos los parametros: audio, PCM, 16-QAM, Hamming, Eb/N0, SRRC, portadora, semillas y opciones de graficas. Esto evita numeros escondidos y mejora la reproducibilidad.

## 3. PCM

`cuantificarCodificarPCM.m` convierte cada muestra de audio normalizada a un entero de 8 bits. Luego `enterosABitsFijos.m` convierte cada entero a una palabra binaria fija. Eso cumple la conversion analogica-digital pedida: cuantificacion + codificacion.

## 4. Hamming(7,4)

`hamming74Codificar.m` toma bloques de 4 bits y produce bloques de 7 bits:

```text
[p1 p2 d1 p4 d2 d3 d4]
```

`hamming74Decodificar.m` calcula el sindrome:

```text
pos = s1 + 2*s2 + 4*s4
```

Si `pos` no es cero, invierte ese bit. Esto corrige un error por bloque de 7 bits.

## 5. 16-QAM manual

`construirConstelacion16QAM.m`, `mapearBits16QAM.m` y `demapearSimbolos16QAM.m` implementan la constelacion sin `qammod` ni `qamdemod`. La energia media de simbolo se normaliza a 1 para facilitar el calculo del ruido.

## 6. Canal AWGN equivalente

`transmitirBaseband16QAM.m` implementa:

```text
y = s + n
```

El ruido es complejo: parte real e imaginaria gaussianas independientes. La desviacion se calcula desde Eb/N0, energia de simbolo y tasa del codigo.

## 7. Curvas BER

`simularCurvasBER.m` calcula cuatro curvas:

- BER simulada sin codificar.
- BER teorica sin codificar.
- BER simulada con Hamming(7,4).
- BER teorica aproximada con Hamming(7,4).

La teoria codificada se marca como aproximada porque Hamming se modela sobre un canal binario simetrico equivalente.

## 8. Demo pasabanda

`simularDemoPasabanda.m` demuestra los bloques fisicos: SRRC, modulacion I/Q, portadora, receptor coherente, filtro adaptado y muestreo. Sirve para mostrar granularidad, aunque la BER principal se evalua en banda base equivalente.

## 9. Manejo de errores

El proyecto usa `assertCond.m` para errores controlados con identificador. El `main` usa `try/catch` para mostrar el error, guardar el log y no dejar fallos ambiguos.

## 10. Resultados generados

`guardarSalidasFase2.m` guarda audios, CSV, resumen, configuracion TXT y configuracion MAT. Eso permite repetir la simulacion y revisar los datos sin depender solo de las figuras.
