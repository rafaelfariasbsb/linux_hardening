# SSH Hardening

## 📋 O que faz

Harden completo do SSH daemon com key-only auth, root login desabilitado e fail2ban.

---

## 🔑 Configurações Principais

### Authentication
- ✅ Key-based only (PasswordAuthentication = no)
- ✅ Root login desabilitado
- ✅ Empty passwords não permitidos
- ✅ PAM hardening ativo

### Algoritmos
- ✅ Ciphers: ChaCha20-Poly1305, AES-GCM
- ✅ Key Exchange: Curve25519, Diffie-Hellman-Group16+
- ✅ MAC: HMAC-SHA2-512-EtM

### Features Desabilitadas
- ❌ X11 Forwarding
- ❌ Port Forwarding
- ❌ Gateway Ports
- ❌ Agent Forwarding
- ❌ Sudo sem password

---

## ⚠️ CRÍTICO

### Antes de Executar

```bash
# 1. Gerar SSH key (se ainda não tem)
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519

# 2. Adicionar ao servidor
ssh-copy-id -i ~/.ssh/id_ed25519 user@server

# 3. TESTAR acesso ANTES do script
ssh user@server "echo teste"
```

### Depois de Executar

```bash
# NÃO FECHE A CONEXÃO SSH!
# Em outro terminal:
ssh -v user@localhost
# Deve conectar com key-only
```

Se bloquear SSH:
```bash
# Via console/IPMI
sudo cp /etc/ssh/sshd_config.backup.* /etc/ssh/sshd_config
sudo systemctl restart ssh
```

---

## fail2ban

Bloqueia IPs após 5 falhas em 600s (10 min):

```bash
# Ver status
sudo fail2ban-client status sshd

# Ver IPs bloqueados
sudo fail2ban-client set sshd unbanip <IP>  # Desbloquear

# Logs
tail -f /var/log/fail2ban.log
```

---

## 🧪 Testes

```bash
# Sintaxe
sudo sshd -t

# Conectar com key
ssh -i ~/.ssh/id_ed25519 user@server

# Tentar password (deve falhar)
ssh user@server  # Falha esperada

# Ver algoritmos negociados
ssh -v user@server 2>&1 | grep -E "cipher|MAC|kex"
```

---

## Portas Custom (Opcional)

Para usar porta diferente de 22:

```bash
# Editar /etc/ssh/sshd_config
sudo sed -i 's/^Port 22/Port 2222/' /etc/ssh/sshd_config
sudo systemctl restart ssh

# UFW também precisa atualizar
sudo ufw delete allow 22/tcp
sudo ufw allow 2222/tcp
```

---

## ✅ Checklist

- [ ] SSH keys geradas
- [ ] Acesso funciona com keys
- [ ] Teste fail2ban bloqueando
- [ ] Logs em /var/log/auth.log
- [ ] Ciphers modernos ativados
