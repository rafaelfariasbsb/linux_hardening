#!/bin/bash
# Ubuntu Hardening - Network Security Configuration
# Descrição: Harden de rede, desabilita IPv6, protege contra ataques
# Compatibilidade: Ubuntu 20.04+

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[!] Este script deve ser executado como root${NC}"
   exit 1
fi

log() {
    local level="$1"
    shift
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${YELLOW}[${timestamp}]${NC} [${level}] $*"
}

log "START" "Iniciando Network Hardening"
mkdir -p /root/backups

# 1. Desabilitar IPv6 (opcional, comentado por padrão)
log "INFO" "Desabilitando IPv6 (opcional)..."

cat >> /etc/sysctl.d/99-hardening-network.conf << 'EOF'
# ============================================================
# Network Hardening Configuration
# ============================================================

# Disable IPv6 (descomente se não usar IPv6)
# net.ipv6.conf.all.disable_ipv6 = 1
# net.ipv6.conf.default.disable_ipv6 = 1
# net.ipv6.conf.lo.disable_ipv6 = 1

# IPv6 Hardening (aplicado mesmo se IPv6 não for desabilitado)
net.ipv6.conf.all.forwarding = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0
net.ipv6.conf.all.accept_ra = 0
net.ipv6.conf.default.accept_ra = 0
net.ipv6.conf.all.use_tempaddr = 2
net.ipv6.conf.default.use_tempaddr = 2

# IPv4 - já configurado em 05-kernel-hardening.sh
# (duplicado aqui para referência)

# ARP spoofing protection
net.ipv4.conf.all.arp_ignore = 1
net.ipv4.conf.default.arp_ignore = 1
net.ipv4.conf.all.arp_announce = 2
net.ipv4.conf.default.arp_announce = 2

# TCP wrapper - /etc/hosts.allow e /etc/hosts.deny
EOF

sysctl -p /etc/sysctl.d/99-hardening-network.conf > /dev/null
log "OK" "Configurações de IPv6 aplicadas"

# 2. Configurar TCP Wrappers (/etc/hosts.allow)
log "INFO" "Configurando TCP Wrappers..."

cat > /etc/hosts.allow << 'EOF'
# TCP Wrappers - Allow rules
# Allow SSH from anywhere (necessário para administração)
sshd: ALL

# Allow loopback
ALL: localhost 127.0.0.1 [::1]

# Adicione outras regras conforme necessário
# httpd: 192.168.1.0/255.255.255.0
EOF

log "OK" "hosts.allow configurado"

# 3. Configurar /etc/hosts.deny (negar por padrão)
log "INFO" "Configurando TCP Wrappers (deny)..."

cat > /etc/hosts.deny << 'EOF'
# TCP Wrappers - Deny rules
# Deny all by default
ALL: ALL

EOF

log "OK" "hosts.deny configurado"

# 4. Proteger contra spoofing
log "INFO" "Configurando proteção anti-spoofing..."

cat >> /etc/sysctl.d/99-hardening-network.conf << 'EOF'

# ============================================================
# Anti-Spoofing Protection
# ============================================================

# Drop packets with obviously spoofed addresses
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1

# Log Martians
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1

# Ignore ICMP redirects
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0

# Don't send redirects
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0

# Ignore bad error responses
net.ipv4.icmp_ignore_bogus_error_responses = 1

# SYN flood protection
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 2

# Disable TCP timestamps (pode quebrar redes modernas)
# net.ipv4.tcp_timestamps = 0
EOF

sysctl -p /etc/sysctl.d/99-hardening-network.conf > /dev/null
log "OK" "Anti-spoofing configurado"

# 5. Instalare disable unnecessary network services
log "INFO" "Desabilitando serviços de rede desnecessários..."

unnecessary_services=(
    "avahi-daemon"
    "cups"
    "isc-dhcp-server"
    "isc-dhcp-server6"
    "bind9"
    "vsftpd"
    "apache2"
    "dovecot"
    "slapd"
    "nfs-server"
    "rpcbind"
    "rsync"
)

for service in "${unnecessary_services[@]}"; do
    if systemctl list-unit-files | grep -q "^${service}"; then
        systemctl disable "$service" 2>/dev/null || true
        systemctl stop "$service" 2>/dev/null || true
        log "OK" "Desabilitado: $service"
    fi
done

# 6. Verificar conexões abertas
log "INFO" "Conexões de rede abertas:"
netstat -tuln 2>/dev/null | grep LISTEN || ss -tuln 2>/dev/null | grep LISTEN || true

log "SUMMARY" "========================================"
log "SUMMARY" "Network Hardening - Configuração Completa"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ IPv6 hardening aplicado"
log "SUMMARY" "✓ TCP Wrappers configurado"
log "SUMMARY" "✓ Anti-spoofing habilitado"
log "SUMMARY" "✓ SYN flood protection"
log "SUMMARY" "✓ Serviços desnecessários desabilitados"
log "SUMMARY" "✓ ICMP redirects protegido"
log "SUMMARY" "========================================"
log "SUMMARY" "Arquivos de configuração:"
log "SUMMARY" "  /etc/hosts.allow (permite)"
log "SUMMARY" "  /etc/hosts.deny (nega por padrão)"
log "SUMMARY" "========================================"
log "FINISH" "Network hardening concluído!"
