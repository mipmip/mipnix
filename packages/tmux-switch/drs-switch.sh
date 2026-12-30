set -eu

dir="${1:-}"
[ -z "$dir" ] && exit 0
[ "$dir" = "/" ] || dir="${dir%/}"

tmux="${TMUX_CMD:-tmux}"
switch="${HIP_TMUX_SWITCH:-hip-tmux-switch}"
home="${HOME%/}"

panes() {
  "$tmux" list-panes -a -F '#{window_id} #{pane_current_path}' 2>/dev/null || true
  "$tmux" list-panes -a -F '#{window_id} #{pane_start_path}' 2>/dev/null || true
}

while read -r id path; do
  [ "$path" = "/" ] || path="${path%/}"
  if [ -n "$path" ] && [ "$path" = "$dir" ]; then
    if [ -n "${TMUX_SWITCH_PRINT:-}" ]; then
      printf '%s\n' "$id"
      exit 0
    fi
    exec "$tmux" switch-client ${TMUX_SWITCH_CLIENT:+-c "$TMUX_SWITCH_CLIENT"} -t "$id"
  fi
done < <(panes)

rel="${dir#"$home"/}"
if [ "$rel" != "$dir" ] && [[ "$rel" =~ ^([^/.]+)\.([^/]+)/([^/]+)$ ]]; then
  exec "$switch" "${BASH_REMATCH[1]}->${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}" "$dir"
fi

exec "$switch" dirtyrepos "$(basename "$dir")" "$dir"
