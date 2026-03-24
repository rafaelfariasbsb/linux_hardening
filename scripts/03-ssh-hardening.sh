#!/bin/bash
# Ubuntu Hardening - SSH Daemon Hardening
# Descrição: Harden SSH com key-only auth, desabilitar root login, etc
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

log "START" "Iniciando SSH Hardening"
mkdir -p /root/backups

# 1. Fazer backup do sshd_config
backup_config "/etc/ssh/sshd_config"

# 2. Configurações SSH hardened
log "INFO" "Configurando sshd_config..."

cat > /etc/ssh/sshd_config << 'EOF'
# This is the ssh server system-wide configuration file.
# See sshd_config(5) for more information.

Port 22
AddressFamily inet
ListenAddress 0.0.0.0

# HostKeys
HostKey /etc/ssh/ssh_host_ed25519_key
HostKey /etc/ssh/ssh_host_rsa_key

# Authentication
PubkeyAuthentication yes
AuthorizedKeysFile      .ssh/authorized_keys .ssh/authorized_keys2
AuthorizedKeysCommand /usr/bin/sss_authorized_keys
AuthorizedKeysCommandUser nobody

# Desabilitar password authentication
PasswordAuthentication no
PermitEmptyPasswords no
PubkeyAcceptedKeyTypes ssh-ed25519,rsa-sha2-512,rsa-sha2-256

# Kerberos e GSSAPI
KerberosAuthentication no
GSSAPIAuthentication no
UsePAM yes

# Opções de segurança
PermitRootLogin no
ChallengeResponseAuthentication no
UsePAM yes
X11Forwarding no
X11UseLocalhost yes
PermitUserEnvironment no
Compression delayed
AllowAgentForwarding no
AllowTcpForwarding no
GatewayPorts no
PermitTunnel no
ClientAliveInterval 300
ClientAliveCountMax 2
VersionAddendum none

# Logging
SyslogFacility AUTH
LogLevel VERBOSE

# Hardened cipher suites e MACs
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,hmac-sha2-512,hmac-sha2-256
KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group16-sha512,diffie-hellman-group18-sha512

# Match blocks
Match User anoncvs
        X11Forwarding no
        AllowTcpForwarding no
        PermitTTY no
        ForceCommand cvs server
EOF

chmod 600 /etc/ssh/sshd_config
log "OK" "sshd_config configurado"

# 3. Gerar chaves modernas se não existirem
log "INFO" "Verificando chaves SSH..."
ssh-keygen -A
log "OK" "Chaves SSH geradas/verificadas"

# 4. Remover chaves fracas
log "INFO" "Removendo chaves DSA (fraca)..."
rm -f /etc/ssh/ssh_host_dsa_key*
log "OK" "Chaves DSA removidas"

# 5. Verificar sintaxe e restart
log "INFO" "Verificando sintaxe sshd_config..."
if sshd -t; then
    log "OK" "Sintaxe válida"
    systemctl restart ssh
    log "OK" "SSH restarted"
else
    log "ERROR" "Sintaxe inválida em sshd_config!"
    exit 1
fi

# 6. Configurar fail2ban para SSH
log "INFO" "Configurando fail2ban..."
apt-get install -y fail2ban
systemctl enable fail2ban
systemctl restart fail2ban
log "OK" "fail2ban instalado e ativado"

# 7. Criar arquivo de config fail2ban para SSH
cat > /etc/fail2ban/jail.d/sshd.local << 'EOF'
[sshd]
enabled = true
port = 22
filter = sshd
logpath = /var/log/auth.log
maxretry = 5
findtime = 600
bantime = 3600
EOF

systemctl restart fail2ban
log "OK" "fail2ban configurado para SSH"

# 8. Desabilitar SSH do root via configuração do PAM (dupla verificação)
log "INFO" "Endurecendo acesso do root..."
echo "auth required pam_listfile.so onerr=fail item=user sense=deny file=/etc/ssh/denied_users" >> /etc/pam.d/sshd
echo "root" > /etc/ssh/denied_users
chmod 600 /etc/ssh/denied_users
log "OK" "Root login via SSH bloqueado em PAM"

log "SUMMARY" "========================================"
log "SUMMARY" "SSH Hardening - Completo"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ Password authentication desabilitado"
log "SUMMARY" "✓ Root login desabilitado"
log "SUMMARY" "✓ Ciphers e KEX endurecidos"
log "SUMMARY" "✓ X11Forwarding desabilitado"
log "SUMMARY" "✓ Port forwarding desabilitado"
log "SUMMARY" "✓ fail2ban configurado"
log "SUMMARY" "✓ Ed25519 e RSA como preferred keys"
log "SUMMARY" "========================================"
log "SUMMARY" "⚠️  IMPORTANTE: Use SSH keys para login!"
log "SUMMARY" "Arquivo original: /etc/ssh/sshd_config.backup.*"
log "FINISH" "SSH Hardening concluído!"
