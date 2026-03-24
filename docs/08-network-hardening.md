# Network Hardening

## 📋 O que faz

Protege contra ataques de rede: spoofing, ICMP redirects, SYN floods, etc.

---

## 🛡️ Proteções Aplicadas

### Anti-Spoofing
```
net.ipv4.conf.all.rp_filter = 1  # Reverse path filtering
net.ipv4.conf.all.log_martians = 1  # Log suspicious packets
```

### ICMP Protection
```
net.ipv4.icmp_echo_ignore_broadcasts = 1  # Ignore broadcast pings
net.ipv4.conf.all.accept_redirects = 0    # Ignore redirects
net.ipv4.conf.all.send_redirects = 0      # Não enviar redirects
```

### SYN Flood Protection
```
net.ipv4.tcp_syncookies = 1  # SYN cookies
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
```

### TCP Hardening
```
net.ipv4.tcp_rfc1337 = 1  # RFC 1337 compliance
net.ipv4.tcp_timestamps = 0  # Desabilitar timestamps
```

---

## 🌐 IPv6 (Opcional)

Se não usa IPv6, desabilitar:

```bash
# Editar /etc/sysctl.d/99-hardening-network.conf
# Descomentar:
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1

# Aplicar
sudo sysctl -p /etc/sysctl.d/99-hardening-network.conf
```

---

## 🔥 TCP Wrappers

Controle de acesso em `/etc/hosts.allow` e `/etc/hosts.deny`:

```bash
# /etc/hosts.allow - permitir
sshd: ALL
ALL: localhost

# /etc/hosts.deny - negar por padrão
ALL: ALL
```

---

## 🔍 Verificar

```bash
# Ver configurações aplicadas
sysctl -a | grep -E "rp_filter|syncookies|icmp"

# Ver TCP wrappers
cat /etc/hosts.allow
cat /etc/hosts.deny

# Ver conexões ativas
netstat -tuln | grep LISTEN
ss -tuln | grep LISTEN
```

---

## 🧪 Testes

```bash
# Ping teste (se ICMP not bloqueado)
ping -c 1 localhost

# SYN flood simulation (cuidado!)
# sudo hping3 -S --flood -p 22 127.0.0.1

# Ver rp_filter funcionando
sysctl net.ipv4.conf.all.rp_filter
```

---

## ✅ Checklist

- [ ] rp_filter = 1: `sysctl net.ipv4.conf.all.rp_filter`
- [ ] syncookies = 1: `sysctl net.ipv4.tcp_syncookies`
- [ ] TCP wrappers configurados
- [ ] Nenhuma porta desnecessária aberta
