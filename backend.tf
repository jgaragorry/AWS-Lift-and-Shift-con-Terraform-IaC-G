terraform {
  # Configuración de Backend Remoto (S3 + DynamoDB)
  # Esto guarda el estado en la nube y bloquea escrituras simultáneas.
  backend "s3" {
    bucket         = "terraform-state-liftshift-72e4ab60" # Tu Bucket Real
    key            = "global/s3/terraform.tfstate"        # Ruta dentro del bucket
    region         = "us-east-1"
    
    # Tabla de DynamoDB para bloqueo (Locking)
    dynamodb_table = "terraform-locks-liftshift"
    
    # Encriptación de datos en tránsito y reposo
    encrypt        = true
  }
}
