session="$1"; repo="$2"; target="$3"

tmux="${TMUX_CMD:-tmux}"

sess="$(printf '%s' "$session" | tr ':.' '--')"
win="$(printf '%s' "$repo" | tr ':.' '--')"

left=""

if ! "$tmux" has-session -t "=$sess" 2>/dev/null; then
  left="$("$tmux" new-session -d -s "$sess" -n "$win" -c "$target" -P -F '#{pane_id}')"
elif ! "$tmux" list-windows -t "=$sess" -F '#W' | grep -qxF "$win"; then
  left="$("$tmux" new-window -d -t "=$sess" -n "$win" -c "$target" -P -F '#{pane_id}')"
fi

if [ -n "$left" ]; then
  right="$("$tmux" split-window -d -h -l 50% -t "$left" -c "$target" -P -F '#{pane_id}')"
  "$tmux" split-window -d -v -l 50% -t "$right" -c "$target"
  "$tmux" select-pane -t "$left"
fi

"$tmux" switch-client -t "=$sess:$win"
