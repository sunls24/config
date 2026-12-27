#!/bin/zsh
set -eu
setopt NULL_GLOB

root_dir="$HOME/.gemini/antigravity-cli"

known_names=(
  clean-agy.sh settings.json keybindings.json installation_id last_check.timestamp
  jetski_state.pbtxt antigravity_state.pbtxt antigravity-oauth-token
  bin builtin plugin_data updater cache themes skills
)

known_cache_names=(
  default_project_id.txt marketplaces nux_state.json onboarding.json projects.json
)

check_running() {
  local -a pids pgrep_opts=(-u "$UID" -x agy)
  [[ "$OSTYPE" == darwin* ]] && pgrep_opts=(-a "${pgrep_opts[@]}")
  pids=(${(f)"$(pgrep "${pgrep_opts[@]}" 2>/dev/null || true)"})
  if (( ${#pids} )); then
    print -u2 -- "检测到 agy 正在运行，请先退出所有 agy（如有后台服务请执行 agy server stop / agy remote-control stop）后再清理："
    ps -o pid=,args= -p "${(j:,:)pids}" >&2 2>/dev/null || print -u2 -- "  PID: ${pids[*]}"
    exit 1
  fi
}

report_unknown() {
  local -a unknown=()
  local p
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
  if (( ${#unknown} )); then
    print -- "未识别项（已保留）："
    printf '  %s\n' "${unknown[@]#"$root_dir/"}"
  fi
}

check_running

clean_paths=(
  conversations brain annotations implicit
  agyhub_summaries_proto.pb jetbox_summaries_proto.pb history.jsonl
  log cli.log crashes presence daemon media_cas mcp
  cache/conversation_metadata.json cache/last_conversations.json
  cache/agent_view_working_set.json cache/CHANGELOG.md
)

targets=("$root_dir"/conversation_summaries.db*)
for rel in "${clean_paths[@]}"; do
  p="$root_dir/$rel"
  if [[ -e "$p" || -L "$p" ]]; then
    targets+=("$p")
  fi
done

if (( ! ${#targets} )); then
  print -- "无需清理（$root_dir）"
  report_unknown
  exit 0
fi

print -- "待清理（$root_dir）："
printf '  %s\n' "${targets[@]#"$root_dir/"}"
read -r "confirm?清理？[y/N] " && [[ "$confirm" == [yY] ]] || { print -- "已取消"; exit 0; }

check_running
/bin/rm -rf -- "${targets[@]}"

print -- "清理完成。"
report_unknown
