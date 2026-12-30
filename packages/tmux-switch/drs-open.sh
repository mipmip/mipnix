set -eu

tmux="${TMUX_CMD:-tmux}"
drs_switch="${DRS_SWITCH:-drs-switch}"

export TMUX_TMPDIR="${TMUX_TMPDIR:-${XDG_RUNTIME_DIR:-/run/user/$(id -u)}}"

fail() {
  echo "drs-open: $1" >&2
  notify-send -a drs-open "Could not open repo" "$1" || true
  exit 1
}

attach=""
if [ "${1:-}" = "--attach" ]; then
  attach=1
  shift
fi

dir="${1:-}"
[ -n "$dir" ] || fail "No directory given"
[ -d "$dir" ] || fail "Directory not found: $dir"

if [ -n "$attach" ]; then
  target="$(TMUX_SWITCH_PRINT=1 "$drs_switch" "$dir")" || fail "tmux could not open $dir"
  "$tmux" has-session -t "$target" || fail "tmux could not open $dir"
  exec "$tmux" attach-session -t "$target"
fi

windows="$(hyprctl clients -j | jq -c .)" || fail "Hyprland does not respond"

window_of() {
  local pid="$1" title="$2" match
  while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    match="$(jq -r --argjson pid "$pid" --arg title "$title" '
      map(select(.pid == $pid))
      | (map(select(.title == $title)) + .)[0] // empty
      | "\(.address) \(.workspace.id) \(.workspace.name)"' <<< "$windows")"
    if [ -n "$match" ]; then
      printf '%s\n' "$match"
      return 0
    fi
    pid="$(ps -o ppid= -p "$pid" | tr -d ' ')" || return 1
  done
  return 1
}

clients="$("$tmux" list-clients -F '#{client_activity} #{client_pid} #{client_name} #{T:set-titles-string}' 2>/dev/null | sort -rn)" || clients=""

while read -r _ pid client title; do
  [ -n "$pid" ] || continue
  window="$(window_of "$pid" "$title")" || continue
  read -r address workspace workspace_name <<< "$window"

  TMUX_SWITCH_CLIENT="$client" "$drs_switch" "$dir" || fail "tmux could not open $dir"

  focus="hl.dispatch(hl.dsp.focus({ window = \"address:$address\" }))"
  case "$workspace_name" in
    special*)
      current="$(hyprctl activeworkspace -j | jq -r .id)"
      hyprctl eval "hl.dispatch(hl.dsp.window.move({ workspace = $current, window = \"address:$address\" })) $focus"
      ;;
    *)
      hyprctl eval "hl.dispatch(hl.dsp.focus({ workspace = $workspace })) $focus"
      ;;
  esac
  exit 0
done <<< "$clients"

inner="exec $(printf %q "$0") --attach $(printf %q "$dir")"
hypr-exec "ghostty -e $(printf %q "${SHELL:-/bin/sh}") -l -c $(printf %q "$inner")" || fail "Could not start Ghostty"
