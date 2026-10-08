output "ec2_public_ip" {
  description = "Endereço IP público da instância EC2"
  value       = aws_instance.web.public_ip
}

output "ec2_public_dns" {
  description = "DNS público da instância EC2"
  value       = aws_instance.web.public_dns
}

output "rds_endpoint" {
  description = "Endpoint completo de conexão do RDS MySQL"
  value       = aws_db_instance.myapp_db.endpoint
}

output "rds_address" {
  description = "Hostname do RDS MySQL"
  value       = aws_db_instance.myapp_db.address
}

output "application_url" {
  description = "URL para acessar a aplicação web no navegador"
  value       = "http://${aws_instance.web.public_ip}"
}

output "api_healthcheck_url" {
  description = "URL do healthcheck da API via proxy reverso"
  value       = "http://${aws_instance.web.public_ip}/api/health"
}
