locals {
  user_data_rendered = templatefile("${path.module}/templates/user_data.tpl", {
    db_host     = aws_db_instance.myapp_db.address
    db_name     = var.db_name
    db_username = var.db_username
    db_password = var.db_password
  })
}