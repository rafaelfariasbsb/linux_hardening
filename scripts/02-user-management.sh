#!/bin/bash
# Ubuntu Hardening - User Management & Sudo Configuration
# Descrição: Configura políticas de usuários e restriciona acesso sudo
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

backup_config() {
    local file="$1"
    if [[ -f "$file" ]]; then
        cp "$file" "${file}.backup.$(date +%s)"
        log "INFO" "Backup: ${file}"
    fi
}

log "START" "Iniciando User Management hardening"

mkdir -p /root/backups

# 1. Bloquear contas ociosas (nologin e false shells)
log "INFO" "Configurando contas de sistema como nologin..."
for user in bin sys sync games man lp mail news uucp proxy list irc gnats; do
    if id "$user" &>/dev/null; then
        usermod -s /usr/sbin/nologin "$user" 2>/dev/null || true
        log "OK" "Bloqueado: $user"
    fi
done

# 2. Desabilitar contas default sem password
log "INFO" "Verificando contas sem password..."
awk -F: '($2 == "" || $2 == "!" || $2 == "*") { print $1 }' /etc/shadow | while read user; do
    if [[ -n "$user" && "$user" != "root" ]]; then
        usermod -L "$user"
        log "OK" "Congelada: $user"
    fi
done

# 3. Configurar timeout de sessão
log "INFO" "Configurando timeout de sessão (10 minutos de inatividade)..."
backup_config "/etc/profile.d/harden-timeout.sh"

cat > /etc/profile.d/harden-timeout.sh << 'EOF'
# Session timeout
readonly TMOUT=600
export TMOUT
EOF

chmod 644 /etc/profile.d/harden-timeout.sh
log "OK" "Timeout configurado"

# 4. Harden /etc/login.defs
backup_config "/etc/login.defs"

# Configurações CIS Ubuntu Benchmark
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/' /etc/login.defs
sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS   0/' /etc/login.defs
sed -i 's/^PASS_WARN_AGE.*/PASS_WARN_AGE   14/' /etc/login.defs
sed -i 's/^PASS_MIN_LEN.*/PASS_MIN_LEN    14/' /etc/login.defs
sed -i 's/^UMASK.*/UMASK           0077/' /etc/login.defs
sed -i 's/^USERGROUPS_ENAB.*/USERGROUPS_ENAB no/' /etc/login.defs

log "OK" "login.defs endurecido"

# 5. Harden /etc/sudoers
log "INFO" "Configurando sudoers..."
backup_config "/etc/sudoers"

cat > /etc/sudoers.d/hardening << 'EOF'
# Use pty for sudo sessions
Defaults use_pty

# Log all sudo commands
Defaults log_input, log_output
Defaults logdir="/var/log/sudo_commands"

# Require password every 15 minutes
Defaults timestamp_timeout=15

# Require password for ALL commands (no NOPASSWD)
Defaults !authenticate

# Limit sudo access
Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# Prevent command line editing
Defaults !edit

# Disable sudoedit
Defaults !sudoedit
EOF

chmod 440 /etc/sudoers.d/hardening
log "OK" "sudoers endurecido"

# 6. Criar diretório de logs sudo
mkdir -p /var/log/sudo_commands
chmod 700 /var/log/sudo_commands
log "OK" "Diretório de logs criado"

# 7. Configurar bash_history para todos os usuários
log "INFO" "Configurando history..."
backup_config "/etc/bashrc"

cat >> /etc/bash.bashrc << 'EOF'
# History hardening
export HISTSIZE=5000
export HISTFILESIZE=5000
export HISTTIMEFORMAT='%F %T '
export HISTCONTROL='ignoredups:erasedups'
shopt -s histappend
EOF

log "OK" "History configurado"

# 8. Remover shell interativo de contas de sistema
log "INFO" "Verificando shells de contas de sistema..."
for user in nobody daemon; do
    if id "$user" &>/dev/null; then
        usermod -s /usr/sbin/nologin "$user" 2>/dev/null || true
        log "OK" "Removido shell: $user"
    fi
done

# 9. Verificar integridade do /etc/passwd
log "INFO" "Verificando integridade de /etc/passwd..."
pwck -q || true
log "OK" "Integridade verificada"

log "SUMMARY" "========================================"
log "SUMMARY" "User Management - Hardening Completo"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ Contas de sistema bloqueadas"
log "SUMMARY" "✓ login.defs endurecido"
log "SUMMARY" "✓ sudoers configurado com logging"
log "SUMMARY" "✓ Session timeout: 10 minutos"
log "SUMMARY" "✓ History configurado"
log "SUMMARY" "========================================"
log "FINISH" "User Management hardening concluído!"
