# Laboratorio V5 · Defensa en profundidad con doble firewall

> ▶️ **Video de la demostración:** [https://youtu.be/qRf8sGgCuRQ](https://youtu.be/qRf8sGgCuRQ)

**Estudiante:** Gregorys Morel Duluc · **Matrícula:** 2025-0035 · **Materia:** Seguridad de Redes · **ITLA**

---

## 1. Propósito del laboratorio

Aplicar **defensa en profundidad** con dos firewalls FortiGate para que el servidor público no sea un camino directo hacia la base de datos ni hacia los usuarios:

- Un **firewall perimetral (FWP)** recibe el tráfico de Internet (router ISP) y publica el servidor web **solo por HTTPS** mediante una **IP virtual**.
- El servidor web queda en una **DMZ** ubicada **entre** el firewall perimetral y el **firewall interno (FWI)**.
- Detrás del firewall interno están la **base de datos** y los **usuarios**, cada uno en su propia VLAN.
- El firewall interno solo permite **WEB → DB por TCP 3306**, bloquea cualquier otro tráfico que la DMZ inicie hacia dentro, aplica **IPS** al tráfico que viene de la DMZ y **antivirus** a las descargas de los usuarios.

Toda la configuración y la demostración de los FortiGate (FortiOS 7.0.9) se hizo por **GUI**. Por consola solo se configuró la interfaz de gestión de cada FortiGate para poder abrir su GUI.

## 2. Topología

**Diagrama:**

![Diagrama de la topología](img/00-diagrama.png)

**Topología en GNS3** (el nombre del proyecto muestra nombre y matrícula; todos los equipos de red con hostname `<equipo>-2025-0035`):

![Topología GNS3](img/01-topologia-gns3.png)

| Equipo | Tipo | Función |
|---|---|---|
| ISP-2025-0035 | Cisco c7200 | Router ISP delante del firewall perimetral |
| FWP-2025-0035 | FortiGate 7.0.9 | Firewall perimetral: NAT, IP virtual HTTPS |
| SW-2025-0035 | Cisco IOSvL2 | Switch con las VLAN 20 (DMZ), 30 (base de datos) y 40 (usuarios) |
| FWI-2025-0035 | FortiGate 7.0.9 | Firewall interno: microsegmentación, IPS y antivirus |
| WEB-2025-0035 | Linux (nginx) | Servidor web en la DMZ |
| DB-2025-0035 | Linux | Servidor de base de datos (servicio TCP 3306) |
| PC-EXT | Linux | PC externo (Internet) |
| PC-INT | Linux | PC interno (usuarios) |
| SW-MGMT | Switch de GNS3 | Red de gestión para abrir el GUI de los FortiGate |

## 3. Tabla de direccionamiento

El direccionamiento se basa en la matrícula **2025-0035**: el segundo octeto `20` (año 2025) y el tercero `35` (número 0035) se repiten en todas las redes.

| Red | Segmento | Equipo | Interfaz | Dirección IP | Gateway |
|---|---|---|---|---|---|
| Externa | 200.20.35.0/24 | ISP-2025-0035 | Fa0/0 | 200.20.35.1 | — |
| | | PC-EXT | eth0 | 200.20.35.10 | 200.20.35.1 |
| ISP ↔ FWP | 100.20.35.0/29 | ISP-2025-0035 | Fa1/0 | 100.20.35.1 | — |
| | | FWP-2025-0035 | port1 (WAN-ISP) | 100.20.35.2 | 100.20.35.1 |
| | | IP virtual del web | — | 100.20.35.3 (TCP 443) | — |
| DMZ · VLAN 20 | 10.21.35.0/24 | FWP-2025-0035 | port2 (DMZ) | 10.21.35.1 | — |
| | | FWI-2025-0035 | port1 (DMZ) | 10.21.35.2 | 10.21.35.1 |
| | | WEB-2025-0035 | eth0 | 10.21.35.10 | 10.21.35.1 |
| Base de datos · VLAN 30 | 10.22.35.0/24 | FWI-2025-0035 | port2 (BASE-DATOS) | 10.22.35.1 | — |
| | | DB-2025-0035 | eth0 | 10.22.35.10 | 10.22.35.1 |
| Usuarios · VLAN 40 | 10.23.35.0/24 | FWI-2025-0035 | port3 (USUARIOS) | 10.23.35.1 | — |
| | | PC-INT | eth0 | 10.23.35.10 | 10.23.35.1 |
| Gestión | 10.20.35.0/24 | FWP-2025-0035 | port3 | 10.20.35.11 | — |
| | | FWI-2025-0035 | port4 (GESTION) | 10.20.35.12 | — |

**Puertos del switch SW-2025-0035:**

| Puerto | Conectado a | VLAN |
|---|---|---|
| Gi0/0 | FWP port2 | 20 (DMZ) |
| Gi0/1 | WEB-2025-0035 | 20 (DMZ) |
| Gi0/2 | FWI port1 | 20 (DMZ) |
| Gi0/3 | FWI port2 | 30 (BASE-DATOS) |
| Gi1/0 | FWI port3 | 40 (USUARIOS) |
| Gi1/1 | DB-2025-0035 | 30 (BASE-DATOS) |
| Gi1/2 | PC-INT | 40 (USUARIOS) |

## 4. Descripción de lo implementado y evidencias

### 4.1 Direccionamiento y conectividad base (objetivo 1)

Hostnames con la matrícula en todos los equipos de red, direccionamiento basado en la matrícula y conectividad básica de cada equipo con su firewall.

VLAN del switch:

![VLAN del switch](img/02-sw-vlans.png)

Router ISP configurado, con conectividad hacia FWP (100.20.35.2) y hacia PC-EXT (200.20.35.10):

![ISP](img/03-isp-config-ping.png)

Acceso a la red de gestión de los dos FortiGate:

![Ping a la gestión](img/04-ping-gestion-fortigates.png)

Conectividad de PC-INT, WEB y DB con sus firewalls:

![Ping PC-INT](img/14-pcint-ping.png)

![Ping WEB](img/15-web-ping.png)

![Ping DB](img/16-db-ping.png)

### 4.2 Arquitectura (objetivo 2)

- **FWP**: port1 hacia el ISP (rol WAN), port2 hacia la DMZ (rol DMZ). Ruta por defecto hacia el ISP y rutas hacia 10.22.35.0/24 y 10.23.35.0/24 por FWI (10.21.35.2). NAT de salida para la red de usuarios.
- **FWI**: port1 en la DMZ, port2 en la base de datos y port3 en los usuarios. Ruta por defecto hacia FWP (10.21.35.1).
- **Switch**: VLAN 20, 30 y 40 separadas. Las zonas solo se comunican a través de los firewalls.

Interfaces de FWP:

![FWP port1](img/05-fwp-port1-wan.png)

![FWP port2](img/06-fwp-port2-dmz.png)

Rutas estáticas de FWP:

![Rutas FWP](img/07-fwp-rutas.png)

Interfaces y ruta de FWI:

![Interfaces FWI](img/11-fwi-interfaces.png)

![Ruta FWI](img/12-fwi-ruta.png)

**Traceroute** de PC-INT a PC-EXT: pasa por FWI (10.23.35.1), luego por FWP en la DMZ (10.21.35.1), luego por el ISP (100.20.35.1) y llega al externo. La DMZ queda entre los dos firewalls y el ISP delante del perimetral:

![Traceroute](img/17-traceroute.png)

### 4.3 Publicación segura (objetivo 3)

El servidor web se publica con la **IP virtual `VIP-WEB-HTTPS`** (100.20.35.3 → 10.21.35.10, solo TCP 443). La política `INTERNET-a-WEB-HTTPS` solo permite el servicio HTTPS hacia esa IP virtual, con registro de todas las sesiones. La política `USUARIOS-a-INTERNET` da salida con NAT a la red de usuarios.

![IP virtual](img/08-fwp-vip-https.png)

![Política de publicación](img/09-fwp-politica-vip.png)

![Políticas de FWP](img/10-fwp-politicas.png)

Servidor web escuchando en 443 y 80:

![Servicios del WEB](img/27-web-servicios.png)

Desde **PC-EXT**: el acceso por **HTTPS funciona** y el **puerto 80 queda cerrado** (timeout), aunque el servidor sí escucha en el 80:

![HTTPS permitido y HTTP bloqueado](img/18-pcext-https-ok-http-bloqueado.png)

**Logs** de FWP filtrados por PC-EXT (200.20.35.10): HTTPS hacia la IP virtual aceptado por `INTERNET-a-WEB-HTTPS` y los intentos a otro puerto denegados por la política implícita (0):

![Logs de FWP](img/29-fwp-log-publicacion.png)

### 4.4 Web a base de datos (objetivo 4)

En FWI:

| Política | Origen → Destino | Servicio | Acción |
|---|---|---|---|
| `WEB-a-DB-3306` | WEB-SERVER (DMZ) → DB-SERVER (BASE-DATOS) | MYSQL (TCP 3306) | ACCEPT con IPS |
| `DMZ-a-INTERNO-BLOQUEADO` | DMZ → BASE-DATOS y USUARIOS | ALL | DENY con registro |
| `USUARIOS-a-INTERNET` | RED-USUARIOS → DMZ / Internet | ALL | ACCEPT con antivirus |

![Políticas de FWI](img/13-fwi-politicas-ips-av.png)

La base de datos escucha en el 3306 y en el 80:

![Servicios de la DB](img/28-db-servicios.png)

Desde **WEB**: el **3306 se permite** y el **80 hacia la DB se bloquea**:

![WEB a DB](img/19-web-db-3306-ok-80-bloqueado.png)

La DMZ **no puede iniciar** tráfico hacia los usuarios (ping a PC-INT bloqueado):

![DMZ a usuarios bloqueado](img/20-web-ping-usuarios-bloqueado-ips.png)

**Logs** de FWI: `WEB-a-DB-3306` aceptado, `DMZ-a-INTERNO-BLOQUEADO` con *policy violation* y los bloqueos por UTM:

![Logs de tráfico de FWI](img/21-fwi-log-trafico.png)

### 4.5 Inspección (objetivo 5)

**IPS en FWI** sobre el tráfico de la DMZ. El perfil `IPS-DMZ` bloquea las firmas de severidad crítica y alta e incluye una firma propia contra SQL injection hacia la base de datos:

```
F-SBID( --name "SQLi-DMZ-a-DB"; --protocol tcp; --dst_port 3306; --flow from_client; --pattern "UNION SELECT"; --no_case; )
```

![Firma IPS](img/22-fwi-firma-ips.png)

![Perfil IPS](img/23-fwi-perfil-ips.png)

Desde WEB se envía un patrón de SQL injection hacia el 3306 de la DB (última línea de la captura del punto 4.4). El IPS lo **descarta** y lo registra:

![Log IPS](img/24-fwi-log-ips.png)

**Antivirus en FWI** sobre las descargas de los usuarios (perfil `default` en `USUARIOS-a-INTERNET`). PC-INT intenta descargar el archivo de prueba **EICAR** y FortiGate responde `403 Forbidden`:

![Descarga EICAR bloqueada](img/25-pcint-eicar-bloqueado.png)

![Log antivirus](img/26-fwi-log-antivirus.png)

## 5. Archivos de configuración

| Equipo | Archivo |
|---|---|
| FWP-2025-0035 | [`configs/FWP-2025-0035.conf`](configs/FWP-2025-0035.conf) |
| FWI-2025-0035 | [`configs/FWI-2025-0035.conf`](configs/FWI-2025-0035.conf) |
| SW-2025-0035 | [`configs/SW-2025-0035.txt`](configs/SW-2025-0035.txt) |
| ISP-2025-0035 | [`configs/ISP-2025-0035.txt`](configs/ISP-2025-0035.txt) |

Los FortiGate se respaldaron desde el GUI (*admin > Configuration > Backup*). SW-MGMT es el switch integrado de GNS3 y no tiene configuración propia.

## 6. Scripts

| Script | Uso |
|---|---|
| [`scripts/web-setup.sh`](scripts/web-setup.sh) | Servidor web HTTPS (nginx con certificado autofirmado) y archivo EICAR en WEB-2025-0035 |
| [`scripts/db-setup.sh`](scripts/db-setup.sh) | Servicio TCP 3306 y servicio en el 80 en DB-2025-0035 |
| [`scripts/hosts-red.txt`](scripts/hosts-red.txt) | Configuración de red de los equipos finales |
| [`scripts/pruebas.sh`](scripts/pruebas.sh) | Comandos de prueba usados en la demostración |

## 7. Estructura del repositorio

```
├── README.md
├── configs/   un archivo de configuración por equipo de red
├── img/       diagrama y evidencias
└── scripts/   preparación de servidores y pruebas
```

## 8. Notas

- La imagen Linux usada para DB-2025-0035 no incluye MariaDB. El servicio de base de datos se representa con un servicio TCP en el **puerto 3306**, que es lo que controla el firewall interno.
- El FortiGate interno necesitó 2 GB de RAM para cargar las firmas de IPS y antivirus.
