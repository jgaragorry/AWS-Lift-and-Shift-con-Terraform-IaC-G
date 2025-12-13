# 1. Variables de Configuración de AWS
variable "aws_region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1" # N. Virginia (Estándar para labs)
}

# 2. Variables de Nomenclatura (Naming Convention)
variable "project_name" {
  description = "Nombre del proyecto para generar prefijos"
  type        = string
  default     = "aws-lift"
}

variable "environment" {
  description = "Entorno de la aplicación (dev, qa, prod)"
  type        = string
  default     = "dev"
}

# 3. Variables de Etiquetado (Tagging Strategy)
variable "common_tags" {
  description = "Etiquetas base para auditoría y control de costos"
  type        = map(string)
  default = {
    Project   = "LiftShift-01"
    ManagedBy = "Terraform"
    Owner     = "Estudiante"
  }
}
