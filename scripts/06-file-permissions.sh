#!/bin/bash
# Ubuntu Hardening - File Permissions Hardening
# Descrição: Restringe permissões em arquivos sensíveis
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

log "START" "Iniciando File Permissions Hardening"
mkdir -p /root/backups

# Array de arquivos e suas permissões corretas
declare -A file_perms=(
    ["/etc/passwd"]=644
    ["/etc/shadow"]=640
    ["/etc/group"]=644
    ["/etc/gshadow"]=640
    ["/etc/sudoers"]=440
    ["/root/.ssh"]=700
    ["/root/.ssh/authorized_keys"]=600
    ["/root/.ssh/private_key"]=600
    ["/boot/grub/grub.cfg"]=600
    ["/etc/grub.d"]=755
)

log "INFO" "Aplicando permissões em arquivos críticos..."

for file in "${!file_perms[@]}"; do
    if [[ -e "$file" ]]; then
        current_perm=$(stat -c "%a" "$file" 2>/dev/null)
        expected_perm="${file_perms[$file]}"

        if [[ "$current_perm" != "$expected_perm" ]]; then
            chmod "${expected_perm}" "$file"
            log "OK" "Permissão alterada: $file ($current_perm -> $expected_perm)"
        else
            log "OK" "Permissão OK: $file ($expected_perm)"
        fi
    fi
done

# 1. Proteger /etc/passwd
log "INFO" "Endurecendo acesso a /etc/passwd..."
chmod 644 /etc/passwd
chown root:root /etc/passwd
log "OK" "/etc/passwd protegido"

# 2. Proteger /etc/shadow
log "INFO" "Endurecendo acesso a /etc/shadow..."
chmod 640 /etc/shadow
chown root:shadow /etc/shadow
log "OK" "/etc/shadow protegido"

# 3. Proteger /etc/group
log "INFO" "Endurecendo acesso a /etc/group..."
chmod 644 /etc/group
chown root:root /etc/group
log "OK" "/etc/group protegido"

# 4. Proteger /etc/gshadow
log "INFO" "Endurecendo acesso a /etc/gshadow..."
chmod 640 /etc/gshadow
chown root:shadow /etc/gshadow
log "OK" "/etc/gshadow protegido"

# 5. Proteger sudoers
log "INFO" "Endurecendo acesso a /etc/sudoers..."
chmod 440 /etc/sudoers
chown root:root /etc/sudoers
find /etc/sudoers.d -type f -exec chmod 440 {} \;
log "OK" "/etc/sudoers protegido"

# 6. Proteger cron
log "INFO" "Endurecendo acesso a arquivos cron..."
chmod 700 /var/spool/cron
chmod 700 /var/spool/cron/crontabs
chmod 600 /etc/crontab
chown root:root /etc/cron.d
chmod 700 /etc/cron.d
log "OK" "Cron files protegidos"

# 7. Proteger SSH keys
log "INFO" "Endurecendo acesso a .ssh..."
if [[ -d /root/.ssh ]]; then
    chmod 700 /root/.ssh
    find /root/.ssh -type f -exec chmod 600 {} \;
    log "OK" ".ssh endurecido"
fi

# 8. Proteger GRUB
log "INFO" "Endurecendo acesso ao GRUB..."
if [[ -f /boot/grub/grub.cfg ]]; then
    chmod 600 /boot/grub/grub.cfg
    log "OK" "GRUB configurado"
fi

# 9. Remover permissão setuid/setgid desnecessários
log "INFO" "Removendo SUID/SGID desnecessários..."

# Binários que podem ser perigosos com SUID
dangerous_suid=(
    "/usr/bin/at"
    "/usr/bin/write"
)

for binary in "${dangerous_suid[@]}"; do
    if [[ -f "$binary" && -u "$binary" ]]; then
        chmod u-s "$binary"
        log "OK" "SUID removido: $binary"
    fi
done

# 10. Encontrar arquivos com SUID/SGID (para auditoria)
log "INFO" "Arquivos com SUID/SGID encontrados:"
find / -xdev \( -perm -4000 -o -perm -2000 \) -type f 2>/dev/null | head -20 | while read file; do
    log "AUDIT" "  $file"
done

# 11. Proteger logs
log "INFO" "Endurecendo acesso a logs..."
find /var/log -type f -exec chmod 640 {} \;
find /var/log -type d -exec chmod 755 {} \;
log "OK" "Logs protegidos"

# 12. Proteger /tmp com sticky bit
log "INFO" "Verificando /tmp sticky bit..."
chmod 1777 /tmp
chmod 1777 /var/tmp
chmod 1777 /dev/shm
log "OK" "/tmp, /var/tmp, /dev/shm com sticky bit"

log "SUMMARY" "========================================"
log "SUMMARY" "File Permissions Hardening - Completo"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ /etc/passwd: 644"
log "SUMMARY" "✓ /etc/shadow: 640"
log "SUMMARY" "✓ /etc/sudoers: 440"
log "SUMMARY" "✓ Cron files: 600/700"
log "SUMMARY" "✓ SSH keys: 600/700"
log "SUMMARY" "✓ /tmp sticky bit: 1777"
log "SUMMARY" "✓ Logs protegidos: 640"
log "SUMMARY" "========================================"
log "FINISH" "File permissions hardening concluído!"
