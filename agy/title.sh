#!/bin/sh
exec jq -r --arg home "${HOME%/}" '
  ((.workspace.current_dir // .workspace.project_dir // .cwd // "") | sub("/+$"; "")) as $d
  | (if $d == "" then "agy"
     elif $d == $home then "~"
     else ($d | split("/") | last) end) as $p
  | ((.conversation_title // "") | gsub("\\s+"; " ") | sub("^ "; "") | sub(" $"; "")) as $t
  | if $t == "" or $t == $p then $p else "\($p) | \($t)" end
'
