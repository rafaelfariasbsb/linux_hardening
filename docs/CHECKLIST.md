# Ubuntu Hardening - Complete Checklist

## 📋 Checklist de Hardening

Use este checklist para acompanhar o progresso do hardening do seu servidor Ubuntu.

---

## Fase 1: Preparação ✓

### Pré-Requisitos
- [ ] Ubuntu 20.04 LTS ou newer instalado
- [ ] Acesso root ou sudo configurado
- [ ] SSH keys já geradas (não vou usar passwords!)
- [ ] Backup dos dados importantes
- [ ] Conhecimento básico de Linux

### Preparação do Ambiente
- [ ] Clonar repo: `git clone git@github.com:rafaelfariasbsb/linux_hardening.git`
- [ ] Entrar no diretório: `cd linux_hardening`
- [ ] Revisar este checklist completamente
- [ ] Testar em VM primeiro (não em produção!)

---

## Fase 2: Execução dos Scripts

### 01 - System Updates & Patch Management
- [ ] Executar script: `sudo bash scripts/01-system-updates.sh`
- [ ] Verificar logs: `cat /var/log/unattended-upgrades/unattended-upgrades.log`
- [ ] Status: `systemctl status unattended-upgrades`
- [ ] ✅ Backups em `/root/backups/`

### 02 - User Management & Sudo
- [ ] Executar script: `sudo bash scripts/02-user-management.sh`
- [ ] Testar: `sudo -l` (verificar permissões sudo)
- [ ] Verificar timeout: `echo $TMOUT`
- [ ] Logs sudo em: `/var/log/sudo_commands/`
- [ ] ✅ Contas de sistema bloqueadas
- [ ] ✅ Password policy aplicada

### 03 - SSH Hardening
- [ ] Executar script: `sudo bash scripts/03-ssh-hardening.sh`
- [ ] ⚠️ **CRÍTICO**: Verificar SSH antes de logout!
  ```bash
  # Em outro terminal
  ssh -v user@localhost
  # Deve conectar com key-only auth
  ```
- [ ] Verificar config: `sudo sshd -t`
- [ ] Ver regras fail2ban: `sudo fail2ban-client status sshd`
- [ ] ✅ Senha desabilitada
- [ ] ✅ Root login bloqueado
- [ ] ✅ fail2ban ativo

### 04 - Firewall (UFW)
- [ ] Executar script: `sudo bash scripts/04-firewall.sh`
- [ ] Verificar status: `sudo ufw status verbose`
- [ ] Testar SSH: `ssh user@localhost` (deve funcionar)
- [ ] Adicionar regras conforme necessário:
  ```bash
  sudo ufw allow 80/tcp  # Se usar HTTP
  sudo ufw allow 443/tcp # Se usar HTTPS
  ```
- [ ] ✅ UFW habilitado
- [ ] ✅ Política padrão: DENY
- [ ] ✅ SSH permitido

### 05 - Kernel Hardening
- [ ] Executar script: `sudo bash scripts/05-kernel-hardening.sh`
- [ ] Verificar sysctl: `sysctl kernel.randomize_va_space`
- [ ] Listar todas: `sysctl -a | grep -E "aslr|randomize"`
- [ ] Arquivo: `/etc/sysctl.d/99-hardening.conf`
- [ ] ✅ ASLR ativado
- [ ] ✅ IP forwarding desabilitado
- [ ] ✅ ICMP redirects protegido

### 06 - File Permissions
- [ ] Executar script: `sudo bash scripts/06-file-permissions.sh`
- [ ] Verificar permissões:
  ```bash
  ls -la /etc/passwd /etc/shadow /etc/sudoers
  ```
- [ ] Todos com permissões restritivas
- [ ] ✅ /etc/shadow: 640
- [ ] ✅ /etc/sudoers: 440
- [ ] ✅ SSH keys: 600/700

### 07 - Audit & Logging
- [ ] Executar script: `sudo bash scripts/07-audit-logging.sh`
- [ ] Verificar auditd: `sudo service auditd status`
- [ ] Ver logs: `sudo tail -f /var/log/audit/audit.log`
- [ ] fail2ban: `sudo systemctl status fail2ban`
- [ ] Logs fail2ban: `tail -f /var/log/fail2ban.log`
- [ ] ✅ auditd ativo
- [ ] ✅ fail2ban rodando
- [ ] ✅ Logs configurados

### 08 - Network Hardening
- [ ] Executar script: `sudo bash scripts/08-network-hardening.sh`
- [ ] Verificar IPv6: `cat /etc/sysctl.d/99-hardening-network.conf`
- [ ] TCP Wrappers: `cat /etc/hosts.allow`
- [ ] Negar por padrão: `cat /etc/hosts.deny`
- [ ] ✅ Anti-spoofing ativo
- [ ] ✅ SYN flood protection
- [ ] ✅ Serviços desnecessários desabilitados

### 09 - AppArmor (MAC)
- [ ] Executar script: `sudo bash scripts/09-apparmor.sh`
- [ ] Status: `sudo aa-status`
- [ ] Profiles em enforce: `sudo aa-status | grep enforce`
- [ ] Ver violações: `sudo grep -i apparmor /var/log/audit.log`
- [ ] ✅ AppArmor habilitado
- [ ] ✅ Profiles em enforce mode

