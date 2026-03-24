# Password Policy & PAM Hardening

## 📋 O que faz

Configura política de senhas robusta via PAM (libpam-pwquality) e aging.

---

## 📏 Requisitos de Senha

| Requisito | Valor | Motivo |
|-----------|-------|--------|
| Comprimento | 14+ chars | Contra brute force |
| MAIÚSCULAS | ≥1 | Complexidade |
| Minúsculas | ≥1 | Complexidade |
| Dígitos | ≥1 | Complexidade |
| Caracteres Especiais | ≥1 | Complexidade |
| Repetição | Max 3 iguais | Evita padrões |

---

## ⏰ Password Aging

| Parâmetro | Valor | Motivo |
|-----------|-------|--------|
| Max Age | 90 dias | Força renovação |
| Min Age | 1 dia | Evita reuso imediato |
| Warning | 14 dias | Aviso antes de expiração |
| Inactive | 30 dias | Lock após expiração |

---

## 🔐 Proteção contra Brute Force

### faillock (Lockout)

```bash
# Configuração
cat /etc/pam.d/common-auth | grep faillock

# 5 tentativas falhadas = 900 segundos (15 min) de lockout

# Verificar lockouts
sudo faillock --user <username>

# Resetar lockout
sudo faillock --user <username> --reset
```

### Password Remember

Não reusar últimas 5 senhas:
```bash
# Configurado em pam_unix.so
# remember=5
```

---

## 🧪 Teste de Password Policy

```bash
# Criar usuário teste
sudo useradd testuser

# Tentar senha fraca (deve falhar)
sudo passwd testuser
# Enter "123"  -> Rejected (muito curta)
# Enter "abc"  -> Rejected (sem números)
# Enter "Abc123!@#" -> OK

# Ver aging
chage -l testuser

# Forçar expiração
sudo chage -M 90 -m 1 -W 14 testuser

# Ver lockout
faillock --user testuser
```

---

## 🔄 Aplicar a Usuários Existentes

```bash
# Aplicar aging a todos os usuários
for user in $(awk -F: '$3 >= 1000 {print $1}' /etc/passwd); do
    sudo chage -M 90 -m 1 -W 14 -I 30 "$user"
done

# Verificar
chage -l <username>
```

---

## 📝 Customizar Policy

### Alterar Comprimento Mínimo

```bash
sudo nano /etc/security/pwquality.conf
# Alterar "minlen = 14" para valor desejado
```

### Desabilitar Requirement Específico

```bash
# Exemplo: permitir sem caracteres especiais
# Editar /etc/security/pwquality.conf
# ocredit = -1  ->  ocredit = 0
```

---

## ⚠️ Erros Comuns

### "Password quality check failed"

```bash
# Senha não atende requisitos
# Conferir:
cat /etc/security/pwquality.conf

# Testar senha
pwmake 128  # Gera senha forte aleatória
```

### Usuário Locked Out

```bash
# Desbloquear
sudo faillock --user <username> --reset

# Ou via PAM
sudo pam-auth-update
```

---

## 📊 Monitorar

```bash
# Ver última mudança de senha
chage -l <username>

# Ver lockouts ativos
sudo faillock

# Ver tentativas falhadas em logs
grep "Failed password" /var/log/auth.log | tail -10
```

---

## ✅ Checklist

- [ ] Testar senha fraca (deve ser rejeitada)
- [ ] Testar senha forte (deve ser aceita)
- [ ] `chage -l <user>` mostra aging configurado
- [ ] faillock bloqueando após 5 falhas
- [ ] Nenhum usuário com senha vazia
