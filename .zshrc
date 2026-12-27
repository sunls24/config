# macOS / Debian 极简 zsh（无框架；不启 MANUAL_REBIND / Instant Prompt）
# 约束：bindkey -e 前置；compinit 须 touch .zcompdump；顺序 p10k→suggest→highlight

export EDITOR="vim"

# 1. 键位与行编辑
bindkey -e
WORDCHARS=${WORDCHARS/\/}

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^[OA" up-line-or-beginning-search
bindkey "^[OB" down-line-or-beginning-search
bindkey "^[[3~" delete-char
bindkey "^[[H"  beginning-of-line
bindkey "^[[F"  end-of-line
[[ -n "${terminfo[kdch1]}" ]] && bindkey "${terminfo[kdch1]}" delete-char
[[ -n "${terminfo[khome]}" ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n "${terminfo[kend]}"  ]] && bindkey "${terminfo[kend]}"  end-of-line

# 双击 Esc 在行首切换 sudo
sudo-command-line() {
  [[ -z $BUFFER ]] && zle up-history
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER="${BUFFER#sudo }"
  else
    BUFFER="sudo $BUFFER"
  fi
  zle end-of-line
}
zle -N sudo-command-line
bindkey "\e\e" sudo-command-line

# 2. PATH 与基础选项
typeset -U path PATH
path=("$HOME/.local/bin" $path)

# SSH 登录自动进入 tmux
[[ -n "$SSH_TTY" && -z "$TMUX" ]] && (( $+commands[tmux] )) && tmux new -As main && exit

setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt EXTENDED_GLOB
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP
setopt NO_FLOW_CONTROL

# 3. 历史记录
HISTFILE=~/.zsh_history
HISTSIZE=20000
SAVEHIST=20000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# 4. 补全
zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' rehash true
bindkey -M menuselect '^[[Z' reverse-menu-complete

autoload -Uz compinit
_zcd=(~/.zcompdump(N.mh-24))
if (( $#_zcd )); then
  compinit -C
else
  compinit && touch ~/.zcompdump
fi
unset _zcd

# 5. 常用别名
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -I'
alias ll='ls -lh'
alias la='ll -A'
alias grep='grep --color=auto'
alias t='tmux new -As main'
[[ "$OSTYPE" == darwin* ]] && alias ls='ls -GF' || alias ls='ls -F --color=auto'
alias lg='lazygit'
alias dc='docker compose'
if (( $+commands[brew] )); then
  alias upgrade='brew update && brew upgrade && brew upgrade --cask --greedy'
  alias cleanup='brew cleanup --prune=all -s'
elif (( $+commands[apt] )); then
  alias upgrade='sudo apt update && sudo apt upgrade -y && sudo apt autoremove && sudo apt clean'
fi

[[ -r ~/.zsh/agy.zsh ]] && source ~/.zsh/agy.zsh

# 6. 插件加载
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30
[[ -r ~/.zsh/powerlevel10k/powerlevel10k.zsh-theme ]] && source ~/.zsh/powerlevel10k/powerlevel10k.zsh-theme
[[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh
[[ -r ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
