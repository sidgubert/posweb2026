resource "aws_security_group" "posweb_myapp_2026_sg" {
  name        = "posweb_myapp_2026"
  description = "Security Group da instancia EC2 POSWEB 2026"
  vpc_id      = aws_default_vpc.default.id

  tags = {
    Name = "posweb_myapp_2026_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "posweb_myapp_2026_allow_ssh" {
  security_group_id = aws_security_group.posweb_myapp_2026_sg.id
  cidr_ipv4         = var.ssh_cidr_blocks[0]
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
  description       = "Acesso administrativo via SSH"
}

resource "aws_vpc_security_group_ingress_rule" "posweb_myapp_2026_allow_http" {
  security_group_id = aws_security_group.posweb_myapp_2026_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
  description       = "Acesso HTTP publico ao Nginx"
}

resource "aws_vpc_security_group_ingress_rule" "posweb_myapp_2026_allow_https" {
  security_group_id = aws_security_group.posweb_myapp_2026_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
  description       = "Acesso HTTPS publico"
}

resource "aws_vpc_security_group_ingress_rule" "posweb_myapp_2026_allow_api" {
  security_group_id = aws_security_group.posweb_myapp_2026_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 5000
  ip_protocol       = "tcp"
  to_port           = 5000
  description       = "Acesso direto a porta 5000 da API (util para testes/debug)"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.posweb_myapp_2026_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Permitir todo trafego de saida"
}