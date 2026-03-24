#!/bin/bash
# Ubuntu Hardening - UFW Firewall Configuration
# Descrição: Configura UFW com política padrão DENY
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

log "START" "Iniciando configuração de Firewall (UFW)"
mkdir -p /root/backups

# 1. Instalar UFW
log "INFO" "Instalando UFW..."
apt-get install -y ufw
log "OK" "UFW instalado"

# 2. Resetar UFW para estado limpo
log "INFO" "Resetando UFW..."
echo "y" | ufw reset > /dev/null 2>&1 || true
log "OK" "UFW resetado"

# 3. Configurar políticas padrão
log "INFO" "Configurando políticas padrão (DENY all)..."
ufw default deny incoming
ufw default allow outgoing
ufw default deny routed
log "OK" "Políticas padrão: DENY incoming, ALLOW outgoing"

# 4. Permitir SSH (CRÍTICO!)
log "INFO" "Permitindo SSH (porta 22)..."
ufw allow 22/tcp comment "SSH"
log "OK" "SSH permitido"

# 5. Permitir outras portas conforme necessário
# Descomente as linhas abaixo conforme sua necessidade

# HTTP/HTTPS
# ufw allow 80/tcp comment "HTTP"
# ufw allow 443/tcp comment "HTTPS"

# DNS
# ufw allow 53/tcp comment "DNS TCP"
# ufw allow 53/udp comment "DNS UDP"

# Exemplo: permitir de IP específico
# ufw allow from 192.168.1.100 to any port 3306 comment "MySQL from trusted host"

log "INFO" "Regras padrão configuradas (apenas SSH)"

# 6. Habilitar UFW
log "INFO" "Habilitando UFW..."
echo "y" | ufw enable > /dev/null 2>&1
log "OK" "UFW habilitado"

# 7. Configurações adicionais
log "INFO" "Configurando parâmetros adicionais..."

# Proteger contra ICMP redirect attacks
ufw route deny in on eth0 from any to any proto icmp || true

# Rate limiting para SSH (max 6 conexões por 30s)
ufw limit 22/tcp comment "SSH rate limit" || true

log "OK" "Parâmetros adicionais configurados"

# 8. Mostrar status
log "INFO" "Status atual:"
ufw status verbose

log "SUMMARY" "========================================"
log "SUMMARY" "Firewall (UFW) - Configuração Completa"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ UFW instalado e habilitado"
log "SUMMARY" "✓ Política padrão: DENY incoming"
log "SUMMARY" "✓ SSH permitido e com rate limiting"
log "SUMMARY" "✓ Outgoing não restrito (customize conforme preciso)"
log "SUMMARY" "========================================"
log "SUMMARY" "Para adicionar outras regras:"
log "SUMMARY" "  ufw allow 80/tcp"
log "SUMMARY" "  ufw allow 443/tcp"
log "SUMMARY" "  ufw reload"
log "SUMMARY" "========================================"
log "FINISH" "Firewall hardening concluído!"
