# Instalare pas cu pas (preview)
1. VM Debian 13 minimal, 4 vCPU, 8 GB RAM, 80 GB SSD, IP static, SSH din VLAN management.
2. sudo apt update && sudo apt install git ca-certificates
3. Clonați repo în /opt/reverse-proxy folosind credențiale GitHub read-only.
4. cp .env.example .env; completați imaginile verificate cu digest SHA256. Păstrați WEB_IP și MANAGEMENT_IP pe loopback până la validarea firewallului.
5. sudo bash install.sh
6. Accesați UI prin SSH tunnel: ssh -L 8181:127.0.0.1:81 user@VM. Schimbați credențialele inițiale imediat. Grafana: tunnel port 3000.
7. Verificați scripts/healthcheck.sh. Stackul de bază nu aplică încă decizii WAF. Nu publicați porturile înainte de integrarea bouncerelor și validarea regulilor.
