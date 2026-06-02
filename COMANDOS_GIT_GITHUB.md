# Comandos Git recomendados

## Primera configuracion

```bash
git config --global user.name "Esteban"
git config --global user.email "tu_correo@unicauca.edu.co"
git config --global --list
```

## Crear repositorio local

```bash
git init
git status
git add .
git commit -m "Implementa Fase II con PCM Hamming 7-4 y 16-QAM AWGN"
```

## Cambiar a rama main

```bash
git branch -M main
```

## Conectar con GitHub

Use la URL del repositorio de la cuenta que si tiene permiso de escritura:

```bash
git remote add origin https://github.com/TU_USUARIO/fase2-comunicaciones-digitales-hamming-qam-awgn.git
git push -u origin main
```

Si ya existe un remoto incorrecto:

```bash
git remote -v
git remote set-url origin https://github.com/TU_USUARIO/fase2-comunicaciones-digitales-hamming-qam-awgn.git
git push -u origin main
```

## Error 403 de GitHub

Si aparece algo como:

```text
Permission denied to usuario/repositorio.git
```

no es error del codigo. Significa que GitHub autentico otra cuenta o que esa cuenta no tiene permiso sobre el repositorio.
