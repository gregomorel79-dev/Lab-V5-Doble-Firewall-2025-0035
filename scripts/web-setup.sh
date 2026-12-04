#!/bin/sh
# WEB-2025-0035 (DMZ, 10.21.35.10)
# Servidor web HTTPS (443) con certificado autofirmado, puerto 80 y archivo de prueba EICAR.
mkdir -p /srv/web
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=WEB-2025-0035" -keyout /srv/web.key -out /srv/web.crt
echo "<h1>WEB-2025-0035 | Gregorys Morel Duluc 2025-0035 | Servidor publicado por HTTPS</h1>" > /srv/web/index.html
printf '%s\n' 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*' > /srv/web/eicar.com
cat > /srv/nginx.conf <<'EOF'
user root;
worker_processes 1;
pid /tmp/nginx.pid;
error_log /tmp/nginx-error.log;
events { worker_connections 64; }
http {
  default_type text/html;
  access_log /tmp/nginx-access.log;
  client_body_temp_path /tmp/cb;
  proxy_temp_path /tmp/px;
  fastcgi_temp_path /tmp/fc;
  uwsgi_temp_path /tmp/uw;
  scgi_temp_path /tmp/sc;
  server { listen 443 ssl; ssl_certificate /srv/web.crt; ssl_certificate_key /srv/web.key; root /srv/web; }
  server { listen 80; root /srv/web; }
}
EOF
# La plantilla trae otro servicio en el 443: se detiene antes de iniciar nginx.
kill $(netstat -tlnp | awk '/:443 /{split($7,a,"/"); print a[1]}') 2>/dev/null
sleep 1
nginx -c /srv/nginx.conf
netstat -tln
