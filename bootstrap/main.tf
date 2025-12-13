provider "aws" {
  region = "us-east-1"
}

# --- FINOPS STRATEGY ---
# Definimos las etiquetas aquí para no repetirlas abajo.
locals {
  common_tags = {
    Project     = "Terraform-Backend-LiftShift" # Proyecto Específico
    Environment = "Management"                  # Entorno de Gestión
    Owner       = "devsecops@tu-empresa.com"    # Tu email
    ManagedBy   = "Terraform-Bootstrap"         # Herramienta
    CostCenter  = "Infrastructure-Core"         # Centro de Costos
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# 1. BUCKET S3 (Con Etiquetas FinOps)
resource "aws_s3_bucket" "terraform_state" {
  bucket = "terraform-state-liftshift-${random_id.bucket_suffix.hex}"

  # Protección contra borrado accidental
  lifecycle {
    prevent_destroy = true
  }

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

  # ¡AQUÍ ESTÁ LA MAGIA FINOPS!
  tags = local.common_tags
}

# OUTPUTS
output "s3_bucket_name" {
  value = aws_s3_bucket.terraform_state.id
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.terraform_locks.name
}
