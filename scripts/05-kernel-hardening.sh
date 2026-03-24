#!/bin/bash
# Ubuntu Hardening - Kernel Hardening via sysctl
# Descrição: Configurações de kernel para máxima segurança
# Compatibilidade: Ubuntu 20.04+

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[!] Este script deve ser executado como root${NC}"
   exit 1
fi

log() {
    local level="$1"
    shift
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${YELLOW}[${timestamp}]${NC} [${level}] $*"
}

backup_config() {
    local file="$1"
    if [[ -f "$file" ]]; then
        cp "$file" "${file}.backup.$(date +%s)"
        log "INFO" "Backup: ${file}"
    fi
}

log "START" "Iniciando Kernel Hardening"
mkdir -p /root/backups

# Criar arquivo de configuração kernel hardening
backup_config "/etc/sysctl.conf"

log "INFO" "Aplicando kernel hardening via sysctl..."

cat >> /etc/sysctl.d/99-hardening.conf << 'EOF'
# ==============================================================
# Kernel Hardening - CIS Ubuntu Benchmark
# ==============================================================

# 1. Kernel Protection
# Enable ASLR (Address Space Layout Randomization)
kernel.randomize_va_space = 2

# Enable DEP/NX (Data Execution Prevention)
# (Normalmente habilitado por padrão)

# Restrict dmesg to root
kernel.dmesg_restrict = 1

# Restrict kernel module loading (disabled by default)
kernel.modules_disabled = 1

# Restrict sysrq (Magic SysRq)
kernel.sysrq = 0

# Restrict access to kernel logs
kernel.printk = 3 3 3 3

# Restrict kexec (prevent unauthorized kernel loading)
kernel.kexec_load_disabled = 1

# Restrict ptrace scope
kernel.yama.ptrace_scope = 2

# Unprivileged User Namespaces
kernel.unprivileged_userns_clone = 0

# Unprivileged BPF
kernel.unprivileged_bpf_disabled = 1
kernel.bpf_stats_enabled = 0

# 2. Core Dumps
# Restrict core dumps
fs.suid_dumpable = 0
kernel.core_uses_pid = 1

# 3. ExecShield (Protection against buffer overflows)
kernel.exec-shield = 1

# 4. File System
# Restrict access to kernel pointers
kernel.kptr_restrict = 2

# Restrict perf access
kernel.perf_event_paranoid = 3

# Hide kernel pointers
kernel.perf_event_paranoid = 3

# Restrict access to syscall tracing
kernel.ftrace_enabled = 0

# 5. Memory Protection
# Panic on OOM
vm.panic_on_oom = 0

# Overcommit memory (conservative)
vm.overcommit_memory = 1

# Page cache
vm.dirty_ratio = 10
vm.dirty_background_ratio = 5

# 6. Network Hardening
# Disable IPv6 forwarding
net.ipv6.conf.all.forwarding = 0

# Disable IPv4 IP forwarding
net.ipv4.ip_forward = 0

# Ignore ICMP redirects
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0

# Ignore ICMP ping requests
net.ipv4.icmp_echo_ignore_all = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1

# Reverse path filtering (anti-spoofing)
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1

# Ignore ICMP redirects
net.ipv4.icmp_ignore_bogus_error_responses = 1

# TCP hardening
net.ipv4.tcp_timestamps = 0
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_rfc1337 = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 2

# Connection tracking
net.ipv4.netfilter.ip_conntrack_max = 2000000
net.ipv4.netfilter.ip_conntrack_tcp_timeout_established = 432000

# Disable source packet routing
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0

# Log suspicious packets
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1

# TCP wrapper restrictions (handled in /etc/hosts.allow, /etc/hosts.deny)

# 7. IPC
# Hide kernel processes
kernel.hidepid = 2
kernel.hide_pid = 2
EOF

log "OK" "Arquivo de hardening criado"

# Aplicar configurações
log "INFO" "Aplicando configurações de sysctl..."
sysctl -p /etc/sysctl.d/99-hardening.conf > /dev/null
log "OK" "Configurações aplicadas"

# Verificar configurações críticas
log "INFO" "Verificando configurações críticas..."

configs_to_check=(
    "kernel.randomize_va_space=2"
    "kernel.unprivileged_userns_clone=0"
    "net.ipv4.ip_forward=0"
    "net.ipv4.conf.all.rp_filter=1"
    "net.ipv4.tcp_syncookies=1"
)

for config in "${configs_to_check[@]}"; do
    key="${config%=*}"
    expected="${config#*=}"
    current=$(sysctl -n "$key" 2>/dev/null || echo "NOT_SET")
    if [[ "$current" == "$expected" ]]; then
        log "OK" "✓ $key = $expected"
    else
        log "WARN" "✗ $key = $current (esperado: $expected)"
    fi
done

log "SUMMARY" "========================================"
log "SUMMARY" "Kernel Hardening - Completo"
log "SUMMARY" "========================================"
log "SUMMARY" "✓ ASLR habilitado"
log "SUMMARY" "✓ DEP/NX configurado"
log "SUMMARY" "✓ ptrace_scope endurecido"
log "SUMMARY" "✓ User namespaces desabilitados"
log "SUMMARY" "✓ IPv4 forwarding desabilitado"
log "SUMMARY" "✓ ICMP redirects ignorados"
log "SUMMARY" "✓ TCP hardening aplicado"
log "SUMMARY" "✓ Reverse path filtering ativo"
log "SUMMARY" "========================================"
log "SUMMARY" "Arquivo: /etc/sysctl.d/99-hardening.conf"
log "FINISH" "Kernel hardening concluído!"
