# agy 配置与快捷命令：agyd 确认删除当前目录最近会话
export AGY_CLI_AUTO_COMPACT_OVERRIDE=384K
export AGY_CLI_DISABLE_AUTO_UPDATE=1

_agy_id() {
  jq -r --arg p "$PWD" --arg d "${PWD:A}" '.[$p] // .[$d] // empty' ~/.gemini/antigravity-cli/cache/last_conversations.json 2>/dev/null
}

agyd() {
  local id=$(_agy_id)
  [[ -n $id ]] || { echo "当前目录无最近会话" >&2; return 1; }
  command agy conversations clean "$@" "$id"
}
