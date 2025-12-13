# Workshop: AWS Lift & Shift con Terraform
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Bash](https://img.shields.io/badge/Shell_Script-121011?style=for-the-badge&logo=gnu-bash&logoColor=white)

## Infraestructura como Código con Estándares de Gobernanza

Este repositorio contiene un ejercicio práctico completo de migración tipo **"Lift & Shift"**.
El objetivo no es solo crear una máquina virtual, sino simular el ciclo de vida real de una migración empresarial: desde la auditoría del servidor local (On-Premise) hasta el despliegue gobernado en AWS y la sincronización de datos.

### 🗺️ Flujo de Trabajo del Taller

```text
+---------------------+           +--------------------------+
|  FASE 0: DISCOVERY  |           |   FASE 2: PROVISIONING   |
|     (On-Premise)    |           |       (Terraform)        |
+---------------------+           +--------------------------+
|                     |           |                          |
|  [ Servidor Local ] |           |   [ AWS Cloud ]          |
|          |          |           |                          |
|  1. ./discovery.sh  |---------->|  1. main.tf (Specs)      |
|          |          |  Datos    |  2. terraform apply      |
|          v          |           |          |               |
|   [ Reporte HW/SW ] |           |          v               |
| (Ubuntu, 4GB, App)  |           |   [ EC2 Instance ]       |
|                     |           |   (OS & Red Listos)      |
+---------------------+           +--------------------------+
           |                                   ^
           |                                   |
           |      +---------------------+      |
           +----->|   FASE 3: SYNC      |------+
                  |   (Data Migration)  |
                  |                     |
                  |  Comando: scp/rsync |
                  |  Origen: /var/www/  |
                  |  Destino: AWS IP    |
                  +---------------------+
```

---

## 1. Requisitos del Estudiante
Para ejecutar este taller con éxito, tu estación de trabajo debe cumplir con lo siguiente:

* **SO:** Ubuntu Server 24.04 LTS.
* **Recursos:** 2 CPU, 4 GB RAM, 35 GB Disco (Mínimo recomendado para plugins y logs).
* **Software:**
    * **Git:** Para control de versiones.
    * **Terraform:** Versión >= 1.5.0.
    * **AWS CLI v2:** Herramienta de línea de comandos.
      > *Nota para Ubuntu 24.04:* Instalar usando Snap: `sudo snap install aws-cli --classic`
* **Credenciales:** AWS Access Key y Secret Key activas.

---

## 2. Estrategia de Gobernanza
No desplegaremos recursos con nombres aleatorios. Usaremos un estándar estricto para asegurar orden y trazabilidad.

### A. Nomenclatura de Recursos
Formato: `[proyecto]-[entorno]-[recurso]-[rol]`

* **proyecto:** `aws-lift`
* **entorno:** `dev` (Desarrollo) o `prod` (Producción)
* **recurso:**
    * `vm` = Virtual Machine (EC2)
    * `sg` = Security Group
    * `net` = Network/VPC components
* **rol:** `web` (Servidor Web), `app`, `db`.

**Ejemplo:** Una instancia EC2 para servidor web en desarrollo se llamará: `aws-lift-dev-vm-web`.

### B. Etiquetado (Tagging)
Todo recurso debe tener estas etiquetas obligatorias para control de costos y auditoría:

| Key | Value Ejemplo | Descripción |
| :--- | :--- | :--- |
| `Project` | `LiftShift-01` | Identificador del proyecto financiero. |
| `Environment` | `dev` | Entorno de despliegue. |
| `Owner` | `tu-email@dominio.com` | Responsable técnico. |
| `ManagedBy` | `Terraform` | Herramienta de gestión (¡No tocar manualmente!). |

---

## 3. Estructura de Archivos
Este repositorio está organizado de la siguiente manera:

* `discovery.sh`: Script de auditoría (Bash) para detectar CPU, RAM, Disco y SO del servidor local.
* `provider.tf`: Configuración del proveedor de AWS y versiones de Terraform.
* `variables.tf`: Definición de variables (el "contrato" de datos).
* `terraform.tfvars`: Tus valores personales (Aquí defines tu email como Owner). **No subir a Git.**
* `main.tf`: Código principal que define la infraestructura (EC2, Security Groups).
* `outputs.tf`: Datos que Terraform nos devolverá al finalizar (IPs, URLs).
* `.gitignore`: Archivo para excluir credenciales y estados locales de Terraform.

---

## 4. Instrucciones de Ejecución Paso a Paso

### FASE 0: Discovery (Auditoría Local)
Antes de migrar, debemos entender qué tenemos. Ejecuta el script de auditoría para justificar el dimensionamiento (Size) de la instancia en la nube.

```bash
chmod +x discovery.sh
./discovery.sh
```
*Analiza la salida: Si tu local tiene 4GB de RAM, intentaremos usar una `t2.micro` (Capa Gratuita) o `t3.medium` según corresponda.*

### FASE 1: Configuración y Autenticación
Configura tus credenciales de AWS para permitir que Terraform interactúe con la nube.

```bash
aws configure
# AWS Access Key ID: [Pegar tu Key]
# AWS Secret Access Key: [Pegar tu Secret]
# Default region name: us-east-1
# Default output format: json
```

### FASE 2: Despliegue de Infraestructura (IaC)

#### 1. Inicialización
Descarga los plugins necesarios (Provider AWS).
```bash
terraform init
```

#### 2. Validación y Formato
Asegura que el código cumple con la sintaxis correcta.
```bash
terraform fmt
terraform validate
```

#### 3. Planificación Segura (Best Practice)
Generamos un plan de ejecución y lo guardamos en un archivo (`main.tfplan`). Esto garantiza que lo que revisamos es **exactamente** lo que se desplegará.
```bash
terraform plan -out=main.tfplan
```
*Revisa en la salida que los Tags y Nombres cumplan con la gobernanza definida.*

#### 4. Despliegue (Apply)
Ejecutamos el plan guardado.
```bash
terraform apply "main.tfplan"
```

### FASE 3: Migración de Datos (Sync)
Una vez que Terraform te devuelva la IP pública (ej: `50.19.x.x`), simularemos el "Shift" moviendo tu sitio web local a la nube.

*(Ejemplo usando un archivo index.html local)*:
```bash
# Crear un archivo de prueba (si no lo tienes)
echo "<h1>Sitio Migrado desde On-Premise</h1>" > index.html

# Transferir a la nube (Simulación via SCP)
# Nota: Requiere la llave SSH configurada. En este lab usamos UserData para la demo.
# scp -i "tu-llave.pem" index.html ubuntu@<TU_IP_PUBLICA>:/var/www/html/
```

### FASE 4: Validación Final
Verifica que el servidor web esté respondiendo correctamente. Espera 1 minuto tras el despliegue para que Apache termine de instalarse.

```bash
curl http://<TU_IP_PUBLICA>
```
*Deberías ver el código HTML de respuesta.*

### FASE 5: Limpieza (Destrucción)
**¡Muy Importante!** Elimina todos los recursos para evitar cobros en tu cuenta de AWS.

```bash
terraform destroy -auto-approve
```

---

## 5. Autor y Contacto

**Cloud System Administrator & Linux Instructor**
Experto en Azure, AWS, Terraform y Ansible.

* 💼 **LinkedIn:** [linkedin.com/in/jgaragorry](https://linkedin.com/in/jgaragorry)
* 🎥 **YouTube:** [youtube.com/@Softraincorp](https://youtube.com/@Softraincorp)
* 🎵 **TikTok:** [tiktok.com/@softtraincorp](https://tiktok.com/@softtraincorp)
* 💬 **Comunidad WhatsApp:** [Unirme al Grupo](https://chat.whatsapp.com/ENuRMnZ38fv1pk0mHlSixa)
* 📱 **Teléfono:** +56 956744034

> *Este material es parte de un workshop educativo diseñado para enseñar mejores prácticas de DevOps e IaC.*
