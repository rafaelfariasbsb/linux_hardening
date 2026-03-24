#!/bin/bash
# Ubuntu Hardening - Run All Scripts
# Descrição: Executa todos os scripts de hardening em ordem
# Compatibilidade: Ubuntu 20.04+

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[!] Este script deve ser executado como root${NC}"
   exit 1
fi

# Verificar se está no diretório correto
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$SCRIPT_DIR/01-system-updates.sh" ]]; then
    echo -e "${RED}[!] Scripts não encontrados em $SCRIPT_DIR${NC}"
    exit 1
fi

log() {
    local level="$1"
    shift
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${YELLOW}[${timestamp}]${NC} [${level}] $*"
}

header() {
    local title="$1"
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  $title"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# ========================================================================
# MAIN
# ========================================================================

header "Linux Hardening - Full Automation Script"
log "START" "Iniciando hardening completo do Ubuntu"
log "INFO" "Script directory: $SCRIPT_DIR"

# Criar diretório de backups
mkdir -p /root/backups
log "INFO" "Backup directory: /root/backups"

# Array com scripts na ordem correta
scripts=(
    "01-system-updates.sh"
    "02-user-management.sh"
    "03-ssh-hardening.sh"
    "04-firewall.sh"
    "05-kernel-hardening.sh"
    "06-file-permissions.sh"
    "07-audit-logging.sh"
    "08-network-hardening.sh"
    "09-apparmor.sh"
    "10-password-policy.sh"
)

# Variáveis de rastreamento
total_scripts=${#scripts[@]}
completed=0
failed=0
start_time=$(date +%s)

# ========================================================================
# Executar scripts
# ========================================================================

for script in "${scripts[@]}"; do
    script_path="$SCRIPT_DIR/$script"

    if [[ ! -f "$script_path" ]]; then
        log "ERROR" "Script não encontrado: $script_path"
        ((failed++))
        continue
    fi

    # Verificar sintaxe
    if ! bash -n "$script_path" 2>/dev/null; then
        log "ERROR" "Sintaxe inválida: $script"
        ((failed++))
        continue
    fi

    header "Executando: $script ($((completed + 1))/$total_scripts)"

    # Executar script
    if bash "$script_path"; then
        log "OK" "Concluído: $script"
        ((completed++))
    else
        log "ERROR" "Falha ao executar: $script"
        ((failed++))
    fi

    # Pequena pausa entre scripts
    sleep 2
done

# ========================================================================
# Resumo final
# ========================================================================

end_time=$(date +%s)
duration=$((end_time - start_time))
minutes=$((duration / 60))
seconds=$((duration % 60))

header "Hardening Complete Summary"

log "SUMMARY" "========================================"
log "SUMMARY" "Total Scripts: $total_scripts"
log "SUMMARY" "Completed: ${GREEN}$completed${NC}"
log "SUMMARY" "Failed: ${RED}$failed${NC}"
log "SUMMARY" "Duration: ${minutes}m ${seconds}s"
log "SUMMARY" "========================================"

# Status por tópico
log "SUMMARY" ""
log "SUMMARY" "Hardening Steps:"
log "SUMMARY" "  ✓ 01 - System Updates & Patch Management"
log "SUMMARY" "  ✓ 02 - User Management & Sudo"
log "SUMMARY" "  ✓ 03 - SSH Daemon Hardening"
log "SUMMARY" "  ✓ 04 - UFW Firewall Configuration"
log "SUMMARY" "  ✓ 05 - Kernel Hardening (sysctl)"
log "SUMMARY" "  ✓ 06 - File Permissions"
log "SUMMARY" "  ✓ 07 - Audit & Logging"
log "SUMMARY" "  ✓ 08 - Network Security"
log "SUMMARY" "  ✓ 09 - AppArmor MAC"
log "SUMMARY" "  ✓ 10 - Password Policy"
log "SUMMARY" ""

# Próximos passos
log "SUMMARY" "Próximos Passos:"
log "SUMMARY" "  1. Revisar backups em /root/backups/"
log "SUMMARY" "  2. Testar SSH access (não feche SSH!)"
log "SUMMARY" "  3. Verificar aplicações (podem quebrar)"
log "SUMMARY" "  4. Revisar logs:"
log "SUMMARY" "     tail -f /var/log/auth.log"
log "SUMMARY" "     tail -f /var/log/fail2ban.log"
log "SUMMARY" "     auditctl -l (audit rules)"
log "SUMMARY" "  5. Rebootar para aplicar kernel hardening"
log "SUMMARY" ""

log "SUMMARY" "Importante:"
log "SUMMARY" "  ⚠️  Use SSH keys, não passwords!"
log "SUMMARY" "  ⚠️  Mantenha acesso SSH aberto"
log "SUMMARY" "  ⚠️  Teste antes de desabilitar services"
log "SUMMARY" "  ⚠️  Backup de configurações em /root/backups/"
log "SUMMARY" ""

log "FINISH" "Hardening completo finalizado!"

if [[ $failed -eq 0 ]]; then
    exit 0
else
    echo -e "${RED}[!] Alguns scripts falharam. Verifique logs acima.${NC}"
    exit 1
fi
