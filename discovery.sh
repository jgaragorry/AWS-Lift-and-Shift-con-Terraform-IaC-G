#!/bin/bash
echo "============================================"
echo "   REPORTE DE AUDITORÍA: SERVER ON-PREMISE"
echo "============================================"

# 1. Sistema Operativo
echo "[OS] Versión detectada:"
cat /etc/os-release | grep PRETTY_NAME
echo "--------------------------------------------"

# 2. CPU
echo "[CPU] Núcleos Físicos y Lógicos:"
lscpu | grep -E '^CPU\(s\):|Model name'
echo "--------------------------------------------"

# 3. RAM
echo "[RAM] Memoria Total y Usada:"
free -h | grep Mem
echo "--------------------------------------------"

# 4. Almacenamiento
echo "[DISK] Espacio en raíz (/):"
df -h / | awk 'NR==2 {print "Total: "$2 ", Usado: "$3 " ("$5")"}'
echo "--------------------------------------------"

# 5. Configuración Web
echo "[APP] Versión de Apache:"
apache2 -v | head -n 1
echo "[APP] Sitio Web Local:"
ls -la /var/www/html/
echo "============================================"
