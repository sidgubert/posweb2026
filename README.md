# POSWEB 2026 - People Management System

Projeto de aplicação web em 3 camadas com infraestrutura como código (IaC) na AWS via Terraform e pipeline de entrega contínua (CI/CD) via GitHub Actions.

---

## 🏛 Arquitetura

```mermaid
flowchart TD
    Client[Navegador / Cliente Web] -->|HTTP /:80| Nginx[Nginx Reverse Proxy]
    Nginx -->|/ (HTML estático)| Static[/var/www/html/index.html]
    Nginx -->|/api/* (Reverse Proxy)| Gunicorn[Gunicorn / Systemd myapp.service :5000]
    Gunicorn --> Flask[Flask REST API - myapi.py]
    Flask -->|TCP :3306 (VPC Restrita)| RDS[(AWS RDS MySQL 8.0)]
```

### Principais Componentes

1. **Frontend (`frontend/index.html`)**: Interface SPA com Bootstrap 5 e Vanilla JS. Consome `/api/people` via proxy reverso ou API direta.
2. **Backend (`backend/myapi.py`)**: API RESTful em Flask com validação de payload, health check, tratamento de exceções e orquestrada pelo Gunicorn via Systemd.
3. **Banco de Dados (`db/db.sql` e AWS RDS)**: MySQL 8.0 gerenciado com Security Group restrito apenas à instância EC2.
4. **Infraestrutura como Código (`iac/`)**: Terraform modularizado e seguro (VPC, Security Groups restritos, RDS privado, EC2 e User Data automatizado).
5. **CI/CD (`.github/workflows/deploy.yml`)**: Validação de sintaxe, envio de arquivos com SCP, injeção de variáveis via `.env` e restart automático do serviço via SSH.

---

## 🚀 Execução Local do Backend

1. Crie e ative o ambiente virtual:
   ```bash
   python -m venv venv
   # No Linux/Mac:
   source venv/bin/activate
   # No Windows:
   .\venv\Scripts\activate
   ```

2. Instale as dependências:
   ```bash
   pip install -r backend/requirements.txt
   ```

3. Configure as variáveis de ambiente em um arquivo `.env` ou exporte:
   ```env
   DB_HOST=localhost
   DB_NAME=myapp
   DB_USERNAME=root
   DB_PASSWORD=suasenha
   FLASK_DEBUG=true
   ```

4. Execute a API:
   ```bash
   python backend/myapi.py
   ```

A API estará disponível em `http://localhost:5000`. Teste o healthcheck em `http://localhost:5000/health`.

---

## ☁️ Infraestrutura com Terraform

No diretório `iac/`:

```bash
cd iac
terraform init
terraform plan
terraform apply
```

Para customizar parâmetros sensíveis sem expor no Git, crie um arquivo `terraform.tfvars` (já ignorado pelo `.gitignore`):
```hcl
aws_region  = "us-east-1"
key_name    = "posweb-myapp-2026"
db_name     = "myapp"
db_username = "myapp_user"
db_password = "SuaSenhaSeguraAqui123!"
```

---

## 🔒 Segredos do GitHub Actions

Para que o deploy funcione pelo workflow `.github/workflows/deploy.yml`, cadastre os seguintes secrets no repositório GitHub (`Settings > Secrets and variables > Actions`):

* `HOST`: Endereço IP público ou DNS da EC2.
* `USERNAME`: Usuário SSH (ex: `ubuntu`).
* `KEY`: Chave privada SSH (formato PEM / OpenSSH).
* `DB_HOST`: Endpoint hostname do RDS MySQL.
* `DB_NAME`: Nome do banco (`myapp`).
* `DB_USERNAME`: Usuário do banco de dados.
* `DB_PASSWORD`: Senha do banco de dados.