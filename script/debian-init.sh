#!/usr/bin/env bash
set -euo pipefail

# Debian 13 初始化（需 root；默认用户 sunls，可传参指定）

[[ $EUID -eq 0 ]] || { echo "请使用 root 权限执行" >&2; exit 1; }

USERNAME="${1:-sunls}"
id -u "$USERNAME" >/dev/null 2>&1 || { echo "用户不存在：$USERNAME" >&2; exit 1; }
USER_HOME="$(getent passwd "$USERNAME" | cut -d: -f6)"

apt update
apt install -y vim zsh git htop ca-certificates docker-cli docker.io docker-compose jq systemd-timesyncd bind9-dnsutils

chsh -s /usr/bin/zsh "$USERNAME"
[[ "$USERNAME" == "root" ]] || usermod -aG docker "$USERNAME"

# Locale
sed -i 's|^# *zh_CN\.UTF-8|zh_CN.UTF-8|' /etc/locale.gen
locale-gen

# Docker（live-restore + local 日志轮转，保留已有配置）
if [[ ! -e /etc/docker/daemon.json ]]; then
  mkdir -p /etc/docker
  cat >/etc/docker/daemon.json <<'EOF'
{
  "live-restore": true,
  "log-driver": "local",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
EOF
  systemctl restart docker
fi

# journald 日志上限
mkdir -p /etc/systemd/journald.conf.d
cat >/etc/systemd/journald.conf.d/10-limit.conf <<'EOF'
[Journal]
SystemMaxUse=100M
EOF
systemctl restart systemd-journald

# 网络缓冲区与 MTU 探测（>=4G 内存 16MB，否则 8MB）
net_buf="$(awk '/MemTotal/{print ($2 >= 4000000 ? 16777216 : 8388608)}' /proc/meminfo)"
cat >/etc/sysctl.d/99-net.conf <<EOF
net.core.rmem_max = ${net_buf}
net.core.wmem_max = ${net_buf}
net.ipv4.tcp_rmem = 4096 131072 ${net_buf}
net.ipv4.tcp_wmem = 4096 16384 ${net_buf}
net.ipv4.tcp_mtu_probing = 1
EOF
sysctl -p /etc/sysctl.d/99-net.conf

# tmux（安装最新官方二进制到 /usr/local/bin/tmux）
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/tmux-init.sh | bash

# 用户目录初始化（zsh / tmux / vim / git / ssh）
su - "$USERNAME" -s /bin/bash <<'EOF'
set -euo pipefail

# zsh & p10k
grep -qxF 'export LC_CTYPE=zh_CN.UTF-8' ~/.zprofile 2>/dev/null || echo 'export LC_CTYPE=zh_CN.UTF-8' >> ~/.zprofile
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/zsh-init.sh | bash

# tmux
[[ -e ~/.tmux.conf ]] || curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.tmux.conf -o ~/.tmux.conf

# vim
[[ -e ~/.vimrc ]] || curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.vimrc -o ~/.vimrc

# git
[[ -e ~/.gitconfig ]] || curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.gitconfig -o ~/.gitconfig

# ssh
touch ~/.hushlogin
mkdir -p ~/.ssh && chmod 700 ~/.ssh
if [[ ! -e ~/.ssh/config ]]; then
  curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/ssh.config -o ~/.ssh/config
  chmod 600 ~/.ssh/config
fi
touch ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
keys="$(curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/authorized_keys)"
while IFS= read -r key; do
  [[ -n "$key" ]] || continue
  grep -qxF "$key" ~/.ssh/authorized_keys || echo "$key" >> ~/.ssh/authorized_keys
done <<< "$keys"
EOF

# 同步 vim / tmux 配置到 root
if [[ "$USERNAME" != "root" ]]; then
  for f in .vimrc .tmux.conf; do
    if [[ -e "$USER_HOME/$f" ]]; then
      ln -sfn "$USER_HOME/$f" "/root/$f"
    fi
  done
fi

# SSH（在写完 authorized_keys 后加固，避免中途失败锁死 root）
rm -f /etc/motd
mkdir -p /etc/ssh/sshd_config.d
{
  [[ "$USERNAME" == "root" ]] || echo "PermitRootLogin no"
  cat <<'EOF'
MaxAuthTries 4
LoginGraceTime 30
PasswordAuthentication no
X11Forwarding no
PrintMotd no
PrintLastLog no
TCPKeepAlive no
ClientAliveInterval 60
ClientAliveCountMax 5
AcceptEnv COLORTERM TERM_PROGRAM TERM_PROGRAM_VERSION
EOF
} >/etc/ssh/sshd_config.d/10-custom.conf
sed -i 's|^AcceptEnv|#AcceptEnv|' /etc/ssh/sshd_config
sshd -t
systemctl reload ssh
