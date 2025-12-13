# 1. Output: IP Pública
output "instance_public_ip" {
  description = "IP Publica del servidor web desplegado"
  value       = aws_instance.web_server.public_ip
}

# 2. Output: URL Final (Clickeable en algunas terminales)
output "website_url" {
  description = "Haz clic aqui para ver tu sitio web"
  value       = "http://${aws_instance.web_server.public_ip}"
}

# 3. Output: Estado de la instancia
output "instance_state" {
  description = "Estado actual del servidor"
  value       = aws_instance.web_server.instance_state
}
