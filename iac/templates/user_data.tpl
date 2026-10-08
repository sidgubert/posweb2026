#!/bin/bash

set -o errexit
set -o pipefail
set -o nounset

export DEBIAN_FRONTEND=noninteractive

# 1. Atualizacao de repositorios e instalacao de pacotes essenciais
apt update
apt -y install \
    net-tools \
    python3-pip \
    python3-venv \
    pkg-config \
    default-libmysqlclient-dev \
    default-mysql-client \
    nginx \
    curl

# 2. Preparacao do diretorio da aplicacao e ambiente virtual Python
mkdir -p /home/ubuntu/myapp
cd /home/ubuntu/myapp

python3 -m venv /home/ubuntu/myapp/venv
source /home/ubuntu/myapp/venv/bin/activate
pip install --upgrade pip
pip install \
    flask \
    flask-mysqldb \
    flask-cors \
    python-dotenv \
    gunicorn

# 3. Configuracao do arquivo de ambiente .env
cat <<EOF > /home/ubuntu/myapp/.env
DB_HOST=${db_host}
DB_NAME=${db_name}
DB_USERNAME=${db_username}
DB_PASSWORD=${db_password}
FLASK_DEBUG=false
EOF

chown -R ubuntu:ubuntu /home/ubuntu/myapp
chmod 600 /home/ubuntu/myapp/.env

# 4. Configuracao do servico Systemd para Gunicorn
cat <<EOF > /etc/systemd/system/myapp.service
[Unit]
Description=Gunicorn instance to serve POSWEB 2026 API
After=network.target

[Service]
User=ubuntu
Group=www-data
WorkingDirectory=/home/ubuntu/myapp
EnvironmentFile=/home/ubuntu/myapp/.env
ExecStart=/home/ubuntu/myapp/venv/bin/gunicorn --workers 3 --bind 127.0.0.1:5000 myapi:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# 5. Configuracao do Nginx como Servidor Web e Reverse Proxy para /api/
cat <<'EOF' > /etc/nginx/sites-available/default
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /var/www/html;
    index index.html index.htm;

    server_name _;

    location / {
        try_files $uri $uri/ =404;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:5000/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

# 6. Ativacao e reinicializacao dos servicos
systemctl daemon-reload
systemctl restart nginx
systemctl enable nginx

# Se o myapi.py ja tiver sido colocado aqui, inicializa o servico; caso contrario habilita para o deploy
if [ -f /home/ubuntu/myapp/myapi.py ]; then
    systemctl restart myapp
fi
systemctl enable myapp