#!/usr/bin/env bash
set -euo pipefail

# 清理缓存、旧日志与无用产物

OS="$(uname -s)"
SUDO=""
ROOT_STATE="unknown"

can_root() {
  if [[ "$ROOT_STATE" == "unknown" ]]; then
    if [[ $EUID -eq 0 ]]; then
      ROOT_STATE="yes"
    elif command -v sudo >/dev/null 2>&1 && sudo -v -p "[sudo] 清理系统文件，请输入密码: "; then
      SUDO="sudo"
      ROOT_STATE="yes"
    else
      ROOT_STATE="no"
    fi
  fi
  [[ "$ROOT_STATE" == "yes" ]]
}

run_as() {
  local prefix="$1"; shift
  if [[ -n "$prefix" ]]; then
    "$prefix" "$@"
  else
    "$@"
  fi
}

clear_dir() {
  local dir="$1" prefix="${2:-}"
  if run_as "$prefix" test -d "$dir" 2>/dev/null; then
    run_as "$prefix" find "$dir" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
  fi
}

clean_home() {
  local dir="$1" prefix="${2:-}"
  run_as "$prefix" test -d "$dir" 2>/dev/null || return 0

  run_as "$prefix" rm -rf \
    "$dir/.bash_history" "$dir/.zsh_history" "$dir/.sh_history" \
    "$dir/.bash_sessions" "$dir/.zsh_sessions" "$dir/.lesshst" "$dir/.wget-hsts" \
    "$dir/.viminfo" "$dir/.vim/.netrwhist" \
    "$dir/.python_history" "$dir/.node_repl_history" \
    "$dir/.mysql_history" "$dir/.psql_history" \
    "$dir/.sqlite_history" "$dir/.rediscli_history" \
    "$dir/.ssh/known_hosts.old" \
    "$dir/.npm/_cacache" "$dir/.npm/_logs" \
    "$dir/.cargo/registry/cache" "$dir/.cargo/git/db" \
    "$dir/.bun/install/cache" 2>/dev/null || true

  run_as "$prefix" find "$dir" -maxdepth 1 -type f -name '.zcompdump*' -delete 2>/dev/null || true

  # 保留 p10k 的 gitstatusd
  if run_as "$prefix" test -d "$dir/.cache" 2>/dev/null; then
    run_as "$prefix" find "$dir/.cache" -mindepth 1 -maxdepth 1 ! -name 'gitstatus' -exec rm -rf {} + 2>/dev/null || true
  fi

  case "$OS" in
    Darwin)
      run_as "$prefix" rm -rf \
        "$dir/Library/Caches/pip" "$dir/Library/Caches/uv" \
        "$dir/Library/Caches/go-build" \
        "$dir/Library/Caches/bun" \
        "$dir/Library/Caches/Google/Chrome-headless" \
        "$dir/Library/Caches/pnpm" "$dir/Library/Caches/Yarn" \
        "$dir/Library/Developer/Xcode/DerivedData" \
        "$dir/Library/Developer/CoreSimulator/Caches" 2>/dev/null || true
      clear_dir "$dir/.Trash" "$prefix"
      clear_dir "$dir/Library/Logs/DiagnosticReports" "$prefix"
      ;;
    Linux)
      clear_dir "$dir/.local/share/Trash/files" "$prefix"
      clear_dir "$dir/.local/share/Trash/info" "$prefix"
      ;;
  esac
}

echo "==> 清理用户历史与缓存"
if [[ "$OS" == Linux ]] && can_root; then
  clean_home "/root" "$SUDO"
  for user_home in /home/*; do
    if [[ -d "$user_home" ]]; then
      clean_home "$user_home" "$SUDO"
    fi
  done
  if [[ "$HOME" != /root && "$HOME" != /home/* ]]; then
    clean_home "$HOME"
  fi
else
  clean_home "$HOME"
fi

case "$OS" in
  Darwin)
    if [[ $EUID -ne 0 ]] && command -v brew >/dev/null 2>&1; then
      echo "==> 清理 Homebrew"
      HOMEBREW_NO_AUTO_UPDATE=1 brew autoremove || true
      HOMEBREW_NO_AUTO_UPDATE=1 brew cleanup --prune=all -s || true
    fi

    if can_root; then
      echo "==> 清理系统日志与临时文件"
      clear_dir "/Library/Logs/DiagnosticReports" "$SUDO"
      if [[ -d /private/var/log ]]; then
        run_as "$SUDO" find /private/var/log -type f \
          \( -name '*.gz' -o -name '*.xz' -o -name '*.bz2' -o -name '*.zst' -o -name '*.old' -o -name '*.[0-9]' \) \
          -delete 2>/dev/null || true
      fi
      if [[ -d /private/var/log/asl ]]; then
        run_as "$SUDO" find /private/var/log/asl -type f -name '*.asl' -delete 2>/dev/null || true
      fi
      run_as "$SUDO" find /private/tmp -mindepth 1 -maxdepth 1 \
        ! -name 'tmux-*' ! -name 'ssh-*' ! -name 'com.apple.launchd.*' ! -name '.*' \
        ! -type s ! -type p -mmin +60 -exec rm -rf {} + 2>/dev/null || true
    fi
    ;;

  Linux)
    if can_root; then
      if command -v apt-get >/dev/null 2>&1; then
        echo "==> 清理 APT"
        run_as "$SUDO" apt-get autoremove --purge -y
        run_as "$SUDO" apt-get clean
        dpkg -l 2>/dev/null | awk '/^rc/{print $2}' | run_as "$SUDO" xargs -r dpkg --purge
      fi

      echo "==> 清理系统日志与临时文件"
      if command -v journalctl >/dev/null 2>&1; then
        run_as "$SUDO" journalctl --rotate >/dev/null 2>&1 || true
        run_as "$SUDO" journalctl --vacuum-size=1M >/dev/null 2>&1 || true
      fi
      if [[ -d /var/log ]]; then
        run_as "$SUDO" find /var/log -type f \
          \( -name '*.gz' -o -name '*.xz' -o -name '*.bz2' -o -name '*.zst' -o -name '*.old' -o -name '*.[0-9]' \) \
          -delete 2>/dev/null || true
      fi
      clear_dir "/var/lib/systemd/coredump" "$SUDO"
      clear_dir "/var/crash" "$SUDO"

      if command -v systemd-tmpfiles >/dev/null 2>&1; then
        run_as "$SUDO" systemd-tmpfiles --clean 2>/dev/null || true
      fi
      run_as "$SUDO" find /tmp -mindepth 1 -maxdepth 1 \
        ! -name 'tmux-*' ! -name 'systemd-private-*' ! -name 'ssh-*' ! -name '.*' \
        ! -type s ! -type p -mmin +60 -exec rm -rf {} + 2>/dev/null || true
      if [[ -d /var/tmp ]]; then
        run_as "$SUDO" find /var/tmp -mindepth 1 -maxdepth 1 \
          ! -name 'systemd-private-*' ! -name '.*' \
          ! -type s ! -type p -mtime +7 -exec rm -rf {} + 2>/dev/null || true
      fi
    fi
    ;;
esac

if command -v docker >/dev/null 2>&1; then
  docker_prefix=""
  if ! docker info >/dev/null 2>&1 && [[ "$OS" == Linux ]] && can_root; then
    docker_prefix="$SUDO"
  fi
  if run_as "$docker_prefix" docker info >/dev/null 2>&1; then
    echo "==> 清理 Docker"
    run_as "$docker_prefix" docker image prune -f
    run_as "$docker_prefix" docker builder prune -af
  fi
fi

echo "==> 完成"
