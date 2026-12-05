#!/usr/bin/env bash
set -euo pipefail

# 安装 trzsz-go 官方二进制

[[ $EUID -eq 0 ]] && bin_dir="/usr/local/bin" || bin_dir="$HOME/.local/bin"

if command -v trz >/dev/null 2>&1 || [[ -x "$bin_dir/trz" ]]; then
  echo "==> 已安装 trzsz，跳过"
  exit 0
fi

case "$(uname -s)" in
  Linux)  os="linux" ;;
  Darwin) os="macos" ;;
  *) echo "不支持的系统：$(uname -s)" >&2; exit 1 ;;
esac

case "$(uname -m)" in
  x86_64|amd64)  arch="x86_64" ;;
  aarch64|arm64) arch="aarch64" ;;
  *) echo "不支持的架构：$(uname -m)" >&2; exit 1 ;;
esac

tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/trzsz/trzsz-go/releases/latest)"
tag="${tag##*/}"
ver="${tag#v}"
url="https://github.com/trzsz/trzsz-go/releases/download/${tag}/trzsz_${ver}_${os}_${arch}.tar.gz"

mkdir -p "$bin_dir"
echo "==> 下载 trzsz-go ${ver}（${os}_${arch}）到 ${bin_dir} ..."
curl -fsSL "$url" | tar -xz -C "$bin_dir" --strip-components=1
echo "==> 完成！"
