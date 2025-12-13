provider "aws" {
  region = "us-east-1"
}

# --- FINOPS STRATEGY ---
# Definimos las etiquetas aquí para no repetirlas abajo.
locals {
  common_tags = {
    Project     = "Terraform-Backend-LiftShift"
    Environment = "Management"
    Owner       = "devsecops@tu-empresa.com"
    ManagedBy   = "Terraform-Bootstrap"
    CostCenter  = "Infrastructure-Core"
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# 1. BUCKET S3 (Con Etiquetas FinOps)
resource "aws_s3_bucket" "terraform_state" {
  bucket = "terraform-state-liftshift-${random_id.bucket_suffix.hex}"

  # =========================================================================
  # 🛡️ INTERRUPTOR DE SEGURIDAD DEL BACKEND
  # =========================================================================
  
  # --- MODO TALLER (ACTIVO) ---
  # Permite destruir el bucket aunque tenga archivos (versiones) dentro.
  # Úsalo solo para laboratorios o pruebas.
  force_destroy = true 

  # --- MODO PRODUCCIÓN (DESACTIVADO) ---
  # Para PROTEGER este backend de borrado accidental:
  # 1. Cambia force_destroy = false (o borra la línea).
  # 2. Quita los comentarios (#) de las siguientes 3 líneas:
  # lifecycle {
  #   prevent_destroy = true
  # }
  # =========================================================================

  # ¡AQUÍ ESTÁ LA MAGIA FINOPS!
  tags = local.common_tags
}

# 2. VERSIONADO (Sin cambios, es obligatorio)
resource "aws_s3_bucket_versioning" "enabled" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 3. ENCRIPTACIÓN (Sin cambios, es obligatorio DevSecOps)
resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. TABLA DYNAMODB (Con Etiquetas FinOps)
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "terraform-locks-liftshift"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = local.common_tags
}

# OUTPUTS
output "s3_bucket_name" {
  value = aws_s3_bucket.terraform_state.id
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.terraform_locks.name
}
