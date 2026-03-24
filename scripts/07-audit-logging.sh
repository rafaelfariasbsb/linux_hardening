#!/bin/bash
# Ubuntu Hardening - Audit & Logging Configuration
# Descrição: Configura auditd, fail2ban e log rotation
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

log "START" "Iniciando Audit & Logging Configuration"
mkdir -p /root/backups

# 1. Instalar auditd
log "INFO" "Instalando auditd..."
apt-get install -y auditd audispd-plugins
systemctl enable auditd
log "OK" "auditd instalado"

# 2. Configurar audit rules (CIS Benchmark)
backup_config "/etc/audit/rules.d/audit.rules"

log "INFO" "Configurando audit rules..."

cat > /etc/audit/rules.d/99-hardening.rules << 'EOF'
# Remove any existing rules
-D

# Buffer Size
-b 8192

# Failure Mode
-f 2

# System call auditing
-a always,exit -F arch=b64 -S addrinfo,bind,connect,setsockopt -F a0 -S socket -k network_connections
-a always,exit -F arch=b64 -S execve -k exec

# User, group, password modifications
-a always,exit -F path=/etc/group -F perm=wa -F auid>=1000 -F auid!=4294967295 -k identity
-a always,exit -F path=/etc/passwd -F perm=wa -F auid>=1000 -F auid!=4294967295 -k identity
-a always,exit -F path=/etc/gshadow -F perm=wa -F auid>=1000 -F auid!=4294967295 -k identity
-a always,exit -F path=/etc/shadow -F perm=wa -F auid>=1000 -F auid!=4294967295 -k identity

# Login and logoff events
-a always,exit -F path=/var/log/faillog -F perm=wa -F auid>=1000 -F auid!=4294967295 -k logins
-a always,exit -F path=/var/log/lastlog -F perm=wa -F auid>=1000 -F auid!=4294967295 -k logins
-a always,exit -F path=/var/log/tallylog -F perm=wa -F auid>=1000 -F auid!=4294967295 -k logins

# Session initiation
-w /var/run/utmp -p wa -k session
-w /var/log/wtmp -p wa -k logins
-w /var/log/btmp -p wa -k logins

# Permissions modifications
-a always,exit -F arch=b64 -S chmod,fchmod,fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod
-a always,exit -F arch=b64 -S chown,fchown,fchownat,lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod
-a always,exit -F arch=b64 -S setxattr,lsetxattr,fsetxattr,removexattr,lremovexattr,fremovexattr -F auid>=1000 -F auid!=4294967295 -k perm_mod

# Sudoers
-w /etc/sudoers -p wa -k scope
-w /etc/sudoers.d/ -p wa -k scope

# Immutable
-e 2
EOF

log "OK" "Audit rules criados"

# Carregar as regras
service auditd restart
augenrules --load
log "OK" "Audit rules carregados"

# 3. Configurar fail2ban (já instalado no SSH hardening)
log "INFO" "Configurando fail2ban..."
apt-get install -y fail2ban
systemctl enable fail2ban

# Criar configurações customizadas
cat > /etc/fail2ban/jail.local << 'EOF'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 5
destemail = root@localhost
sendername = Fail2Ban
action = %(action_mwl)s

[sshd]
enabled = true
port = 22
filter = sshd
logpath = /var/log/auth.log
maxretry = 5

[recidive]
enabled = true
filter = recidive
action = %(action_mwl)s
logpath = /var/log/fail2ban.log
bantime = 604800
findtime = 86400
maxretry = 5
EOF

systemctl restart fail2ban
log "OK" "fail2ban configurado"

# 4. Configurar logrotate
log "INFO" "Configurando logrotate..."
backup_config "/etc/logrotate.conf"

cat >> /etc/logrotate.d/hardening << 'EOF'
/var/log/audit/audit.log {
    daily
    rotate 30
    compress
    delaycompress
    notifempty
    create 0640 root root
    postrotate
        /sbin/service auditd restart
    endscript
}

/var/log/fail2ban.log {
    daily
    rotate 30
    compress
    delaycompress
    notifempty
    create 0644 root root
}
EOF

log "OK" "logrotate configurado"

# 5. Configurar rsyslog
log "INFO" "Configurando rsyslog..."
backup_config "/etc/rsyslog.conf"

# Habilitar remote logging (comentado por padrão)
sed -i 's/#.*imudp/imudp/' /etc/rsyslog.conf
sed -i 's/#.*imtcp/imtcp/' /etc/rsyslog.conf

cat >> /etc/rsyslog.d/50-hardening.conf << 'EOF'
# Log authentication events
auth,authpriv.*                 /var/log/auth.log
*.*;auth,authpriv.none          -/var/log/syslog
kern.*                          -/var/log/kern.log
mail.*                          -/var/log/mail.log
mail.err                        /var/log/mail.err

# Preserve logs in persistent storage
$ActionFileDefaultTemplate RSYSLOG_FileFormat
$FileOwner root
$FileGroup adm
$FileCreateMode 0640
$DirCreateMode 0755
$Umask 0022
EOF

systemctl restart rsyslog
log "OK" "rsyslog configurado"

# 6. Verificar status
log "INFO" "Verificando status de serviços..."
systemctl status auditd --no-pager || true
systemctl status fail2ban --no-pager || true
log "OK" "Status verificado"

log "SUMMARY" "========================================"
log "SUMMARY" "Audit & Logging - Configuração Completa"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ auditd instalado e configurado"
log "SUMMARY" "✓ Audit rules (CIS) aplicadas"
log "SUMMARY" "✓ fail2ban habilitado"
log "SUMMARY" "✓ logrotate configurado"
log "SUMMARY" "✓ rsyslog endurecido"
log "SUMMARY" "========================================"
log "SUMMARY" "Logs:"
log "SUMMARY" "  Audit: /var/log/audit/audit.log"
log "SUMMARY" "  Fail2ban: /var/log/fail2ban.log"
log "SUMMARY" "  Auth: /var/log/auth.log"
log "SUMMARY" "========================================"
log "FINISH" "Audit & Logging hardening concluído!"
