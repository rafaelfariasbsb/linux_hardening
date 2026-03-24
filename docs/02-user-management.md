# User Management & Sudo Configuration

## 📋 O que faz

Configura políticas de usuários, restringe contas de sistema e securiza acesso sudo.

---

## 🔍 Detalhes

### Bloqueio de Contas de Sistema

Contas como `bin`, `sys`, `daemon` são configuradas com shell `/usr/sbin/nologin`:

```bash
# Verificar
cat /etc/passwd | grep nologin
```

**Por quê?** Contas de sistema não devem ter shell interativo.

---

### Configurações em `/etc/login.defs`

| Parâmetro | Valor | Motivo |
|-----------|-------|--------|
| `PASS_MAX_DAYS` | 90 | Expiração de senha |
| `PASS_MIN_DAYS` | 0 | Não reusar senha antes de 1 dia |
| `PASS_WARN_AGE` | 14 | Aviso 14 dias antes de expiração |
| `PASS_MIN_LEN` | 14 | Comprimento mínimo (reforçado por PAM) |
| `UMASK` | 0077 | Apenas owner pode ler novos arquivos |

---

### Sudo Security

#### Password Requirement
Configurado em `/etc/sudoers.d/hardening`:
- ✅ Requer password a cada 15 minutos (timestamp_timeout)
- ✅ Todos comandos requerem autenticação (sem NOPASSWD)
- ✅ Todos comandos são logados

#### Logging
```bash
# Ver logs
ls -la /var/log/sudo_commands/

# Habilitar se não estiver logando
sudo visudo
# Adicionar: Defaults log_input, log_output
```

---

### Session Timeout

Timeout de 10 minutos de inatividade:
```bash
# Configurado em /etc/profile.d/harden-timeout.sh
readonly TMOUT=600

# Verificar
echo $TMOUT
```

---

## 🧪 Testes

```bash
# Ver políticas de password
sudo cat /etc/login.defs | grep PASS_

# Ver configurações sudo
sudo visudo -c

# Ver users sem shell
grep nologin /etc/passwd

# Testar timeout (aguarde 10 min de inatividade)
```

---

## 📝 Customizações

### Alterar Timeout de Sessão

```bash
# Para 5 minutos
sudo sed -i 's/readonly TMOUT=600/readonly TMOUT=300/' /etc/profile.d/harden-timeout.sh
```

### Permitir Sudo sem Password (⚠️ Perigoso!)

```bash
# NUNCA faça isto em produção!
# Mas se precisar, editar /etc/sudoers.d/hardening:
# Defaults !authenticate
```

---

## ✅ Checklist

- [ ] `cat /etc/passwd | grep nologin` - contas de sistema bloqueadas
- [ ] `sudo visudo -c` - sintaxe sudoers OK
- [ ] `grep TMOUT /etc/profile.d/harden-timeout.sh` - timeout configurado
- [ ] `sudo -l` - políticas visíveis
