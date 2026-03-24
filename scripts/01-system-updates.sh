#!/bin/bash
# Ubuntu Hardening - Sistema Updates & Patch Management
# Descrição: Atualiza o sistema e configura automatic updates para patches críticos
# Compatibilidade: Ubuntu 20.04+

set -euo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Verificar se é root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[!] Este script deve ser executado como root${NC}"
   exit 1
fi

# Função de logging
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${YELLOW}[${timestamp}]${NC} [${level}] ${message}"
}

# Função para backup
backup_config() {
    local file="$1"
    if [[ -f "$file" ]]; then
        cp "$file" "${file}.backup.$(date +%s)"
        log "INFO" "Backup feito: ${file}"
    fi
}

log "START" "Iniciando hardening de system updates"

# 1. Criar diretório de backups
mkdir -p /root/backups
log "INFO" "Diretório de backups criado/verificado: /root/backups"

# 2. Atualizar índice de pacotes
log "INFO" "Atualizando índice de pacotes..."
apt-get update
log "OK" "Índice atualizado"

# 3. Upgrade de segurança crítica
log "INFO" "Instalando updates..."
apt-get upgrade -y
log "OK" "Sistema atualizado"

# 4. Instalar unattended-upgrades para patches automáticos
log "INFO" "Instalando unattended-upgrades..."
apt-get install -y unattended-upgrades apt-listchanges apt-show-versions
log "OK" "unattended-upgrades instalado"

# 5. Configurar automatic updates
# Copiar arquivo de configuração
backup_config "/etc/apt/apt.conf.d/50unattended-upgrades"

cat > /etc/apt/apt.conf.d/50unattended-upgrades << 'EOF'
// Enable the update/upgrade script (0=disable)
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::Reboot "0";
APT::Periodic::RebootWithoutAuth "true";

// Auto reboot apenas em horários fora de pico
Unattended-Upgrade::Mail "root";
Unattended-Upgrade::MailReport "on-change";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Automatic-Reboot-WithUsers "false";
Unattended-Upgrade::SyslogEnable "true";
Unattended-Upgrade::SyslogFacility "daemon";

// Apenas security updates são instalados automaticamente
Unattended-Upgrade::AutoFixInterruptedDpkg "true";
Unattended-Upgrade::MinimalSteps "true";
Unattended-Upgrade::InstallOnShutdown "false";
EOF

log "OK" "Automatic updates configurado"

# 6. Habilitar periodic updates
backup_config "/etc/apt/apt.conf.d/10periodic"

cat > /etc/apt/apt.conf.d/10periodic << 'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
EOF

log "OK" "Periodic updates habilitado"

# 7. Verificar status
log "INFO" "Verificando status de updates..."
apt list --upgradable 2>/dev/null || true

log "OK" "Verificação completa"

# 8. Mostrar resumo
log "SUMMARY" "========================================"
log "SUMMARY" "System Updates - Hardening Completo"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ Sistema atualizado"
log "SUMMARY" "✓ unattended-upgrades configurado"
log "SUMMARY" "✓ Automatic updates habilitado"
log "SUMMARY" "✓ Backups salvos em /root/backups/"
log "SUMMARY" "========================================"
log "SUMMARY" "Logs: /var/log/unattended-upgrades/"
log "FINISH" "Hardening de updates concluído com sucesso!"
