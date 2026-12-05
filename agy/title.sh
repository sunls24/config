#!/bin/sh
jq -r --arg home "${HOME%/}" '
  ((.workspace.current_dir // .workspace.project_dir // .cwd // "") | sub("/+$"; "")) as $d
  | (if $d == "" then "agy"
     elif $d == $home then "~"
     else ($d | split("/") | last) end) as $p
  | (.conversation_title // "") as $t
  | (if $t == "" or $t == $p then $p else "\($p): \($t)" end)
  | if length > 36 then .[0:35] + "…" else . end
' 2>/dev/null || printf 'agy\n'
