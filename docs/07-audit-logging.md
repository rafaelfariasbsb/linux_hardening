# Audit & Logging Configuration

## 📋 O que faz

Configura auditd, fail2ban e log rotation com foco em forensics e monitoramento.

---

## 🎯 Componentes

### auditd (Kernel Audit Daemon)
Captura eventos a nível de kernel:

```bash
# Status
sudo service auditd status

# Ver rules
sudo auditctl -l

# Logs
sudo tail -f /var/log/audit/audit.log
```

**Eventos Capturados:**
- Mudanças em arquivos críticos (/etc/passwd, /etc/shadow, /etc/sudoers)
- Chamadas de sistema (execve, connect, chmod)
- Login/logout
- Execução de sudo

### fail2ban (Intrusion Prevention)
Bloqueia IPs após múltiplas tentativas falhadas:

```bash
# Status
sudo fail2ban-client status sshd

# Ver IPs bloqueados
sudo fail2ban-client status sshd | grep "Banned IP"

# Desbloquear IP
sudo fail2ban-client set sshd unbanip <IP>

# Logs
tail -f /var/log/fail2ban.log
```

### rsyslog (Centralized Logging)
Coleta logs de múltiplas fontes:

```bash
# Status
sudo systemctl status rsyslog

# Ver logs
tail -f /var/log/syslog
tail -f /var/log/auth.log
```

---

## 📊 Logs Principais

| Arquivo | Conteúdo |
|---------|----------|
| `/var/log/audit/audit.log` | Auditd events |
| `/var/log/auth.log` | Authentication attempts |
| `/var/log/fail2ban.log` | fail2ban blocklist |
| `/var/log/syslog` | Sistema geral |
| `/var/log/sudo_commands/*` | Comandos sudo |

---

## 🔄 Log Rotation

Configurado em `/etc/logrotate.d/hardening`:
- Rotação diária
- Mantém 30 dias
- Compressão automática

```bash
# Forçar rotação agora
sudo logrotate -f /etc/logrotate.conf

# Ver próximas rotações
sudo logrotate -d /etc/logrotate.conf
```

---

## 🧪 Testes

```bash
# Gerar evento audit
sudo touch /etc/test-file
sudo auditctl -w /etc/test-file -p wa -k test

# Ver no log
sudo grep test-file /var/log/audit/audit.log

# Testar fail2ban (5 SSH fails)
for i in {1..5}; do ssh user@localhost; done

# Ver bloqueio
sudo fail2ban-client status sshd
```

---

## ✅ Checklist

- [ ] auditd rodando: `sudo service auditd status`
- [ ] Logs sendo criados: `ls -la /var/log/audit/`
- [ ] fail2ban ativo: `sudo systemctl status fail2ban`
- [ ] Bloqueios funcionando após 5 fails
- [ ] Log rotation configurado
