# System Updates & Patch Management

## 📋 O que faz

Este script configura atualização automática do sistema Ubuntu e gerenciamento de patches de segurança.

### Checklist do Script

- ✅ Instala `unattended-upgrades` e ferramentas relacionadas
- ✅ Configura automatic updates para security patches
- ✅ Habilita periodic updates
- ✅ Remove pacotes não utilizados
- ✅ Faz backup de configs originais

---

## 🔍 Detalhes

### 1. O que é unattended-upgrades?

`unattended-upgrades` é um daemon que:
- Verifica atualizações automaticamente
- Instala patches de segurança sem intervenção
- Pode fazer reboot automático (configurável)
- Envia logs para o administrador

### 2. Configurações Aplicadas

#### `/etc/apt/apt.conf.d/50unattended-upgrades`
```bash
APT::Periodic::Update-Package-Lists "1";    # Atualizar diariamente
APT::Periodic::Download-Upgradeable-Packages "1";  # Baixar updates
APT::Periodic::Unattended-Upgrade "1";     # Instalar updates
APT::Periodic::AutocleanInterval "7";      # Limpar cache
```

#### `/etc/apt/apt.conf.d/10periodic`
```bash
# Configuração de periodic updates
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
```

---

## 📊 Por que é importante?

| Riscos | Mitigação |
|--------|-----------|
| **Vulnerabilidades conhecidas** | Patches automáticos |
| **Exploração rápida** | Updates rápidos e sem delay manual |
| **Downtime manual** | Agendamento automático |
| **Depreciação de segurança** | Stays current com CIS Benchmark |

---

## ⚙️ Como funciona

### Timeline de Atualização

```
Dia 1:   apt-get update (baixa lista de pacotes)
Dia 1:   apt-get upgrade (baixa security patches)
Dia 1 23:00: unattended-upgrade (instala automaticamente)
Dia 8:   apt-get autoclean (limpa cache)
```

### Logs

Todas as ações são loggadas em:
```bash
/var/log/unattended-upgrades/unattended-upgrades.log
```

### Email de Notificação

Notificações são enviadas para `root@localhost`:
```bash
# Verificar mail
mail
# Ou configurar encaminhamento de mail
```

---

## 🚨 Pontos Críticos

### ⚠️ Reboot Automático

Por padrão, este script **NÃO faz reboot automático**:
```bash
Unattended-Upgrade::Automatic-Reboot "false";
```

**Por que?** Porque reboot não planejado pode derrubar aplicações críticas.

**Para habilitar reboot automático:**
```bash
sudo sed -i 's/Unattended-Upgrade::Automatic-Reboot "false"/Unattended-Upgrade::Automatic-Reboot "true"/' /etc/apt/apt.conf.d/50unattended-upgrades
```

### 🔔 Monitorar Updates

```bash
# Ver próximas atualizações
apt list --upgradable

# Ver histórico
cat /var/log/unattended-upgrades/unattended-upgrades.log

# Verificar se daemon está rodando
systemctl status unattended-upgrades

# Forçar execução imediata (para teste)
/usr/bin/unattended-upgrade -d
```

---

## 🔄 Alternativas & Customização

### Opção 1: apt-listchanges (Para revisar antes de instalar)

```bash
apt-get install apt-listchanges
# Mostra changelog dos pacotes antes de instalar
```

### Opção 2: Desabilitar Completamente

```bash
sudo systemctl disable unattended-upgrades
sudo systemctl stop unattended-upgrades
```

### Opção 3: Apenas Segurança Crítica

Editar `/etc/apt/apt.conf.d/50unattended-upgrades`:
```bash
Unattended-Upgrade::Package-Blacklist {
    "linux-*";      # Não atualizar kernel
    "python3-*";    # Não atualizar python
};
```

---

## 🧪 Teste Rápido

```bash
# Simular uma run
sudo unattended-upgrade --dry-run

# Forçar execution em debug
sudo unattended-upgrade -d

# Ver timer do daemon
sudo systemctl list-timers unattended-upgrades
```

---

## 📝 Referências

- [Ubuntu Unattended Upgrades](https://wiki.debian.org/UnattendedUpgrades)
- [CIS Ubuntu Benchmark - 1.2.1 Ensure auto updates installed](https://www.cisecurity.org/benchmark/ubuntu_linux)

---

## ✅ Checklist Pós-Script

- [ ] Verificar `/var/log/unattended-upgrades/unattended-upgrades.log`
- [ ] Confirmar daemon está rodando: `systemctl status unattended-upgrades`
- [ ] Simular run: `sudo unattended-upgrade --dry-run`
- [ ] Configurar notificações (opcional)
- [ ] Testar com `apt list --upgradable`
