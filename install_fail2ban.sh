#!/bin/bash

set -e

echo "====================================="
echo "Fail2ban 一键安装 + 配置脚本"
echo "====================================="

echo "[1/5] 更新系统软件源..."
sudo apt update -y

echo "[2/5] 安装 fail2ban..."
sudo apt install fail2ban -y

echo "[3/5] 写入配置 /etc/fail2ban/jail.local ..."

sudo tee /etc/fail2ban/jail.local >/dev/null <<'EOF'
[DEFAULT]
bantime = 15d
findtime = 24h
maxretry = 5

[sshd]
enabled = true
backend = systemd
EOF

echo "[4/5] 重启 fail2ban 服务..."
sudo systemctl restart fail2ban
sudo systemctl enable fail2ban >/dev/null 2>&1

echo "[5/5] 读取当前生效配置..."

BAN_TIME=$(sudo fail2ban-client get sshd bantime)
FIND_TIME=$(sudo fail2ban-client get sshd findtime)
MAX_RETRY=$(sudo fail2ban-client get sshd maxretry)

echo "====================================="
echo "Fail2ban 当前已生效策略如下："
echo "-------------------------------------"
echo "bantime   = $BAN_TIME"
echo "findtime  = $FIND_TIME"
echo "maxretry  = $MAX_RETRY"
echo "-------------------------------------"
echo "当前策略：SSH 防护已启用（暴力破解防护）"
echo "状态：已生效 ✅"
echo "====================================="
