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

run_hip 1 "hip ook" "gh->mipmip" ook /home/u/gh.mipmip/ook
absent "no client named by default" "switch-client -c"

export TMUX_SWITCH_CLIENT=/dev/pts/3
run_drs $'@7 /home/u/mipnix\n' "" /home/u/mipnix
expect "named client, open window" "tmux switch-client -c /dev/pts/3 -t @7"
run_hip 1 "ook" "gh->mipmip" ook /home/u/gh.mipmip/ook
expect "named client, convention window" "tmux switch-client -c /dev/pts/3 -t =gh->mipmip:ook"
unset TMUX_SWITCH_CLIENT

same() {
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected '$2', got '$3'"; fail=1; fi
}

export TMUX_SWITCH_PRINT=1
same "print open window" "@7" "$(run_drs $'@7 /home/u/mipnix\n' "" /home/u/mipnix)"
absent "print open window does not switch" "switch-client"
same "print new window" "=gh->mipmip:ook" "$(run_hip "" "" "gh->mipmip" ook /home/u/gh.mipmip/ook)"
absent "print new window does not switch" "switch-client"
expect "print new window still creates it" "tmux new-session -d -s gh->mipmip -n ook -c /home/u/gh.mipmip/ook -P -F #{pane_id}"
unset TMUX_SWITCH_PRINT

bin="$work/bin"
mkdir -p "$bin" "$work/a repo"

stub() {
  printf '#!%s\n' "$BASH" > "$bin/$1"
  cat >> "$bin/$1"
  chmod +x "$bin/$1"
}

stub tmux <<'STUB'
echo "tmux $*" >> "$LOG"
echo "socket $TMUX_TMPDIR" >> "$LOG"
case "$1" in
  list-clients) [ -n "$CLIENTS" ] || exit 1; printf '%s\n' "$CLIENTS" ;;
esac
STUB
stub ps <<'STUB'
case "${!#}" in
  101) echo " 100" ;;
  201) echo " 200" ;;
  *) echo " 1" ;;
esac
STUB
stub hyprctl <<'STUB'
case "$1" in
  clients) printf '%s\n' "$WINDOWS_JSON" ;;
  activeworkspace) echo '{"id":5}' ;;
  *) echo "hyprctl $*" >> "$LOG" ;;
esac
STUB
stub hypr-exec <<'STUB'
echo "hypr-exec $*" >> "$LOG"
STUB
stub notify-send <<'STUB'
echo "notify $*" >> "$LOG"
STUB
stub drs-switch <<'STUB'
echo "drs-switch client=${TMUX_SWITCH_CLIENT:-} print=${TMUX_SWITCH_PRINT:-} $*" >> "$LOG"
[ -z "${TMUX_SWITCH_PRINT:-}" ] || echo "@7"
exit "${SWITCH_RC:-0}"
STUB

run_open() {
  : > "$work/log"
  clients="$1"; windows="$2"; shift 2
  env -u TMUX_TMPDIR PATH="$bin:$PATH" LOG="$work/log" CLIENTS="$clients" WINDOWS_JSON="$windows" \
    XDG_RUNTIME_DIR=/run/user/7 SHELL=/bin/fish TMUX_CMD="$bin/tmux" DRS_SWITCH="$bin/drs-switch" \
    bash "$here/drs-open.sh" "$@" 2>/dev/null
  rc=$?
}

win() { printf '{"address":"%s","pid":%s,"title":"%s","workspace":{"id":%s,"name":"%s"}}' "$@"; }

repo="$work/a repo"

run_open "10 101 /dev/pts/1 one" "[$(win 0xa 100 one 2 2)]" "$repo"
expect "local client switched" "drs-switch client=/dev/pts/1 print= $repo"
expect "terminal focused with its workspace" 'hyprctl eval hl.dispatch(hl.dsp.focus({ workspace = 2 })) hl.dispatch(hl.dsp.focus({ window = "address:0xa" }))'
expect "socket directory filled in" "socket /run/user/7"
absent "local client opens no terminal" "hypr-exec"

run_open $'10 101 /dev/pts/1 one\n20 201 /dev/pts/2 two' "[$(win 0xa 100 one 2 2),$(win 0xb 200 two 3 3)]" "$repo"
expect "most recent client switched" "drs-switch client=/dev/pts/2 print= $repo"
absent "other client left alone" "client=/dev/pts/1"

run_open "10 101 /dev/pts/1 two words" "[$(win 0xa 100 one 2 2),$(win 0xb 100 "two words" 3 3)]" "$repo"
expect "shared pid resolved by title" 'hyprctl eval hl.dispatch(hl.dsp.focus({ workspace = 3 })) hl.dispatch(hl.dsp.focus({ window = "address:0xb" }))'

run_open "10 101 /dev/pts/1 other" "[$(win 0xa 100 one 2 2),$(win 0xb 100 two 3 3)]" "$repo"
expect "shared pid without title match uses first" 'hyprctl eval hl.dispatch(hl.dsp.focus({ workspace = 2 })) hl.dispatch(hl.dsp.focus({ window = "address:0xa" }))'

run_open "10 101 /dev/pts/1 one" "[$(win 0xa 100 one -98 special:minimized)]" "$repo"
expect "minimized terminal brought here" 'hyprctl eval hl.dispatch(hl.dsp.window.move({ workspace = 5, window = "address:0xa" })) hl.dispatch(hl.dsp.focus({ window = "address:0xa" }))'

run_open $'30 301 /dev/pts/9 ssh\n10 101 /dev/pts/1 one' "[$(win 0xa 100 one 2 2)]" "$repo"
expect "ssh client skipped for local one" "drs-switch client=/dev/pts/1 print= $repo"

run_open "30 301 /dev/pts/9 ssh" "[$(win 0xa 100 one 2 2)]" "$repo"
absent "ssh client not switched" "drs-switch"
got="$(sed -n 's/^hypr-exec ghostty -e //p' "$work/log")"
eval "argv=($got)"
same "terminal runs a login shell" "/bin/fish -l -c" "${argv[0]:-} ${argv[1]:-} ${argv[2]:-}"
eval "inner=(${argv[3]:-})"
same "path with a space survives quoting" "$repo" "${inner[3]:-}"

run_open "" "[]" "$repo"
expect "no server asks for clients once" "tmux list-clients -F #{client_activity} #{client_pid} #{client_name} #{T:set-titles-string}"
if grep -q "^hypr-exec ghostty -e" "$work/log"; then echo "ok   no server opens a terminal"; else echo "FAIL no server opens a terminal"; fail=1; fi

run_open "" "[]" --attach "$repo"
expect "attach asks for the target" "drs-switch client= print=1 $repo"
expect "attach to the target" "tmux attach-session -t @7"

run_open "" "[]" "$work/gone"
same "missing directory fails" 1 "$rc"
expect "missing directory reported" "notify -a drs-open Could not open repo Directory not found: $work/gone"
absent "missing directory leaves tmux alone" "tmux "

export SWITCH_RC=1
run_open "10 101 /dev/pts/1 one" "[$(win 0xa 100 one 2 2)]" "$repo"
same "failed switch fails" 1 "$rc"
expect "failed switch reported" "notify -a drs-open Could not open repo tmux could not open $repo"
unset SWITCH_RC

rm -rf "$work"
exit "$fail"
