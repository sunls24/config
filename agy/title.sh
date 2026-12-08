#!/bin/sh
exec jq -r --arg home "${HOME%/}" '
  ((.workspace.current_dir // .workspace.project_dir // .cwd // "") | sub("/+$"; "")) as $d
  | (if $d == "" then "agy"
     elif $d == $home then "~"
     else ($d | split("/") | last) end) as $p
  | (.context_window.used_percentage? // 0) as $u
  | (if ($u | type) == "number" and $u > 0 then
       ((if ($u | round) < 1 then 1 else ($u | round) end | tostring) + "%")
     else "" end) as $pct
  | (if $pct == "" then $p else "\($p) \($pct)" end) as $head
  | ((.conversation_title // "") | gsub("\\s+"; " ") | sub("^ "; "") | sub(" $"; "")) as $t
  | if $t == "" or $t == $p then $head else "\($head) | \($t)" end
'
