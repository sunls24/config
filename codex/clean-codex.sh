#!/bin/zsh
set -eu
setopt NULL_GLOB EXTENDED_GLOB

root_dir="$HOME/.codex"

known_names=(
  clean-codex.sh config.toml magpie-models.json AGENTS.md keybindings.json auth.json .credentials.json
  hooks.json installation_id .sandbox_migration mcp-oauth-locks
  skills plugins packages app-server-daemon
)

clean_paths=(
  sessions archived_sessions
  session_index.jsonl session_index.jsonl.lock history.jsonl
  memories memories_v2 shell_snapshots
  cache tmp log models_cache.json
  version.json mention_usage.json slash_command_usage.json visualizations ipc
  thread-writer-locks tui-thread-reference-capabilities
  .sqlite-maintenance.lock rollout-maintenance.lock rollout-compression.lock
  app-server-control
  app-server-daemon/loaded-threads.json
)

check_running() {
  local allow_daemon="${1:-0}" pid args
  local -a pids=() pgrep_opts=(-u "$UID" -x codex)
  [[ "$OSTYPE" == darwin* ]] && pgrep_opts=(-a "${pgrep_opts[@]}")
  has_managed_daemon=0
  for pid in ${(f)"$(pgrep "${pgrep_opts[@]}" 2>/dev/null || true)"}; do
    args=$(ps -ww -p "$pid" -o args= 2>/dev/null) || continue
    if [[ "$args" == "$root_dir/packages/"(app-server-daemon|standalone)"/releases/"[^/]##"/bin/codex app-server "* ]]; then
      if [[ "$args" == *" app-server daemon pid-update-loop"(| *) ]]; then
        continue
      fi
      if [[ "$args" == *"--managed-daemon"* ]]; then
        has_managed_daemon=1
        if (( allow_daemon )); then
          continue
        fi
      fi
    fi
    pids+=("$pid")
  done
  if (( ${#pids} )); then
    print -u2 -- "检测到 codex 仍在运行，请先退出所有 codex 后再清理："
    ps -o pid=,args= -p "${(j:,:)pids}" >&2 2>/dev/null || print -u2 -- "  PID: ${pids[*]}"
    exit 1
  fi
}

daemon_sock_target=""
collect_targets() {
  targets=()
  local p sock="$root_dir/app-server-control/app-server-control.sock"
  if [[ -L "$sock" ]]; then
    local target=$(readlink "$sock")
    if [[ "$target" == /private/tmp/codex-daemon-$UID/* || "$target" == /tmp/codex-daemon-$UID/* ]]; then
      daemon_sock_target="$target"
    fi
  fi

  for p in "${clean_paths[@]}"; do
    p="$root_dir/$p"
    if [[ -e "$p" || -L "$p" ]]; then
      targets+=("$p")
    fi
  done
  targets+=(
    "$root_dir"/(thread_history|turn_metadata|logs|queue|goals|memories|memories_v2|agent_message_board|state)_*.sqlite*
    "$root_dir"/cloud-pins-*.json
    "$root_dir"/app-server-daemon/*.stderr.log*
  )
  if [[ -n "$daemon_sock_target" ]]; then
    for p in "$daemon_sock_target" "$daemon_sock_target.lock"; do
      if [[ -e "$p" || -L "$p" ]]; then
        targets+=("$p")
      fi
    done
  fi
}

report_unknown() {
  local p unknown=()
  for p in "$root_dir"/*(D); do
    if (( ! ${known_names[(Ie)${p:t}]} )); then
      unknown+=("$p")
    fi
  done
  if (( ${#unknown} )); then
    print -- "未识别项（已保留）："
    printf '  %s\n' "${unknown[@]#"$root_dir/"}"
  fi
}

check_running 1

collect_targets
if (( ! ${#targets} )); then
  print -- "无需清理（$root_dir）"
  report_unknown
  exit 0
fi

print -- "待清理（$root_dir）："
printf '  %s\n' "${targets[@]#"$root_dir/"}"
read -r "confirm?清理？[y/N] " && [[ "$confirm" == [yY] ]] || { print -- "已取消"; exit 0; }

if (( has_managed_daemon )); then
  codex_bin=$(command -v codex) || { print -u2 -- "找不到 codex，无法停止 app-server daemon"; exit 1; }
  CODEX_HOME="$root_dir" "$codex_bin" app-server daemon stop
fi
check_running 0
collect_targets

if (( ${#targets} )); then
  /bin/rm -rf -- "${targets[@]}"
fi

print -- "清理完成。"
report_unknown
