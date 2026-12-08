#!/bin/zsh
set -eu
setopt NULL_GLOB EXTENDED_GLOB

root_dir="$HOME/.codex"
codex_bin=$(command -v codex) || { print -u2 -- "找不到 codex"; exit 1; }

known_names=(
  clean-codex.sh config.toml magpie-models.json AGENTS.md keybindings.json auth.json
  hooks.json installation_id .sandbox_migration mcp-oauth-locks
  plugins packages app-server-daemon
)

collect_targets() {
  targets=()
  local candidates=(
    "$root_dir/sessions" "$root_dir/archived_sessions"
    "$root_dir/session_index.jsonl" "$root_dir/session_index.jsonl.lock" "$root_dir/history.jsonl"
    "$root_dir/memories" "$root_dir/shell_snapshots"
    "$root_dir/cache" "$root_dir/tmp" "$root_dir/log" "$root_dir/models_cache.json"
    "$root_dir/thread-writer-locks" "$root_dir/tui-thread-reference-capabilities"
    "$root_dir/.sqlite-maintenance.lock"
    "$root_dir"/(thread_history|logs|queue|goals|memories|state)_*.sqlite*
    "$root_dir/app-server-control"
  )

  local sock="$root_dir/app-server-control/app-server-control.sock"
  if [[ -L "$sock" ]]; then
    local target=$(readlink "$sock")
    if [[ "$target" == /private/tmp/codex-daemon-$UID/* || "$target" == /tmp/codex-daemon-$UID/* ]]; then
      candidates+=("$target" "$target.lock")
    fi
  fi

  local p
  for p in "${candidates[@]}"; do
    if [[ -e "$p" || -L "$p" ]]; then
      targets+=("$p")
    fi
  done
}

collect_targets
if (( ! ${#targets} )); then
  print -- "无需清理（$root_dir）"
  exit 0
fi

print -- "待清理（$root_dir）："
printf '  %s\n' "${targets[@]#"$root_dir/"}"
read "confirm?清理？[y/N] "
[[ "$confirm" == [yY] ]] || { print -- "已取消"; exit 0; }

CODEX_HOME="$root_dir" "$codex_bin" app-server daemon stop
pids=()
for pid in ${(f)"$(pgrep -a -u "$UID" -x codex 2>/dev/null || true)"}; do
  args=$(ps -ww -p "$pid" -o args= 2>/dev/null) || continue
  [[ "$args" == "$root_dir/packages/app-server-daemon/releases/"[^/]##"/bin/codex app-server daemon pid-update-loop" ]] || pids+=("$pid")
done
if (( ${#pids} )); then
  print -u2 -- "检测到 codex 仍在运行（PID: ${pids[*]}），请先退出所有 codex 后再清理。"
  exit 1
fi
/bin/rm -rf -- "${targets[@]}"

unknown=()
for p in "$root_dir"/*(D); do
  if (( ! ${known_names[(Ie)${p:t}]} )); then
    unknown+=("$p")
  fi
done

print -- "清理完成。"
if (( ${#unknown} )); then
  print -- "未识别项（已保留）："
  printf '  %s\n' "${unknown[@]#"$root_dir/"}"
fi
