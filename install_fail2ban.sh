
#!/bin/bash

set -e

echo "======================================"
echo "   Fail2ban Auto Install (Pro Mode)"
echo "======================================"

# -------------------------------
# 1. 检查权限（自动兼容 sudo / root）
# -------------------------------
if [ "$EUID" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        SUDO="sudo"
    else
        echo "[ERROR] 需要 root 权限或 sudo，但当前不可用"
        exit 1
    fi
else
    SUDO=""
fi

# -------------------------------
# 2. 检测系统类型
# -------------------------------
OS=""
if [ -f /etc/debian_version ]; then
    OS="debian"
elif [ -f /etc/redhat-release ]; then
    OS="centos"
else
    OS="unknown"
fi

echo "[INFO] 检测系统: $OS"

# -------------------------------
# 3. 安装 fail2ban（自动判断）
# -------------------------------
echo "[1/5] 检查 fail2ban 是否已安装..."

if command -v fail2ban-client >/dev/null 2>&1; then
    echo "[INFO] fail2ban 已安装，跳过安装"
else
    echo "[INFO] 安装 fail2ban..."

    if [ "$OS" = "debian" ]; then
        $SUDO apt update -y
        $SUDO apt install fail2ban -y

    elif [ "$OS" = "centos" ]; then
        $SUDO yum install epel-release -y
        $SUDO yum install fail2ban -y

    else
        echo "[ERROR] 不支持的系统"
        exit 1
    fi
fi

# -------------------------------
# 4. 写入配置（强制覆盖旧配置）
# -------------------------------
echo "[2/5] 写入 fail2ban 配置（覆盖旧配置）..."

$SUDO tee /etc/fail2ban/jail.local >/dev/null <<'EOF'
[DEFAULT]
bantime = 3d
bantime.increment = true
findtime = 24h
maxretry = 3

[sshd]
enabled = true
backend = systemd
EOF

# -------------------------------
# 5. 重启服务
# -------------------------------
echo "[3/5] 重启 fail2ban 服务..."

$SUDO systemctl restart fail2ban
$SUDO systemctl enable fail2ban >/dev/null 2>&1

# -------------------------------
# 6. 读取当前状态
# -------------------------------
echo "[4/5] 获取当前生效配置..."

BAN_TIME=$($SUDO fail2ban-client get sshd bantime 2>/dev/null || echo "N/A")
FIND_TIME=$($SUDO fail2ban-client get sshd findtime 2>/dev/null || echo "N/A")
MAX_RETRY=$($SUDO fail2ban-client get sshd maxretry 2>/dev/null || echo "N/A")
BAN_INCREMENT=$($SUDO fail2ban-client get sshd bantime.increment 2>/dev/null || echo "N/A")

# -------------------------------
# 7. 状态面板
# -------------------------------
echo ""
echo "======================================"
echo "        FAIL2BAN STATUS PANEL"
echo "======================================"
echo "System          : $OS"
echo "Service         : fail2ban"
echo "--------------------------------------"
echo "bantime         : $BAN_TIME"
echo "bantime.increment: $BAN_INCREMENT"
echo "findtime        : $FIND_TIME"
echo "maxretry        : $MAX_RETRY"
echo "--------------------------------------"
echo "SSH Protection  : ENABLED"
echo "Status          : ACTIVE"
echo "Policy          : Brute-force protection"
echo "======================================"
echo "Install completed successfully."
echo "======================================"
