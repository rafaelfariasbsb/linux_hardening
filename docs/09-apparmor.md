# AppArmor - Mandatory Access Control (MAC)

## 📋 O que faz

Configura AppArmor para implementar Mandatory Access Control (MAC) em nível de aplicação.

---

## 🔐 O que é AppArmor?

AppArmor é um sistema de segurança que:
- Define o que cada aplicação pode fazer
- Limita acesso a arquivos e redes
- Funciona em nível de profile
- Mais simples que SELinux

---

## 📋 Modos

| Modo | Comportamento | Logs |
|------|---------------|------|
| **Enforce** | Bloqueia ações violando policy | Sim (violações) |
| **Complain** | Permite mas loga violações | Sim (para auditoria) |
| **Disabled** | Profile não ativo | Não |

---

## 🧪 Verificar

```bash
# Status geral
sudo aa-status

# Ver profiles em enforce
sudo aa-status | grep enforce

# Ver profiles em complain
sudo aa-status | grep complain

# Ver violações
sudo grep -i apparmor /var/log/audit.log
```

---

## 🔧 Operações Comuns

### Colocar em Enforce

```bash
sudo aa-enforce /etc/apparmor.d/usr.bin.man
```

### Colocar em Complain (Testing)

```bash
sudo aa-complain /etc/apparmor.d/usr.bin.man
```

### Desabilitar Profile

```bash
sudo aa-disable /etc/apparmor.d/usr.bin.man
```

### Recarregar Todos

```bash
sudo systemctl reload apparmor
```

---

## 📝 Criar Custom Profile

```bash
# Generate profile template
sudo aa-autodep /usr/bin/myapp

# Testar em complain mode
sudo aa-complain /etc/apparmor.d/usr.bin.myapp

# Ver violações
sudo tail -f /var/log/audit.log | grep apparmor

# Quando ok, colocar em enforce
sudo aa-enforce /etc/apparmor.d/usr.bin.myapp
```

---

## ⚠️ Troubleshooting

### Aplicação não funciona

```bash
# Colocar profile em complain
sudo aa-complain /etc/apparmor.d/PROFILE

# Testar aplicação
# Ver violações
sudo tail -f /var/log/audit.log

# Ajustar profile
sudo nano /etc/apparmor.d/PROFILE

# Recarregar
sudo apparmor_parser -r /etc/apparmor.d/PROFILE
```

---

## ✅ Checklist

- [ ] AppArmor ativado: `aa-enabled`
- [ ] Profiles carregados: `sudo aa-status`
- [ ] Profiles em enforce mode
- [ ] Nenhuma violação bloqueando aplicações
- [ ] Logs sendo gerados: `tail -f /var/log/audit.log`
