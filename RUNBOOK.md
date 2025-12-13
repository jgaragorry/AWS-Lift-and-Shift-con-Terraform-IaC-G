# 🏃‍♂️ RUNBOOK: Ejecución Secuencial del Workshop

Este documento contiene los comandos exactos en el orden de ejecución para reproducir el taller **AWS Lift & Shift**.

---

## 🚦 FASE 00: Preparación del Entorno (Local)
**Objetivo:** Generar llaves SSH seguras y validar red AWS.
**Acción:** Ejecutar script idempotente.

```bash
# 1. Dar permisos de ejecución (si es la primera vez)
chmod +x setup_env.sh migrate.sh audit_billing.sh

# 2. Ejecutar preparación
./setup_env.sh
```

**✅ Verificación:**
```bash
ls -l ~/.ssh/lift-shift-key.pem
# Debe mostrar el archivo con permisos restringidos (r--------)
```

---

## 🏗️ FASE 01: Bootstrap del Backend (S3 + DynamoDB)
**Objetivo:** Crear la infraestructura de soporte para el estado remoto.
**Ubicación:** Carpeta `bootstrap`.

```bash
# 1. Entrar a la carpeta
cd bootstrap

# 2. Inicializar y desplegar
terraform init
terraform apply -auto-approve
```

**⚠️ ACCIÓN CRÍTICA:**
Copia el valor de `s3_bucket_name` que aparece en los Outputs (Verde).
*Ejemplo:* `terraform-state-liftshift-72e4ab60`

---

## 🔗 FASE 02: Configuración del Proyecto (Conexión)
**Objetivo:** Conectar el proyecto principal al Backend recién creado.
**Ubicación:** Raíz del proyecto.

```bash
# 1. Volver a la raíz
cd ..

# 2. Editar archivo de backend
nano backend.tf
# -> REEMPLAZAR el valor de "bucket" con el nombre copiado en la FASE 01.
# -> Guardar y salir (Ctrl+O, Enter, Ctrl+X).

# 3. Inicializar el proyecto principal
terraform init
```

**✅ Verificación:**
Debe decir: `Terraform has been successfully initialized!`

---

## 🚀 FASE 03: Despliegue de Infraestructura (EC2)
**Objetivo:** Levantar el Servidor Web y Security Groups.

```bash
# 1. Planificar (Buena práctica)
terraform plan -out=deploy.tfplan

# 2. Aplicar
terraform apply "deploy.tfplan"
```

**⚠️ ACCIÓN CRÍTICA:**
Copia el valor de `instance_public_ip` de los Outputs.
*Ejemplo:* `3.85.30.146`

---

## 📦 FASE 04: Migración de Datos (Lift & Shift)
**Objetivo:** Mover el sitio web "On-Premise" a la Nube.

```bash
# 1. Ejecutar asistente de migración
./migrate.sh
```

**Interactividad:**
1.  **IP:** Pega la IP pública copiada en la FASE 03.
2.  **Llave:** Escribe `~/.ssh/lift-shift-key.pem`

**✅ Verificación:**
```bash
curl http://<TU_IP_PUBLICA>
# Debe responder: "SITIO MIGRADO DESDE ON-PREMISE EXITOSAMENTE"
```

---

## 🧹 FASE 05: Destrucción y Auditoría (FinOps)
**Objetivo:** Eliminar recursos y asegurar costo $0.

```bash
# 1. Destruir infraestructura
terraform destroy -auto-approve

# 2. Auditoría Forense de Costos
./audit_billing.sh
```

**✅ Verificación:**
El script de auditoría debe mostrar 4 mensajes en verde:
* [OK] 0 Instancias.
* [OK] 0 Discos.
* [OK] 0 IPs.
* [OK] 0 NAT Gateways.

---

## 🔄 (Opcional) Limpieza Total para Repetir desde Cero
Si quieres borrar incluso el Backend (S3) para que el próximo alumno empiece absolutamente desde la nada:

```bash
# 1. Entrar a bootstrap y destruir
cd bootstrap
terraform destroy -auto-approve

# 2. Borrar archivos locales de estado
cd ..
rm -rf .terraform .terraform.lock.hcl backend.tf terraform.tfstate* bootstrap/terraform.tfstate*
```
