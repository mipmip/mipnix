{ pkgs, proseLint }:
pkgs.writeShellApplication {
  name = "vibe-prose-lint-hook";
  runtimeInputs = with pkgs; [ coreutils jq ];
  text = ''
    payload=$(cat)
    path=$(printf '%s' "$payload" | jq -r '.tool_input.path // .tool_input.file_path // empty')
    if [ -z "$path" ] || [ ! -f "$path" ]; then
      exit 0
    fi
    exec ${proseLint}/bin/prose-lint "$path"
  '';
}
