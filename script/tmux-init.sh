#!/usr/bin/env bash
set -euo pipefail

# 初始化 tmux 与 ~/.tmux.conf

BASE_URL="https://raw.githubusercontent.com/sunls24/config/main"
[[ $EUID -eq 0 ]] && bin_dir="/usr/local/bin" || bin_dir="$HOME/.local/bin"

if command -v tmux >/dev/null 2>&1 || [[ -x "$bin_dir/tmux" ]]; then
  echo "==> 已安装 tmux，跳过"
else
  case "$(uname -s)" in
    Linux)  os="linux" ;;
    Darwin) os="macos" ;;
    *) echo "不支持的系统：$(uname -s)" >&2; exit 1 ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64)  arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) echo "不支持的架构：$(uname -m)" >&2; exit 1 ;;
  esac

  tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/tmux/tmux-builds/releases/latest)"
  tag="${tag##*/}"
  ver="${tag#v}"
  url="https://github.com/tmux/tmux-builds/releases/download/${tag}/tmux-${ver}-${os}-${arch}.tar.gz"

  mkdir -p "$bin_dir"
  echo "==> 下载 tmux ${ver}（${os}-${arch}）到 ${bin_dir}/tmux ..."
  curl -fsSL "$url" | tar -xz -C "$bin_dir"
fi

if [[ -e "$HOME/.tmux.conf" ]]; then
  echo "==> ~/.tmux.conf 已存在，跳过"
else
  echo "==> 下载 ~/.tmux.conf ..."
  curl -fsSL "$BASE_URL/.tmux.conf" -o "$HOME/.tmux.conf"
fi

echo "==> 完成！"
