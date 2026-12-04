# Pruebas del laboratorio (cada bloque se ejecuta en la consola indicada)

# --- PC-INT: arquitectura (FWI -> FWP -> ISP -> externo)
traceroute -n 200.20.35.10

# --- PC-EXT: publicación segura
curl -k https://100.20.35.3          # permitido (HTTPS por la IP virtual)
curl -m 5 http://100.20.35.3         # bloqueado (puerto 80 no publicado)

# --- WEB-2025-0035: web a base de datos
wget -qO- http://10.22.35.10:3306    # permitido (TCP 3306)
wget -T 5 -qO- http://10.22.35.10:80 # bloqueado
ping -c 3 10.23.35.10                # bloqueado (la DMZ no inicia tráfico hacia usuarios)

# --- WEB-2025-0035: IPS (patrón de SQL injection hacia la base de datos)
printf 'GET /?id=1 UNION SELECT user,password FROM mysql.user HTTP/1.0\r\n\r\n' | nc -w 5 10.22.35.10 3306

# --- PC-INT: antivirus (descarga del archivo de prueba EICAR)
wget -O /tmp/eicar.com http://10.21.35.10/eicar.com