### 10 - Password Policy
- [ ] Executar script: `sudo bash scripts/10-password-policy.sh`
- [ ] Testar policy: `sudo passwd root` (deve forçar 14+ chars)
- [ ] Ver config: `cat /etc/security/pwquality.conf`
- [ ] Ver chage: `chage -l $USER`
- [ ] ✅ Comprimento mínimo: 14 chars
- [ ] ✅ Requer: MAIÚS, minús, dígito, caractere especial
- [ ] ✅ faillock ativo

---

## Fase 3: Validação & Teste

### Segurança Básica
- [ ] SSH funciona com keys apenas
- [ ] Firewall está bloqueando (teste com port scan)
- [ ] Logs estão sendo escritos
- [ ] auditd está capturando eventos
- [ ] Aplicações principais ainda funcionam

### Teste de Conectividade
```bash
# SSH
ssh -v user@localhost

# Firewall
sudo ufw status verbose

# Network
netstat -tuln | grep LISTEN

# Kernel
uname -a
```

### Teste de Segurança
```bash
# Falha de autenticação
ssh user@localhost  # Deve falhar (sem key)

# fail2ban
sudo fail2ban-client status sshd

# AppArmor
sudo aa-status

# Audit
sudo auditctl -l

# Sysctl
sysctl kernel.randomize_va_space
```

### Logs
- [ ] `/var/log/auth.log` - Tentativas de login
- [ ] `/var/log/fail2ban.log` - Blocklist
- [ ] `/var/log/audit/audit.log` - Eventos auditados
- [ ] `/var/log/syslog` - Sistema geral

---

## Fase 4: Pós-Hardening

### 🔄 Reboot & Verificação
- [ ] Fazer reboot: `sudo reboot`
- [ ] Verificar que tudo ainda funciona
- [ ] SSH acesso restaurado
- [ ] Aplicações funcionando

### 📊 Monitoramento Contínuo
- [ ] Monitorar logs regularmente: `tail -f /var/log/auth.log`
- [ ] Revisar alertas fail2ban
- [ ] Atualizar sistema regularmente
- [ ] Revisar políticas de acesso

### 🔐 Segurança Adicional (Opcional)

#### Backups Regulares
```bash
# Backup de configs importantes
sudo tar -czf /root/backups/system-configs-$(date +%Y%m%d).tar.gz \
    /etc/ssh \
    /etc/sudoers.d \
    /etc/security \
    /etc/sysctl.d
```

#### Monitoramento AIDE
```bash
sudo apt-get install aide aide-common
sudo aideinit
```

#### 2FA com TOTP
```bash
sudo apt-get install libpam-google-authenticator
# Configurar por usuário
google-authenticator
```

#### Intrusion Detection (OSSEC)
```bash
sudo apt-get install ossec-hids
```

---

## 📋 Resposta Rápida a Incidentes

### Se bloquear SSH acesso
1. Conectar via console/IPMI
2. Verificar `/etc/ssh/sshd_config`
3. Restaurar backup: `sudo cp /etc/ssh/sshd_config.backup.* /etc/ssh/sshd_config`
4. Restart SSH: `sudo systemctl restart ssh`

### Se esquecer password
1. Usar chave SSH (configurada)
2. Ou usar `sudo -i` (se em sudoers)
3. Ou usar live boot para resetar

### Se UFW bloquear tráfego crítico
```bash
sudo ufw disable
# Revisar rules
sudo ufw status numbered
# Reaplicar as corretas
sudo ufw enable
```

---

## ✅ Certificado de Hardening

Se completou todos os 10 scripts E todos os testes:

```
╔════════════════════════════════════════════════════════════╗
║  Ubuntu Hardening Certificate of Completion               ║
║                                                            ║
║  System: ________________________________                  ║
║  Date:   ________________________________                  ║
║  Admin:  ________________________________                  ║
║                                                            ║
║  ✓ 01 - System Updates                                    ║
║  ✓ 02 - User Management                                   ║
║  ✓ 03 - SSH Hardening                                     ║
║  ✓ 04 - Firewall                                          ║
║  ✓ 05 - Kernel Hardening                                  ║
║  ✓ 06 - File Permissions                                  ║
║  ✓ 07 - Audit & Logging                                   ║
║  ✓ 08 - Network Hardening                                 ║
║  ✓ 09 - AppArmor                                          ║
║  ✓ 10 - Password Policy                                   ║
║                                                            ║
║  Security Posture: CIS Ubuntu Benchmark Aligned           ║
║  Risk Level: LOW                                          ║
╚════════════════════════════════════════════════════════════╝
```

---

## 📚 Referências

- [CIS Ubuntu Linux Benchmark](https://www.cisecurity.org/benchmark/ubuntu_linux)
- [Ubuntu Security Documentation](https://ubuntu.com/security)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
- [SANS Security Essentials](https://www.sans.org/white-papers/introduction-cybersecurity-2021/)

---

**Última atualização**: 2026-03-23
**Mantido por**: rafaelfariasbsb
