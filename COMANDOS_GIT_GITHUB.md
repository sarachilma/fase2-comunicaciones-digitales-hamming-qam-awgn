# Control de versiones con Git y GitHub

## Configuracion inicial una sola vez

```powershell
git config --global user.name "Esteban"
git config --global user.email "TU_CORREO_DE_GITHUB@example.com"
git config --global --list
```

Si sale el error `Author identity unknown`, es porque faltan `user.name` y `user.email`.

## Primer commit del proyecto

Desde PowerShell, ubicado en la carpeta del proyecto:

```powershell
git init
git status
git add main_fase2_hamming_qam_audio.m run_tests_fase2.m funciones README.md COMANDOS_GIT_GITHUB.md .gitignore data/README_AUDIO.txt
git status
git commit -m "Implementa Fase II con PCM, Hamming 7-4 y 16-QAM AWGN"
```

## Subir a GitHub

1. Cree un repositorio vacio en GitHub, sin README.
2. Copie la URL HTTPS del repositorio.
3. En PowerShell:

```powershell
git branch -M main
git remote add origin https://github.com/TU_USUARIO/TU_REPOSITORIO.git
git push -u origin main
```

## Flujo normal de trabajo

Cada vez que haga cambios:

```powershell
git status
git add archivo_modificado.m
git commit -m "Describe claramente el cambio"
git push
```

## Reglas sanas para este proyecto

- Haga commit cuando el codigo ejecute o cuando una prueba concreta pase.
- No haga commit de archivos gigantes de audio ni de resultados generados, salvo que el profesor los pida.
- Antes de cada commit ejecute `run_tests_fase2`.
- Use mensajes claros: no escriba `cambios`, escriba por ejemplo `Agrega decodificador Hamming y pruebas exhaustivas`.
- Si algo se rompe, `git status` muestra que cambio y `git log --oneline` muestra el historial.
