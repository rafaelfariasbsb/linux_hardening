# File Permissions Hardening

## 📋 O que faz

Restringe permissões em arquivos sensíveis do sistema.

---

## 🔐 Permissões Aplicadas

| Arquivo | Permissão | Owner:Group | Motivo |
|---------|-----------|-------------|--------|
| `/etc/passwd` | 644 | root:root | Leitura pública, escrita root |
| `/etc/shadow` | 640 | root:shadow | Apenas root/shadow |
| `/etc/sudoers` | 440 | root:root | Apenas leitura root |
| `/etc/crontab` | 600 | root:root | Apenas root |
| `/var/spool/cron` | 700 | root:root | Apenas root |
| `~/.ssh` | 700 | user:user | Apenas owner |
| `~/.ssh/authorized_keys` | 600 | user:user | Apenas owner |

---

## 🔍 Verificar

```bash
# Listar permissões críticas
ls -la /etc/passwd /etc/shadow /etc/sudoers

# Verificar suid/sgid desnecessários
sudo find / -perm /4000 2>/dev/null | head -20

# Verificar sticky bit em /tmp
ls -ld /tmp
```

---

## ⚠️ Erros Comuns

### /etc/shadow não é legível
```bash
# Verificar permissões
ls -la /etc/shadow
# Deve ser: -rw-r----- (640)

# Se quebrou:
sudo chmod 640 /etc/shadow
sudo chown root:shadow /etc/shadow
```

### Sudo não funciona
```bash
# Verificar
sudo visudo -c

# Permissões:
ls -la /etc/sudoers
# Deve ser: -r--r----- (440)

# Resetar
sudo chmod 440 /etc/sudoers
```

---

## 🧪 Teste

```bash
# Tentar ler /etc/shadow como usuário normal (deve falhar)
cat /etc/shadow

# Tentar escrever em /etc/passwd como normal (deve falhar)
echo "teste" >> /etc/passwd

# SSH keys funcionar
ssh -i ~/.ssh/id_ed25519 user@host
```

---

## ✅ Checklist

- [ ] `ls -la /etc/shadow` = 640
- [ ] `ls -la /etc/sudoers` = 440
- [ ] Usuário normal não consegue ler shadow
- [ ] SSH keys têm permissão 600
