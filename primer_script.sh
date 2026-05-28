#!/bin/bash
# 2. Shebang (primera linea obligatoria)

# 3. Capturar información del sistema en variables
directorio=$(ls ../)
peso=$(df -h | grep root | awk '{print $4}' | sed 's/G//')

# 4. Imprimir variables
echo $directorio
echo $peso

# 5. Condicional sobre el espacio disponible
if (($peso > 15)); then
    mkdir primer_carpeta
    touch primer_carpeta/primer_archivo
    echo $directorio > primer_carpeta/primer_archivo
elif (($peso == 11)); then
    echo "Espacio suficiente (elif de práctica)"
else
    echo "Sin espacio suficiente"
fi

# 6. Bucle for sobre el directorio
cd ../
for i in $directorio; do
    echo $i
done
