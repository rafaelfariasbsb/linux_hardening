# Linux Hardening - Ubuntu Security Guide

Repositório com scripts, configs e documentação para hardening completo de sistemas Ubuntu.

## 📋 Sobre

Este projeto fornece uma estrutura sistemática e **auditável** para hardening de Ubuntu focando em:
- **Segurança do kernel** (ASLR, exec-shield, kernel parameters)
- **SSH hardening** (desabilitar root login, password auth, etc)
- **Firewall** (ufw com política padrão deny)
- **Auditoria e logging** (auditd, fail2ban)
- **Hardening de rede** (IPv6, ICMP redirects, etc)
- **Política de senhas** (PAM, pwquality, aging)
- **AppArmor** (mandatory access control)
- **Permissões de arquivos** (sudoers, cron, passwd)

## 🚀 Quick Start

```bash
git clone git@github.com:rafaelfariasbsb/linux_hardening.git
cd linux_hardening

# Revisar documentação antes de rodar
cat docs/CHECKLIST.md

# Rodar um script específico
sudo bash scripts/03-ssh-hardening.sh

# Ou rodar todos (cuidado!)
sudo bash scripts/run_all.sh
```

## 📁 Estrutura

```
scripts/          # Scripts de hardening (um por tópico)
docs/             # Documentação detalhada de cada script
configs/          # Arquivos de configuração de exemplo
README.md         # Este arquivo
```

## 🔧 Scripts Disponíveis

| # | Nome | Descrição |
|---|------|-----------|
| **01** | system-updates | Atualiza sistema e configura automatic updates |
| **02** | user-management | Gerencia usuários e privilégios sudo |
| **03** | ssh-hardening | Harden do SSH daemon |
| **04** | firewall | Configuração ufw (padrão DENY) |
| **05** | kernel-hardening | Kernel parameters via sysctl |
| **06** | file-permissions | Permissões restritivas para arquivos sensíveis |
| **07** | audit-logging | Auditd + fail2ban + log rotation |
| **08** | network-hardening | Desabilita IPv6, protege contra redirects |
| **09** | apparmor | AppArmor + enforcing profiles |
| **10** | password-policy | PAM pwquality + aging |

## 📖 Documentação

Cada script tem documentação detalhada em `docs/`:

- `docs/01-system-updates.md` - Por que, como e alternativas
- `docs/02-user-management.md` - Segurança de usuários e sudo
- ... e assim por diante

**Leia a documentação antes de executar!**

Também confira:
- `docs/CHECKLIST.md` - Checklist de hardening completo

## ⚠️ Importante

- **Teste em VM primeiro** - Alguns settings podem bloquear acesso
- **Faça backup** - Scripts fazem backup automático em `/root/backups/`
- **SSH está configurado** - Assegure que SSH esteja funcionando antes de desabilitar password auth
- **Execute como root** - Use `sudo bash scripts/xxx.sh`

## 🛡️ Filosofia

Este projeto segue:
- **CIS Ubuntu Benchmark** - Padrões da Center for Internet Security
- **Idempotência** - Scripts podem rodar múltiplas vezes com segurança
- **Auditabilidade** - Todos os changes são loggados
- **Backup** - Configs originais sempre preservados

## 📝 Workflow Sugerido

1. Ler `docs/CHECKLIST.md`
2. Executar scripts **na ordem numérica** (01, 02, 03...)
3. Testar cada um antes de passar para o próximo
4. Manter backups regularmente

## 🔍 Verificação

Verificar que scripts estão bem-formados:

```bash
for script in scripts/*.sh; do
  bash -n "$script" && echo "✓ $script"
done
```

## 📄 Licença

Este projeto é fornecido "como está" para fins educacionais e de segurança defensiva.

---

**Mantido por:** rafaelfariasbsb
**Última atualização:** 2026-03-23
