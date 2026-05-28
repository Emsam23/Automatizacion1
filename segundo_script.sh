#!/bin/bash

# 1. Variables de ruta
path=carpeta2
file=archivo2.log
ruta=$path/$file

# 2. Crear carpeta y archivo si no existen (Usar -d para directorios y -f para archivos)
if [ ! -d "$path" ]; then
    mkdir $path
fi

if [ ! -f "$ruta" ]; then
    touch $ruta
fi

# 3. Bucle infinito con registro
while true; do
    fecha=$(date '+%Y-%m-%d %H:%M:%S')
    echo $fecha >> $ruta
    sleep 5
done
