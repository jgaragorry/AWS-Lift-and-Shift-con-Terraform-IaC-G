#!/bin/bash
# ==========================================
# DESTRUCCIÓN TOTAL DEL LABORATORIO (RESET)
# ==========================================

echo "⚠️  ADVERTENCIA: ESTE SCRIPT ES DESTRUCTIVO ⚠️"
echo "Se realizarán las siguientes acciones:"
echo "1. Destruir la infraestructura principal (EC2, SG)."
echo "2. Destruir el Backend (Bucket S3, DynamoDB)."
echo "3. Borrar configuraciones locales de Terraform (.tfstate, .terraform)."
echo ""
read -p "¿Estás seguro de que quieres continuar? (escribe 'yes'): " confirm

# Limpiar espacios en blanco por si acaso
confirm=$(echo "$confirm" | xargs)

if [ "$confirm" != "yes" ]; then
    echo "❌ Error: Escribiste '$confirm'. Se requiere 'yes' exacto."
    echo "Operación cancelada."
    exit 1
fi

echo ""
echo "[1/3] Destruyendo Infraestructura Principal..."
if [ -d ".terraform" ]; then
    terraform destroy -auto-approve
else
    echo "   -> No se detectó inicialización local, saltando..."
fi

echo ""
echo "[2/3] Destruyendo Backend (Bootstrap)..."
cd bootstrap
if [ -d ".terraform" ]; then
    # IMPORTANTE: Esto fallará si el bucket tiene versiones y no tiene force_destroy
    terraform destroy -auto-approve
else
    echo "   -> El backend no parece estar inicializado."
fi
cd ..

echo ""
echo "[3/3] Limpiando archivos locales (Hard Reset)..."
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* backend.tf
rm -rf bootstrap/.terraform bootstrap/.terraform.lock.hcl bootstrap/terraform.tfstate*

echo ""
echo "✅ LABORATORIO RESETEADO. Todo está limpio como el primer día."
