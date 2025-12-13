# 👨‍🏫 MANUAL MAESTRO DEL INSTRUCTOR: Workshop AWS Lift & Shift

**Versión:** 1.0.0 (Gold Master)
**Enfoque:** DevSecOps, FinOps, IaC, Migración.
**Duración Estimada:** 45-60 min.

---

## 🧠 Filosofía y Arquitectura (Intro para la clase)

No estamos aquí solo para escribir código Terraform. Estamos aquí para simular un entorno empresarial real.

**Los 5 Pilares que debes enseñar hoy:**
1.  **Seguridad (Identity):** Las credenciales (SSH Keys) **NUNCA** tocan el repositorio. Viven en local (`~/.ssh`).
2.  **Seguridad (State):** El estado de Terraform es "sagrado". No vive en la laptop; vive en **S3 encriptado** con bloqueo en **DynamoDB**.
3.  **FinOps (Costos):** No basta con destruir. Debemos **auditar** (`audit_billing.sh`) para asegurar costo $0.
4.  **Inmutabilidad:** La infraestructura es desechable; los datos son persistentes.
5.  **Idempotencia:** Nuestros scripts (`setup_env.sh`) pueden correr 100 veces sin fallar.

---

## 🛠️ Fase 0: Preparación del Entorno (El Cimiento)

**Objetivo:** Preparar las llaves y la red antes de empezar.
**Script:** `./setup_env.sh`

### 🗣️ Explicación para los alumnos:
> "Si creamos la llave SSH con Terraform, el archivo `.pem` quedaría en la carpeta del proyecto. Si hacemos `git push`, le regalamos el acceso a los hackers. Por eso usamos un script Bash que genera la llave y la esconde inmediatamente en `~/.ssh/` con permisos 400."

### ✅ Verificación de Éxito:
Pide a los alumnos ejecutar:
```bash
ls -l ~/.ssh/lift-shift-key.pem
```
*Debe existir y tener permisos restrictivos (r--------).*

---

## 🥚 Fase 1: Bootstrap (El Huevo y la Gallina)

**Objetivo:** Crear el Bucket S3 para el Backend Remoto.
**Ubicación:** `cd bootstrap`

### 🗣️ Explicación para los alumnos:
> "Terraform necesita guardar su memoria (state) en un Bucket S3. Pero... ¿quién crea ese Bucket? No puede ser el mismo Terraform que lo necesita para funcionar. Por eso tenemos una carpeta aislada llamada `bootstrap` para crear estos recursos de soporte por única vez."

### ⚙️ FinOps en Acción:
Muestra el archivo `bootstrap/main.tf` y destaca el bloque `locals`.
> "Fíjense en las etiquetas (tags). Estamos obligando a que el Bucket tenga `CostCenter` y `Owner`. Esto es FinOps: saber quién paga la cuenta."

### 📝 Comandos:
```bash
terraform init
terraform plan -out=bootstrap.tfplan
terraform apply "bootstrap.tfplan"
```

### 🚨 PUNTO CRÍTICO:
Los alumnos **DEBEN** copiar el nombre del bucket de los Outputs (ej: `terraform-state-liftshift-72e4ab60`). Si lo pierden, no pueden seguir.

---

## ☁️ Fase 2: Configuración del Backend (Conexión a la Nube)

**Objetivo:** Conectar el proyecto principal al S3.
**Ubicación:** `cd ..` (Volver a la raíz)

### 📝 Acción:
Editar el archivo `backend.tf` y pegar el nombre del bucket obtenido en la Fase 1.

### 🐛 Error Común: Inconsistencia de Versiones (v5 vs v6)
Si al hacer `terraform init` sale un error de bloqueo de versiones:
1.  Explicar: *"El bootstrap usó la versión más nueva de AWS (v6), pero nuestro proyecto base tenía la v5. Debemos actualizarnos."*
2.  **Solución:** Editar `provider.tf` cambiando la versión a `version = ">= 5.0"` y ejecutar:
    ```bash
    terraform init -upgrade
    ```

