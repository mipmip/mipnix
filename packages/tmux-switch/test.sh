set -u

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
fail=0

printf '#!%s\n' "$BASH" > "$work/tmux"
cat >> "$work/tmux" <<'STUB'
echo "tmux $*" >> "$LOG"
case "$1" in
  list-panes)
    case "$*" in
      *pane_current_path*) cat "$PANES_CUR" ;;
      *pane_start_path*) cat "$PANES_START" ;;
    esac ;;
  has-session) [ -n "${HAS_SESSION:-}" ]; exit $? ;;
  list-windows) printf '%s\n' ${WINDOWS:-} ;;
  new-session|new-window) echo "%1" ;;
  split-window) case "$*" in *" -P "*) echo "%2" ;; esac ;;
esac
exit 0
STUB

printf '#!%s\n' "$BASH" > "$work/switch"
cat >> "$work/switch" <<'STUB'
echo "switch $*" >> "$LOG"
STUB
chmod +x "$work/tmux" "$work/switch"

run_drs() {
  : > "$work/log"
  printf '%s' "$1" > "$work/cur"
  printf '%s' "$2" > "$work/start"
  HOME=/home/u LOG="$work/log" PANES_CUR="$work/cur" PANES_START="$work/start" \
    TMUX_CMD="$work/tmux" HIP_TMUX_SWITCH="$work/switch" \
    bash "$here/drs-switch.sh" "$3"
}

run_hip() {
  : > "$work/log"
  LOG="$work/log" TMUX_CMD="$work/tmux" HAS_SESSION="$1" WINDOWS="$2" \
    bash "$here/hip-tmux-switch.sh" "$3" "$4" "$5"
}

expect() {
  if grep -qxF -- "$2" "$work/log"; then
    echo "ok   $1"
  else
    echo "FAIL $1: expected '$2' in:"; sed 's/^/     /' "$work/log"; fail=1
  fi
}

absent() {
  if grep -qF -- "$2" "$work/log"; then
    echo "FAIL $1: unexpected '$2' in:"; sed 's/^/     /' "$work/log"; fail=1
  else
    echo "ok   $1"
  fi
}

run_drs $'@1 /home/u/x\n@7 /home/u/gh.mipmip/hip\n' "" /home/u/gh.mipmip/hip
expect "match on current path" "tmux switch-client -t @7"
absent "match on current path creates nothing" "switch "

run_drs $'@1 /home/u/gh.mipmip/hip/src\n' $'@4 /home/u/gh.mipmip/hip\n' /home/u/gh.mipmip/hip/
expect "match on start path, trailing slash" "tmux switch-client -t @4"

run_drs $'@1 /home/u/gh.ekstranix\n@2 /home/u/gh.ekstranix/a/themes/b\n' "" /home/u/gh.ekstranix/a
expect "parent and nested dirs do not match" "switch gh->ekstranix a /home/u/gh.ekstranix/a"

run_drs "" "" /home/u/gh.mipmip/ook
expect "hip convention" "switch gh->mipmip ook /home/u/gh.mipmip/ook"

run_drs "" "" /home/u/cb.DAWO/DAWO-Sextant
expect "any short" "switch cb->DAWO DAWO-Sextant /home/u/cb.DAWO/DAWO-Sextant"

run_drs "" "" /home/u/mipnix
expect "top-level repo to dirtyrepos" "switch dirtyrepos mipnix /home/u/mipnix"

run_drs "" "" /home/u/gh.ekstranix/a/themes/b
expect "nested repo to dirtyrepos" "switch dirtyrepos b /home/u/gh.ekstranix/a/themes/b"

run_drs "" "" /srv/gh.x/y
expect "outside home to dirtyrepos" "switch dirtyrepos y /srv/gh.x/y"

run_drs "" "" ""
if [ ! -s "$work/log" ]; then echo "ok   empty argument"; else echo "FAIL empty argument"; fail=1; fi

run_hip "" "" dirtyrepos mip.rs /home/u/mip.rs
expect "new session sanitised" "tmux new-session -d -s dirtyrepos -n mip-rs -c /home/u/mip.rs -P -F #{pane_id}"
expect "layout split" "tmux split-window -d -h -l 50% -t %1 -c /home/u/mip.rs -P -F #{pane_id}"
expect "switch sanitised" "tmux switch-client -t =dirtyrepos:mip-rs"

run_hip 1 "hip ook" "gh->mipmip" ook /home/u/gh.mipmip/ook
absent "existing window not re-split" "split-window"
absent "existing window not recreated" "new-window"
expect "existing window switched" "tmux switch-client -t =gh->mipmip:ook"

run_hip 1 "hip" "gh->mipmip" ook /home/u/gh.mipmip/ook
expect "new window in existing session" "tmux new-window -d -t =gh->mipmip -n ook -c /home/u/gh.mipmip/ook -P -F #{pane_id}"

rm -rf "$work"
exit "$fail"
