# Kernel Hardening via sysctl

## 📋 O que faz

Aplica hardening de kernel via sysctl para máxima segurança.

---

## 🔒 Configurações Principais

### ASLR (Address Space Layout Randomization)
```
kernel.randomize_va_space = 2  # Sempre ativo
```
Randomiza endereços de memória contra buffer overflow attacks.

### DEP/NX (Data Execution Prevention)
Normalmente habilitado por padrão em x86_64.

### Memory Protection
- `kernel.unprivileged_userns_clone = 0` - Desabilita user namespaces
- `kernel.unprivileged_bpf_disabled = 1` - BPF apenas para root

### Network Hardening
- `net.ipv4.ip_forward = 0` - Desabilita roteamento
- `net.ipv4.conf.all.rp_filter = 1` - Anti-spoofing
- `net.ipv4.icmp_echo_ignore_broadcasts = 1` - ICMP broadcasts

### TCP Hardening
- `net.ipv4.tcp_syncookies = 1` - SYN flood protection
- `net.ipv4.tcp_timestamps = 0` - Desabilita timestamps (quebra alguns loads balancers)

---

## 🧪 Verificar

```bash
# Verificar ASLR
sysctl kernel.randomize_va_space

# Ver todas configurações
cat /etc/sysctl.d/99-hardening.conf

# Verificar valores aplicados
sysctl -p /etc/sysctl.d/99-hardening.conf
```

---

## ⚠️ Possíveis Issues

### TCP Timestamps = 0

Pode quebrar alguns balanceadores de carga e redes IPv6.

**Solução**: Deixar em 1 se tiver problemas:
```bash
sudo sysctl -w net.ipv4.tcp_timestamps=1
sudo sh -c 'echo "net.ipv4.tcp_timestamps=1" >> /etc/sysctl.d/99-hardening.conf'
```

### IP Forwarding

Se usar container/VM, pode precisar:
```bash
sudo sysctl -w net.ipv4.ip_forward=1
```

---

## ✅ Checklist

- [ ] `sysctl kernel.randomize_va_space` = 2
- [ ] `sysctl net.ipv4.ip_forward` = 0
- [ ] `sysctl net.ipv4.tcp_syncookies` = 1
- [ ] Aplicações funcionam normalmente
