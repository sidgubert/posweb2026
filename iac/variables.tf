variable "aws_region" {
  description = "Região da AWS para deploy dos recursos"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Nome da Key Pair SSH cadastrada na AWS"
  type        = string
  default     = "posweb-myapp-2026"
}

variable "db_name" {
  description = "Nome do banco de dados MySQL"
  type        = string
  default     = "myapp"
}

variable "db_username" {
  description = "Usuário mestre do banco de dados MySQL"
  type        = string
  default     = "myapp_user"
}

variable "db_password" {
  description = "Senha do banco de dados MySQL"
  type        = string
  sensitive   = true
  default     = "myapp_passwd"
}

variable "ssh_cidr_blocks" {
  description = "Lista de blocos CIDR autorizados para acesso SSH na porta 22"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
