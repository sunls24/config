#!/bin/zsh
set -eu
setopt NULL_GLOB

root_dir="$HOME/.gemini/antigravity-cli"

known_names=(
  clean-agy.sh settings.json title.sh installation_id jetski_state.pbtxt last_check.timestamp
  bin builtin plugin_data updater cache
)

known_cache_names=(
  default_project_id.txt marketplaces nux_state.json onboarding.json
)

check_running() {
  local -a pids
  pids=(${(f)"$(pgrep -a -u "$UID" -x agy 2>/dev/null || true)"})
  if (( ${#pids} )); then
    print -u2 -- "检测到 agy 正在运行（PID: ${pids[*]}），请先退出所有 agy 后再清理。"
    exit 1
  fi
}

check_running

candidates=(
  "$root_dir/conversations" "$root_dir/brain" "$root_dir/annotations" "$root_dir/implicit"
  "$root_dir"/conversation_summaries.db*
  "$root_dir/jetbox_summaries_proto.pb" "$root_dir/history.jsonl"
  "$root_dir/log" "$root_dir/cli.log" "$root_dir/crashes" "$root_dir/presence" "$root_dir/mcp"
  "$root_dir/cache/conversation_metadata.json" "$root_dir/cache/last_conversations.json"
)

targets=()
for p in "${candidates[@]}"; do
  if [[ -e "$p" || -L "$p" ]]; then
    targets+=("$p")
  fi
done

if (( ! ${#targets} )); then
  print -- "无需清理（$root_dir）"
  exit 0
fi

print -- "待清理（$root_dir）："
printf '  %s\n' "${targets[@]#"$root_dir/"}"
read "confirm?清理？[y/N] "
[[ "$confirm" == [yY] ]] || { print -- "已取消"; exit 0; }

check_running
/bin/rm -rf -- "${targets[@]}"

unknown=()
for p in "$root_dir"/*(D); do
  if (( ! ${known_names[(Ie)${p:t}]} )); then
    unknown+=("$p")
  fi
done
for p in "$root_dir/cache"/*(D); do
  if (( ! ${known_cache_names[(Ie)${p:t}]} )); then
    unknown+=("$p")
  fi
done

print -- "清理完成。"
if (( ${#unknown} )); then
  print -- "未识别项（已保留）："
  printf '  %s\n' "${unknown[@]#"$root_dir/"}"
fi
