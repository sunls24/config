# Linux & Develop 自用配置

## .zshrc

`zsh` 跨平台配置（macOS / Debian，插件统一安装到 `~/.zsh`），含 `.p10k.zsh`；插件：[`powerlevel10k`](https://github.com/romkatv/powerlevel10k) [`zsh-autosuggestions`](https://github.com/zsh-users/zsh-autosuggestions) [`zsh-syntax-highlighting`](https://github.com/zsh-users/zsh-syntax-highlighting)

```shell
# 一键安装插件并拉取配置
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/zsh-init.sh | bash

# 仅拉取 .zshrc
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.zshrc -o ~/.zshrc
```

## .tmux.conf

`tmux 3.8+` 极简零插件配置（Flexoki Light，配合 Ghostty / SSH），一键脚本拉取 `tmux-builds` 官方二进制。

```shell
# 一键安装 tmux 并拉取配置
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/tmux-init.sh | bash

# 仅拉取 .tmux.conf
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.tmux.conf -o ~/.tmux.conf
```

## .vimrc

`Vim 9.1+` 极简零插件配置（macOS / Debian 13，内置 Flexoki Light）

```shell
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.vimrc -o ~/.vimrc
```

## Ghostty

[`Ghostty`](https://github.com/ghostty-org/ghostty) `1.4+` macOS 极简配置（Flexoki Light），字体使用 [Liga SFMono Nerd Font](https://github.com/shaunsingh/SFMono-Nerd-Font-Ligaturized)；好用，爱用！

```shell
curl -fsSL --create-dirs https://raw.githubusercontent.com/sunls24/config/main/ghostty.config -o "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
```

## Git & SSH

Git / lazygit / SSH 客户端基础配置（macOS / Debian）

```shell
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.gitconfig -o ~/.gitconfig
curl -fsSL --create-dirs https://raw.githubusercontent.com/sunls24/config/main/ssh.config -o ~/.ssh/config && chmod 700 ~/.ssh && chmod 600 ~/.ssh/config
curl -fsSL --create-dirs https://raw.githubusercontent.com/sunls24/config/main/lazygit.yml -o "$(lazygit -cd)/config.yml"
```

## trzsz

[`trzsz-go`](https://github.com/trzsz/trzsz-go) 按需安装（SSH + `tmux` 文件传输，拉取官方二进制）

```shell
# 安装 trzsz-go
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/trzsz-init.sh | bash

# 拉取本地配置（macOS）
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/.trzsz.conf -o ~/.trzsz.conf
```

本地 macOS 启用（按需加入 `~/.zshrc`）：

```zsh
(( $+commands[trzsz] )) && alias ssh='trzsz --dragfile ssh'
```

## Antigravity CLI

[Antigravity CLI](https://antigravity.google/product/antigravity-cli)（`agy`）基础配置、窗口标题脚本与全局 `AGENTS.md`（macOS / Debian）

```shell
curl -fsSL --create-dirs https://raw.githubusercontent.com/sunls24/config/main/agy/settings.json -o ~/.gemini/antigravity-cli/settings.json && chmod 600 ~/.gemini/antigravity-cli/settings.json
curl -fsSL --create-dirs https://raw.githubusercontent.com/sunls24/config/main/agy/title.sh -o ~/.gemini/antigravity-cli/title.sh && chmod +x ~/.gemini/antigravity-cli/title.sh
curl -fsSL --create-dirs https://raw.githubusercontent.com/sunls24/config/main/agy/AGENTS.md -o ~/.gemini/AGENTS.md
```

SSH + `tmux` 下启用 Mode 2026 帧同步（按需加入 `~/.zshrc`，配合 Ghostty `ssh-terminfo`）：

```zsh
agy() {
  local term=$TERM
  [[ -n $TMUX && $TERM == tmux* ]] && infocmp xterm-ghostty &>/dev/null && term=xterm-ghostty
  TERM=$term command agy "$@"
}
```

## Vimium

[Vimium](https://vimium.github.io) 浏览器插件配置与主题

```shell
curl -fsSLO https://raw.githubusercontent.com/sunls24/config/main/vimium-options.json
```

## VPS 网络重装

### [debi.sh](https://github.com/bohanyang/debi)

```shell
curl -fsSLO https://raw.githubusercontent.com/bohanyang/debi/master/debi.sh && chmod +x debi.sh

./debi.sh --no-install-recommends --no-apt-non-free-firmware --no-apt-src --no-apt-backports --cloud-kernel --bbr --grub-timeout 0 --timezone Asia/Shanghai --dns 8.8.8.8 --install curl --version 13 --ssh-port xxx --hostname xxx --user xxx --password xxx

# 重启
shutdown -r now

# 撤销
rm -rf debi.sh /etc/default/grub.d/zz-debi.cfg /boot/debian-* && { sudo update-grub || sudo grub2-mkconfig -o /boot/grub2/grub.cfg; }
```

### debian-init

Debian 13 初始化（SSH / Docker / journald / zsh / tmux 3.8+ / vim / git / `authorized_keys`），需 `root` 执行，默认用户 `sunls`。

```shell
# 指定用户：... | bash -s -- <user>
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/debian-init.sh | bash
```

## OpenWrt & DDNS

- [`openwrt/init.md`](https://github.com/sunls24/config/blob/main/openwrt/init.md)：刷机后初始化清单（`sing-box`、`ddns`、主题与系统配置）
- [`ddns.sh`](https://github.com/sunls24/config/blob/main/script/ddns/ddns.sh)：OpenWrt 轻量 Cloudflare DDNS 脚本（IPv4 / IPv6）

## sing-box 配置示例

- [`sing-box.json`](https://github.com/sunls24/config/blob/main/sing-box-config-example/sing-box.json)：仅 IPv4
- [`sing-box-v6.json`](https://github.com/sunls24/config/blob/main/sing-box-config-example/sing-box-v6.json)：支持 IPv6
- [`sing-box-server.json`](https://github.com/sunls24/config/blob/main/sing-box-config-example/sing-box-server.json)：服务端配置

## cleanup

清理缓存、旧日志与无用产物

```shell
curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/script/cleanup.sh | bash
```
