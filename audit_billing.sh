#!/bin/bash
# audit_billing.sh - BUSCADOR DE COSTOS OCULTOS

echo "================================================="
echo "   AUDITORÍA DE RECURSOS FACTURABLES (US-EAST-1)"
echo "================================================="

# 1. INSTANCIAS (Cobran por hora)
echo "[1] Verificando Instancias EC2..."
INSTANCES=$(aws ec2 describe-instances \
    --filters "Name=instance-state-name,Values=running,pending" \
    --query "Reservations[*].Instances[*].InstanceId" --output text)

if [ -z "$INSTANCES" ]; then
    echo "    ✅ OK: 0 Instancias corriendo."
else
    echo "    🚨 ALERTA: Hay instancias activas: $INSTANCES"
fi

# 2. DISCOS EBS (Cobran por GB/mes, incluso si la VM está apagada)
#    ¡Este es el error #1 de los principiantes!
echo "[2] Verificando Discos EBS huérfanos (Available)..."
VOLUMES=$(aws ec2 describe-volumes \
    --filters "Name=status,Values=available" \
    --query "Volumes[*].VolumeId" --output text)

if [ -z "$VOLUMES" ]; then
    echo "    ✅ OK: 0 Discos sueltos."
else
    echo "    🚨 ALERTA: Hay discos cobrando almacenamiento: $VOLUMES"
fi

# 3. ELASTIC IPs (Cobran si NO están usándose)
echo "[3] Verificando IPs Elásticas..."
EIPS=$(aws ec2 describe-addresses --query "Addresses[*].PublicIp" --output text)

if [ -z "$EIPS" ]; then
    echo "    ✅ OK: 0 IPs Elásticas."
else
    echo "    🚨 ALERTA: Tienes IPs reservadas: $EIPS"
fi

# 4. NAT GATEWAYS (Muy caros: cobran por hora + tráfico)
echo "[4] Verificando NAT Gateways..."
NAT=$(aws ec2 describe-nat-gateways --filter "Name=state,Values=available" --query "NatGateways[*].NatGatewayId" --output text)

if [ -z "$NAT" ]; then
    echo "    ✅ OK: 0 NAT Gateways."
else
    echo "    🚨 ALERTA CRÍTICA: Tienes un NAT Gateway activo: $NAT"
fi

echo "================================================="
echo "Si todo está en OK, tu facturación debería ser $0."
