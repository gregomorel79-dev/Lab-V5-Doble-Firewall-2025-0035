#!/bin/sh
# DB-2025-0035 (VLAN 30, 10.22.35.10)
# Servicio TCP en el puerto 3306 (puerto de MySQL/MariaDB) y un servicio en el 80
# para comprobar que el firewall interno solo deja pasar el 3306.
mkdir -p /srv/db
echo "DB-2025-0035: servicio de base de datos en el puerto 3306 (solo accesible desde WEB-2025-0035)" > /srv/db/index.html
cat > /srv/nginx.conf <<'EOF'
user root;
worker_processes 1;
pid /tmp/nginx.pid;
error_log /tmp/nginx-error.log;
events { worker_connections 64; }
http {
  default_type text/plain;
  access_log /tmp/nginx-access.log;
  client_body_temp_path /tmp/cb;
  proxy_temp_path /tmp/px;
  fastcgi_temp_path /tmp/fc;
  uwsgi_temp_path /tmp/uw;
  scgi_temp_path /tmp/sc;
  server { listen 3306; root /srv/db; }
  server { listen 80; root /srv/db; }
}
EOF
nginx -c /srv/nginx.conf
netstat -tln
