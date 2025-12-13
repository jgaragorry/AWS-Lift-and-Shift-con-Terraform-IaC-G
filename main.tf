# 1. DATA SOURCE: Buscar la última AMI de Ubuntu 24.04 automáticamente
# Esto evita tener que buscar IDs manualmente en la consola de AWS.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Dueño oficial de Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. RECURSO: Security Group (Firewall)
resource "aws_security_group" "web_sg" {
  # Naming Convention: aws-lift-dev-sg-web
  name        = "${var.project_name}-${var.environment}-sg-web"
  description = "Permitir trafico HTTP y SSH"

  # Regla de entrada: HTTP (80) para todo el mundo
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regla de entrada: SSH (22) para administración
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regla de salida: Todo permitido (para descargar parches, etc)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Tagging Strategy: Unimos las etiquetas comunes con el nombre
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-sg-web"
  })
}

# 3. RECURSO: Instancia EC2 (Servidor Web)
resource "aws_instance" "web_server" {
  ami           = data.aws_ami.ubuntu.id # Usamos la ID encontrada arriba
  instance_type = "t2.micro"             # Capa gratuita

  # --- BLOQUE DE SEGURIDAD ---
  # Le decimos a AWS que inyecte la llave publica 'lift-shift-key'
  # que acabamos de crear con el CLI.
  key_name      = "lift-shift-key"
  # ---------------------------

  # Asociamos el Security Group creado arriba
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # User Data: Script que se ejecuta al iniciar para instalar Apache
  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y apache2
              systemctl start apache2
              systemctl enable apache2
              echo "<h1>Despliegue exitoso con Terraform - ${var.environment}</h1>" > /var/www/html/index.html
              EOF

  # Tagging Strategy
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-vm-web"
    Role = "WebServer"
  })
}
