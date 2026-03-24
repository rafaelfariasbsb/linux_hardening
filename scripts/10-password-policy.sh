#!/bin/bash
# Ubuntu Hardening - Password Policy via PAM
# Descrição: Configura política de senhas robusta via PAM e pwquality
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

log "START" "Iniciando Password Policy Configuration"
mkdir -p /root/backups

# 1. Instalar libpam-pwquality
log "INFO" "Instalando libpam-pwquality..."
apt-get install -y libpam-pwquality cracklib-runtime
log "OK" "libpam-pwquality instalado"

# 2. Configurar pwquality
backup_config "/etc/security/pwquality.conf"

log "INFO" "Configurando pwquality.conf..."

cat > /etc/security/pwquality.conf << 'EOF'
# Password quality checking using PAM
# man pam_pwquality para mais opções

# Minimum password length
minlen = 14

# Uppercase letters required
ucredit = -1

# Lowercase letters required
lcredit = -1

# Digits required
dcredit = -1

# Other characters required
ocredit = -1

# Reject passwords if more than 3 same consecutive characters
maxrepeat = 3

# Reject passwords if there's 3 or more same characters (case insensitive)
maxsequence = 3

# Enable checking of dictionary words
dictcheck = 1
usercheck = 1

# Enforce for root user too
enforce_for_root

# Number of remember passwords (não reusar últimas N senhas)
# Configurado em pam_unix abaixo
EOF

log "OK" "pwquality.conf configurado"

# 3. Configurar PAM (common-password)
backup_config "/etc/pam.d/common-password"

log "INFO" "Configurando PAM (common-password)..."

cat > /etc/pam.d/common-password << 'EOF'
# PAM configuration for password change

# pam_unix módulo com remember
password [success=1 default=ignore] pam_unix.so obscure use_authtok try_first_pass yescrypt remember=5

# pam_permit módulo
password required pam_permit.so

# pam_deny módulo
password required pam_deny.so

# pam_permit módulo (final)
password required pam_permit.so

# pam_pwquality
password requisite pam_pwquality.so retry=3 minlen=14 dcredit=-1 ucredit=-1 ocredit=-1 lcredit=-1

# Uncomment and set authtoken_admin to some admin user to allow admin to change user passwords
# password optional pam_gnome_keyring.so

password optional pam_gnome_keyring.so

EOF

log "OK" "common-password configurado"

# 4. Configurar login.defs (já feito em 02-user-management.sh, mas confirmar aqui)
backup_config "/etc/login.defs"

log "INFO" "Verificando login.defs..."

# Password aging
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/' /etc/login.defs || echo "PASS_MAX_DAYS   90" >> /etc/login.defs
sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS   1/' /etc/login.defs || echo "PASS_MIN_DAYS   1" >> /etc/login.defs
sed -i 's/^PASS_WARN_AGE.*/PASS_WARN_AGE   14/' /etc/login.defs || echo "PASS_WARN_AGE   14" >> /etc/login.defs

log "OK" "login.defs verificado/atualizado"

# 5. Configurar faillock (proteção contra brute force)
log "INFO" "Configurando faillock (PAM)..."

# faillock é geralmente ativado automaticamente no Ubuntu 20.04+
# Mas vamos criar uma configuração customizada

cat >> /etc/pam.d/common-auth << 'EOF'

# pam_faillock - preauth module
auth required pam_faillock.so preauth silent audit deny=5 unlock_time=900

# pam_faillock - authfail module
auth [default=die] pam_faillock.so authfail audit deny=5 unlock_time=900
EOF

log "OK" "faillock configurado"

# 6. Configurar chage para password aging (melhor modo)
log "INFO" "Configurando chage defaults..."

cat > /etc/default/useradd << 'EOF'
# useradd defaults file
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
SHELL=/bin/bash
HOME=/home
SKEL=/etc/skel
CREATE_MAIL_SPOOL=yes

# Password aging defaults
# Usar: chage -M 90 -m 1 -W 14 <username>
INACTIVE=30
EXPIRE=2099-12-31
EOF

log "OK" "chage defaults configurado"

# 7. Aplicar password aging a usuários existentes (opcional)
log "INFO" "Password aging policies:"
log "INFO" "  Max age: 90 days"
log "INFO" "  Min age: 1 day"
log "INFO" "  Warning: 14 days"
log "INFO" "  Inactive: 30 days"

# Aplicar a usuários existentes (descomente para aplicar):
# for user in $(awk -F: '$3 >= 1000 {print $1}' /etc/passwd); do
#     chage -M 90 -m 1 -W 14 -I 30 "$user"
# done

log "SUMMARY" "========================================"
log "SUMMARY" "Password Policy - Configuração Completa"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ libpam-pwquality instalado"
log "SUMMARY" "✓ Comprimento mínimo: 14 caracteres"
log "SUMMARY" "✓ Requer: MAIÚS, minús, dígito, caractere especial"
log "SUMMARY" "✓ Proteção contra repetição: max 3 iguais"
log "SUMMARY" "✓ Password aging: 90 dias max, 14 dias warning"
log "SUMMARY" "✓ faillock: 5 tentativas, 15 min de lockout"
log "SUMMARY" "✓ Remember: não reusar últimas 5 senhas"
log "SUMMARY" "========================================"
log "SUMMARY" "Comandos úteis:"
log "SUMMARY" "  chage -l <user>              # Ver aging de usuário"
log "SUMMARY" "  chage -M 90 -m 1 -W 14 <usr> # Aplicar policy"
log "SUMMARY" "  faillock --user <user>       # Ver lockouts"
log "SUMMARY" "  faillock --user <user> --reset # Reset lockout"
log "SUMMARY" "========================================"
log "FINISH" "Password policy hardening concluído!"
