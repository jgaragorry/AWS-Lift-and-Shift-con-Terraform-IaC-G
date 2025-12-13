#!/bin/bash

# Colores para output profesional
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}==============================================${NC}"
echo -e "${YELLOW}   AWS LIFT & SHIFT - MIGRATION WIZARD v1.0   ${NC}"
echo -e "${YELLOW}==============================================${NC}"

# 1. Validar que rsync esté instalado
if ! command -v rsync &> /dev/null; then
    echo -e "${RED}[ERROR] rsync no está instalado. Ejecuta: sudo apt install rsync${NC}"
    exit 1
fi

# 2. Solicitar datos de conexión (Interactivo)
echo -e "\nIngrese la IP Pública de la instancia AWS (Output de Terraform):"
read -r AWS_IP

echo -e "\nIngrese la ruta completa a su llave privada (.pem):"
echo -e "(Ejemplo: ./labs-key.pem)"
read -r KEY_PATH

# 3. Validar que la llave existe
if [ ! -f "$KEY_PATH" ]; then
    echo -e "${RED}[ERROR] No se encuentra el archivo .pem en: $KEY_PATH${NC}"
    exit 1
fi

# Ajustar permisos de la llave (Requisito estricto de AWS)
chmod 400 "$KEY_PATH"

# 4. Definir directorios
SOURCE_DIR="./html-content/"  # Simularemos que este es el contenido web local
REMOTE_USER="ubuntu"
REMOTE_DIR="/var/www/html/"

# Crear contenido dummy si no existe (Para propósitos del taller)
if [ ! -d "$SOURCE_DIR" ]; then
    echo -e "${YELLOW}[INFO] Creando contenido web de prueba en local...${NC}"
    mkdir -p "$SOURCE_DIR"
    echo "<h1>SITIO MIGRADO DESDE ON-PREMISE EXITOSAMENTE</h1><p>Sincronizado via Rsync</p>" > "$SOURCE_DIR/index.html"
fi

echo -e "${YELLOW}[INFO] Iniciando sincronización hacia $AWS_IP...${NC}"
echo "---------------------------------------------------"

# 5. EL COMANDO MAGICO: RSYNC
# -a: Archive (mantiene permisos y fechas)
# -v: Verbose (muestra detalles)
# -z: Comprime datos durante el envío
# -e: Especifica el uso de SSH con la llave
# --rsync-path: Truco para usar sudo en el destino sin password (si el usuario tiene permisos)

rsync -avz -e "ssh -o StrictHostKeyChecking=no -i $KEY_PATH" \
    --rsync-path="sudo rsync" \
    "$SOURCE_DIR" \
    "$REMOTE_USER@$AWS_IP:$REMOTE_DIR"

# 6. Verificación de estado
if [ $? -eq 0 ]; then
    echo "---------------------------------------------------"
    echo -e "${GREEN}[EXITO] Migración completada.${NC}"
    echo -e "Verifica tu sitio en: http://$AWS_IP"
else
    echo "---------------------------------------------------"
    echo -e "${RED}[FALLO] Ocurrió un error durante la sincronización.${NC}"
    echo "Revisa la conexión SSH, la IP o los permisos de la llave."
fi
