% =========================================================================
% PRUEBAS AUTOMATICAS FASE II
% Ejecuta pruebas cortas para validar PCM, Hamming, QAM y canal sin ruido.
% =========================================================================
clear; clc; close all;
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot, 'funciones')));

fprintf('\n================ PRUEBAS FASE II ================\n');

% Test 1: Hamming exhaustivo.
validarHamming74Exhaustivo();
fprintf('[OK] Hamming(7,4) corrige todos los errores simples.\n');

% Test 2: conversion entero-bits-entero.
vals = uint32(0:255);
b = enterosABitsFijos(vals, 8);
vals2 = bitsFijosAEnteros(b, 8);
assertCond(isequal(vals, vals2), 'Test:BitsEnteros', 'Fallo enteros <-> bits.');
fprintf('[OK] Conversion manual enteros/bits de longitud fija.\n');

% Test 3: QAM sin ruido.
cfg = crearConfiguracionFase2(projectRoot);
C = construirConstelacion16QAM();
rng(123, 'twister');
bits = uint8(randi([0 1], 1, 4000));
s = mapearBits16QAM(bits, C);
bitsHat = demapearSimbolos16QAM(s, C);
assertCond(isequal(bits, bitsHat), 'Test:QAM', 'Fallo mapeo/demapeo 16-QAM sin ruido.');
fprintf('[OK] 16-QAM manual recupera bits sin ruido.\n');

% Test 4: PCM sobre audio pequeno sintetico.
Fs = 8000;
t = (0:Fs-1)'/Fs;
x = [0.8*sin(2*pi*440*t) 0.5*sin(2*pi*660*t)];
[bitsPCM, pcmInfo] = cuantificarCodificarPCM(x, 8);
xRec = reconstruirAudioDesdeBitsPCM(bitsPCM, pcmInfo);
assertCond(isequal(size(x), size(xRec)), 'Test:PCMSize', 'El audio PCM reconstruido cambio de tamano.');
assertCond(max(abs(xRec(:))) <= 1, 'Test:PCMRange', 'El audio PCM reconstruido sale de [-1,1].');
fprintf('[OK] PCM cuantifica y reconstruye con tamano correcto.\n');

% Test 5: BER teorica decreciente.
EbNo = 0:2:20;
ber = zeros(size(EbNo));
for i = 1:numel(EbNo)
    ber(i) = berTeorica16QAMGray(10^(EbNo(i)/10), cfg.M, cfg.k);
end
assertCond(all(diff(ber) <= 1e-15), 'Test:BERTeorica', 'La BER teorica no es monotonicamente decreciente.');
fprintf('[OK] BER teorica decrece con Eb/N0.\n');

fprintf('Todas las pruebas pasaron.\n');
fprintf('=================================================\n');
