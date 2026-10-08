resource "aws_db_instance" "myapp_db" {
  allocated_storage      = 20
  db_name                = var.db_name
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  username               = var.db_username
  password               = var.db_password
  parameter_group_name   = "default.mysql8.0"
  vpc_security_group_ids = [aws_security_group.posweb_mydb_2026_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false

  tags = {
    Name = "posweb-mydb-2026"
  }
}

resource "aws_security_group" "posweb_mydb_2026_sg" {
  name        = "posweb_mydb_2026"
  description = "Security Group do RDS MySQL - permite conexoes apenas da aplicacao"
  vpc_id      = aws_default_vpc.default.id

  tags = {
    Name = "posweb_mydb_2026_sg"
  }
}

# Regra restrita: permite trafego na porta 3306 EXCLUSIVAMENTE vindo da EC2 da aplicacao
resource "aws_vpc_security_group_ingress_rule" "posweb_mydb_2026_allow_mysql" {
  security_group_id            = aws_security_group.posweb_mydb_2026_sg.id
  referenced_security_group_id = aws_security_group.posweb_myapp_2026_sg.id
  from_port                    = 3306
  ip_protocol                  = "tcp"
  to_port                      = 3306
  description                  = "Permitir MySQL apenas a partir do security group da EC2"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4_mydb" {
  security_group_id = aws_security_group.posweb_mydb_2026_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Permitir todo trafego de saida"
}