### ✅ Verificación de Éxito:
Terraform preguntará: *"Do you want to copy existing state to the new backend?"*. Responder **yes**.
El mensaje final debe ser: `Terraform has been successfully initialized!`

---

## 🏗️ Fase 3: Despliegue (Provisioning)

**Objetivo:** Crear el Servidor Web y el Firewall.

### 🗣️ Explicación Técnica:
* **Security Group:** Estamos abriendo puerto 22 (SSH) y 80 (HTTP).
* **User Data:** Usamos un script de inicio para instalar Apache automáticamente.
* **Key Name:** Terraform solo "apunta" al nombre de la llave en AWS (`lift-shift-key`), no maneja el archivo privado.

### 🐛 Error Común: State Lock (Candado Zombi)
Si un alumno pierde internet o cancela con Ctrl+C, aparecerá: `Error acquiring the state lock`.
* **Solución:** Copiar el ID del error y ejecutar:
    ```bash
    terraform force-unlock <ID-DEL-CANDADO>
    ```

### 📝 Comandos:
```bash
terraform plan -out=deploy_final.tfplan
terraform apply "deploy_final.tfplan"
```

### 🚨 PUNTO CRÍTICO:
Copiar la `instance_public_ip` de los Outputs (ej: `3.85.30.146`).

---

## 📦 Fase 4: Migración (Lift & Shift)

**Objetivo:** Mover el sitio web local hacia la nube.
**Script:** `./migrate.sh`

### 🗣️ Explicación para los alumnos:
> "¿Por qué no pusimos el sitio web en el User Data? Porque Infraestructura y Aplicación tienen ciclos de vida distintos. Si quiero cambiar una foto en la web, no quiero destruir y recrear todo el servidor. Usamos `rsync` sobre un túnel SSH seguro."

### 📝 Ejecución:
El script pedirá:
1.  **IP:** Pegar la del paso anterior.
2.  **Llave:** `~/.ssh/lift-shift-key.pem`

### ✅ Verificación Final (La Prueba de Fuego):
```bash
curl http://<IP_PUBLICA>
```
*Debe responder: "SITIO MIGRADO DESDE ON-PREMISE EXITOSAMENTE".*

---

## 🧹 Fase 5: Auditoría y Limpieza (FinOps)

**Objetivo:** Garantizar costo $0 real.

### 🗣️ Explicación para los alumnos:
> "`terraform destroy` no es suficiente. A veces fallan los borrados de discos o IPs elásticas. Un ingeniero FinOps siempre audita después de destruir."

### 📝 Comandos:
```bash
terraform destroy -auto-approve
./audit_billing.sh
```
*El script de auditoría debe mostrar 4 checks verdes ✅.*

---

## 🚑 ANEXO: SOLUCIÓN DE PROBLEMAS (TROUBLESHOOTING)

Guía rápida para salvar la clase si ocurren estos errores:

### 1. Git Push Denied (Permission denied publickey)
* **Síntoma:** El alumno no puede subir su código a GitHub.
* **Causa:** Agregó su llave SSH en "Deploy Keys" (solo lectura) en lugar de en su perfil personal.
* **Solución:**
    1.  Ir al Repo en GitHub -> Settings -> Deploy Keys -> **BORRAR LA LLAVE**.
    2.  Ir al Perfil de Usuario -> Settings -> SSH and GPG Keys -> **AGREGAR NUEVA LLAVE SSH**.

### 2. Error "Resource Already Exists" en Setup
* **Causa:** El alumno ejecutó el script, borró la carpeta local, pero no borró la llave en AWS.
* **Solución:** Nuestros scripts son idempotentes, pero si falla, borrar la llave manualmente:
    ```bash
    aws ec2 delete-key-pair --key-name lift-shift-key
    ```

### 3. Error de Permisos "Unprotected Private Key File"
* **Causa:** La llave `.pem` tiene permisos muy abiertos (0777).
* **Solución:**
    ```bash
    chmod 400 ~/.ssh/lift-shift-key.pem
    ```

---
**Fin del Workshop.**
