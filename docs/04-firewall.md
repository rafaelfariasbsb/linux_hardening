# UFW Firewall Configuration

## 📋 O que faz

Configura UFW (Uncomplicated Firewall) com política padrão DENY.

---

## 🛡️ Política Padrão

- **Incoming**: DENY (nega tudo, exceto explicitamente permitido)
- **Outgoing**: ALLOW (permite saída, customize conforme preciso)
- **Routed**: DENY

---

## 📋 Regras Padrão

| Porta | Protocolo | Status |
|-------|-----------|--------|
| 22 | TCP | ✅ Permitido (SSH) |
| Rate limit | SSH | ✅ 6 conexões/30s |

---

## 🔧 Adicionar Regras

### HTTP/HTTPS

```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw reload
```

### IP Específico

```bash
# Permitir IP específico em porta específica
sudo ufw allow from 192.168.1.100 to any port 3306

# Permitir subnet
sudo ufw allow from 192.168.1.0/24 to any port 5432
```

### Deletar Regras

```bash
# Ver regras numeradas
sudo ufw status numbered

# Deletar regra #3
sudo ufw delete 3
```

---

## 🧪 Testes

```bash
# Status
sudo ufw status verbose

# Teste portas
netstat -tuln | grep LISTEN

# Port scan (de outro PC)
nmap -p 1-65535 <IP>
```

---

## ⚠️ Desabilitar (se necessário)

```bash
sudo ufw disable
# Para reabilitar
sudo ufw enable
```

---

## ✅ Checklist

- [ ] UFW status: active
- [ ] SSH permitido e testado
- [ ] Outgoing não bloqueado
- [ ] Port scan mostra apenas SSH
