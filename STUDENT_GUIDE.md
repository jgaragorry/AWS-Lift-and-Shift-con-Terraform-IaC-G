# ☁️ Workshop: AWS Lift & Shift con Terraform (IaC)

Bienvenido a este taller práctico de **Ingeniería DevOps**.
El objetivo es migrar una aplicación web simulada "On-Premise" hacia la nube de AWS utilizando **Infraestructura como Código (Terraform)** con prácticas modernas de seguridad y gobernanza.

---

## 🎯 Objetivos del Taller
1.  **Infraestructura Inmutable:** Desplegar servidores y redes que no se configuran manualmente.
2.  **Estado Remoto (DevSecOps):** Dejar de usar archivos locales inseguros y usar S3 + DynamoDB con encriptación.
3.  **Migración (Lift & Shift):** Mover datos de negocio usando `rsync` sobre túneles SSH seguros.
4.  **FinOps:** Auditoría de costos y limpieza automatizada.

---

## ✅ Prerrequisitos
Antes de comenzar, asegúrate de tener instalado en tu entorno (Linux/WSL):
* AWS CLI (Configurado con `aws configure`)
* Terraform (v1.5+)
* Git

---

## 🔄 Fase 0: Preparación del Entorno (Idempotencia)

Vamos a asegurar que tu entorno local tenga las llaves de seguridad necesarias sin exponerlas en el código.

1.  Ejecuta el script de preparación:
    ```bash
    chmod +x setup_env.sh
    ./setup_env.sh
    ```
    > **¿Qué hace esto?** Verifica si tienes una VPC por defecto en AWS y genera tu par de llaves SSH (`lift-shift-key.pem`) guardándolas de forma segura en `~/.ssh/`, fuera del repositorio.

---

## 🏗️ Fase 1: El Backend Remoto (El huevo y la gallina)

Terraform necesita un lugar para guardar su "memoria" (Estado). No podemos crearlo con el código principal porque necesitamos que exista *antes*.

1.  Entra a la carpeta de bootstrap:
    ```bash
    cd bootstrap
    ```
2.  Inicializa y despliega los recursos de soporte:
    ```bash
    terraform init
    terraform plan -out=bootstrap.tfplan
    terraform apply "bootstrap.tfplan"
    ```
3.  **IMPORTANTE:** Copia el `s3_bucket_name` que aparecerá en los Outputs (ej: `terraform-state-liftshift-xxxx`).

---

## ⚙️ Fase 2: Configuración del Proyecto Principal

1.  Regresa a la raíz:
    ```bash
    cd ..
    ```
2.  Abre el archivo `backend.tf`:
    ```bash
    nano backend.tf
    ```
3.  **Reemplaza** el valor de `bucket` con el nombre que copiaste en la Fase 1.
4.  Inicializa el proyecto principal (esto conectará tu Terraform local con la nube):
    ```bash
    terraform init
    ```

---

## 🚀 Fase 3: Despliegue de Infraestructura (Provisioning)

Ahora crearemos el Servidor Web y el Firewall (Security Group).

1.  Generar el plan de ejecución:
    ```bash
    terraform plan -out=deploy.tfplan
    ```
2.  Aplicar la infraestructura:
    ```bash
    terraform apply "deploy.tfplan"
    ```
3.  **COPIA LA IP PÚBLICA:** Al finalizar, verás un output `instance_public_ip`. Cópiala.

---

## 📦 Fase 4: Migración de Datos (Configuration Management)

La infraestructura está lista, pero vacía. Vamos a mover el sitio web.

1.  Ejecuta el asistente de migración:
    ```bash
    chmod +x migrate.sh
    ./migrate.sh
    ```
2.  Ingresa los datos solicitados:
    * **IP:** La que copiaste en el paso anterior.
    * **Ruta Llave:** `~/.ssh/lift-shift-key.pem` (o la ruta donde `setup_env.sh` la guardó).

3.  **Validación:** Abre tu navegador o usa `curl` para verificar:
    ```bash
    curl http://<TU_IP_PUBLICA>
    ```
    *Deberías ver: "SITIO MIGRADO DESDE ON-PREMISE EXITOSAMENTE"*

---

## 🧹 Fase 5: Destrucción y Auditoría FinOps

Para evitar cobros sorpresas, eliminaremos todo el laboratorio.

1.  Destruir recursos de Terraform:
    ```bash
    terraform destroy -auto-approve
    ```
2.  **Auditoría Forense de Costos:** Ejecuta este script para asegurarte de que AWS quedó en $0.
    ```bash
    chmod +x audit_billing.sh
    ./audit_billing.sh
    ```
    *Si todos los checks salen en verde ✅, tu billetera está a salvo.*

---

## 🔁 Repetir el Taller
Gracias a la **Idempotencia** de los scripts, puedes ejecutar la **Fase 3** y **Fase 4** tantas veces como quieras para practicar, sin necesidad de configurar el Backend (Fase 1) nuevamente.
