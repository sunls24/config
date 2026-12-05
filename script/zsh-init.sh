#!/usr/bin/env bash
set -euo pipefail

# 初始化 zsh 插件与 ~/.zshrc、~/.p10k.zsh

BASE_URL="https://raw.githubusercontent.com/sunls24/config/main"
PLUGIN_DIR="$HOME/.zsh"

clone_plugin() {
  local repo="$1" dir="$PLUGIN_DIR/$2"
  if [[ -d "$dir" ]]; then
    echo "==> 已存在 ${dir}，跳过"
  else
    git clone --depth=1 "$repo" "$dir"
  fi
}

install_file() {
  local name="$1" dest="$HOME/$1"
  if [[ -e "$dest" ]]; then
    echo "==> ~/$name 已存在，跳过"
  else
    echo "==> 下载 ~/$name ..."
    curl -fsSL "$BASE_URL/$name" -o "$dest"
  fi
}

mkdir -p "$PLUGIN_DIR"
clone_plugin https://github.com/romkatv/powerlevel10k.git powerlevel10k
clone_plugin https://github.com/zsh-users/zsh-autosuggestions.git zsh-autosuggestions
clone_plugin https://github.com/zsh-users/zsh-syntax-highlighting.git zsh-syntax-highlighting

install_file ".zshrc"
install_file ".p10k.zsh"
echo "==> 完成！执行 exec zsh 即可生效。"
