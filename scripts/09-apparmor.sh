#!/bin/bash
# Ubuntu Hardening - AppArmor Mandatory Access Control
# Descrição: Configura e habilita AppArmor profiles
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

log "START" "Iniciando AppArmor Configuration"
mkdir -p /root/backups

# 1. Verificar status do AppArmor
log "INFO" "Verificando AppArmor status..."

if ! command -v aa-enabled &> /dev/null; then
    log "INFO" "AppArmor não instalado, instalando..."
    apt-get install -y apparmor apparmor-profiles apparmor-profiles-extra apparmor-utils
    log "OK" "AppArmor instalado"
else
    log "OK" "AppArmor já instalado"
fi

# 2. Habilitar AppArmor no boot
log "INFO" "Habilitando AppArmor no kernel..."

# Verificar se já está ativado no kernel
if grep -q "apparmor=1" /proc/cmdline; then
    log "OK" "AppArmor já habilitado no kernel"
else
    # Adicionar ao GRUB (para Debian/Ubuntu)
    if grep -q "^GRUB_CMDLINE_LINUX=" /etc/default/grub; then
        sed -i 's/GRUB_CMDLINE_LINUX="/GRUB_CMDLINE_LINUX="apparmor=1 security=apparmor /' /etc/default/grub
        log "OK" "AppArmor adicionado ao kernel parameters"
    fi
fi

# 3. Iniciar AppArmor daemon
log "INFO" "Iniciando AppArmor daemon..."
systemctl start apparmor
systemctl enable apparmor
log "OK" "AppArmor daemon iniciado"

# 4. Carregar profiles padrão
log "INFO" "Carregando AppArmor profiles padrão..."

# Recarregar todos os profiles
systemctl restart apparmor
log "OK" "Profiles carregados"

# 5. Listar profiles disponíveis
log "INFO" "Profiles disponíveis:"
aa-status --profiled 2>/dev/null | head -20 || true

# 6. Colocar profiles em enforce mode
log "INFO" "Mudando profiles para enforce mode..."

profiles_to_enforce=(
    "usr.bin.man"
    "usr.sbin.cupsd"
    "usr.sbin.rsyslogd"
)

for profile in "${profiles_to_enforce[@]}"; do
    if aa-status 2>/dev/null | grep -q "$profile"; then
        aa-enforce "/etc/apparmor.d/$profile" 2>/dev/null || true
        log "OK" "Enforce: $profile"
    fi
done

# 7. Criar exemplo de profile customizado
log "INFO" "Criando exemplo de custom profile..."

cat > /etc/apparmor.d/local/usr.sbin.sshd << 'EOF'
# Local modifications to usr.sbin.sshd AppArmor profile

# Permitir leitura de configurações SSH
/etc/ssh/sshd_config r,
/etc/ssh/sshd_config.d/ r,
/etc/ssh/sshd_config.d/** r,

# Logging
/var/log/auth.log w,

# Permitir SSH key auth
/root/.ssh/ r,
/root/.ssh/** r,
owner /home/**/.ssh/ r,
owner /home/**/.ssh/** r,
EOF

log "OK" "Custom profile criado"

# 8. Recarregar profiles
log "INFO" "Recarregando todos os profiles..."
systemctl reload apparmor
log "OK" "Profiles recarregados"

# 9. Status final
log "INFO" "Status AppArmor:"
aa-status --verbose 2>/dev/null | head -30 || echo "AppArmor status: $(systemctl is-active apparmor)"

# 10. Verificar logs de violações
log "INFO" "Logs de violações AppArmor recentes:"
grep -i "apparmor" /var/log/audit.log 2>/dev/null | tail -10 || echo "Nenhuma violação registrada"

log "SUMMARY" "========================================"
log "SUMMARY" "AppArmor - Configuração Completa"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ AppArmor instalado"
log "SUMMARY" "✓ AppArmor daemon ativado"
log "SUMMARY" "✓ Profiles em enforce mode"
log "SUMMARY" "✓ Custom profile SSH criado"
log "SUMMARY" "========================================"
log "SUMMARY" "Comandos úteis:"
log "SUMMARY" "  aa-status              # Ver status de profiles"
log "SUMMARY" "  aa-enforce PROFILE     # Colocar em enforce"
log "SUMMARY" "  aa-complain PROFILE    # Colocar em complain (log)"
log "SUMMARY" "  tail -f /var/log/audit.log # Ver violações"
log "SUMMARY" "========================================"
log "FINISH" "AppArmor hardening concluído!"
