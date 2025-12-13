cat <<EOF > setup_env.sh
#!/bin/bash
# ==========================================
# SETUP DE ENTORNO - AWS LIFT & SHIFT
# ==========================================

KEY_NAME="lift-shift-key"
KEY_FILE="\$HOME/.ssh/\${KEY_NAME}.pem"

echo "[1] Verificando instalación de AWS CLI..."
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI no está instalado. Por favor instálalo primero."
    exit 1
fi

echo "[2] Verificando identidad en AWS..."
aws sts get-caller-identity --query Account --output text > /dev/null
if [ \$? -ne 0 ]; then
    echo "❌ No tienes credenciales configuradas. Ejecuta 'aws configure'."
    exit 1
fi

echo "[3] Generando Llave SSH segura (Idempotente)..."
if [ ! -f "\$KEY_FILE" ]; then
    echo "   -> Creando nueva llave: \$KEY_NAME..."
    # Borramos la llave en AWS si existe pero no tenemos el archivo local (para evitar conflictos)
    aws ec2 delete-key-pair --key-name "\$KEY_NAME" > /dev/null 2>&1
    
    # Creamos la llave y guardamos el PEM directamente en ~/.ssh/ (FUERA DEL REPO)
    aws ec2 create-key-pair \\
        --key-name "\$KEY_NAME" \\
        --query 'KeyMaterial' \\
        --output text > "\$KEY_FILE"
    
    chmod 400 "\$KEY_FILE"
    echo "✅ Llave creada en: \$KEY_FILE"
else
    echo "✅ La llave ya existe en local. Omitiendo creación."
fi

echo "[4] Verificando Default VPC..."
DEFAULT_VPC_ID=\$(aws ec2 describe-vpcs --filters "Name=isDefault,Values=true" --query "Vpcs[0].VpcId" --output text)

if [ "\$DEFAULT_VPC_ID" == "None" ] || [ -z "\$DEFAULT_VPC_ID" ]; then
    echo "⚠️  ADVERTENCIA: No se detectó una Default VPC."
    echo "   Terraform intentará crear recursos en la VPC por defecto."
    echo "   Si falla, asegúrate de tener una VPC creada."
else
    echo "✅ Default VPC detectada: \$DEFAULT_VPC_ID"
fi

echo ""
echo "🎉 ¡ENTORNO LISTO! Ahora puedes ir a la carpeta 'bootstrap'."
EOF

# Dar permisos de ejecución
chmod +x setup_env.sh
