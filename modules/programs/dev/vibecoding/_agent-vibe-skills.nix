# Renders the shared _agent-commands.nix entries as Vibe skills. Vibe skill
# names must match ^[a-z0-9]+(-[a-z0-9]+)*$ (no colons), so mip:ship becomes
# mip-ship. Vibe has no $ARGUMENTS interpolation: when a user types
# /mip-ship some args, the skill body is appended to the user message and
# "some args" stays as the message text. The replacement sentence tells the
# model where to find its arguments.
{ lib }:

let
  commands = import ./_agent-commands.nix;

  # "mip:ship" -> "mip-ship"
  vibeName = name: lib.replaceStrings [ ":" ] [ "-" ] name;

  # Split "---\n<yaml>\n---\n<body>" into (frontmatter, body).
  splitFrontmatter = text:
    let
      parts = lib.splitString "---" text;
      # parts: [ "" or leading ws, frontmatter yaml, rest (body) ]
    in
    {
      yaml = lib.trim (lib.elemAt parts 1);
      body = lib.concatStringsSep "---" (lib.tail (lib.tail parts));
    };

  # Pull the description value out of simple "key: value" frontmatter lines.
  extractDescription = yaml:
    let
      line = lib.findFirst (l: lib.hasPrefix "description:" (lib.trim l)) null
        (lib.splitString "\n" yaml);
    in
    if line == null then "" else lib.trim (lib.removePrefix "description:" (lib.trim line));

  argumentsNote = "The user's arguments are the message text that follows this skill body.";

  renderSkill = name: text:
    let
      parsed = splitFrontmatter text;
      description = extractDescription parsed.yaml;
      body = lib.replaceStrings [ "$ARGUMENTS" ] [ argumentsNote ] parsed.body;
    in
    ''
      ---
      name: ${vibeName name}
      description: ${description}
      user-invocable: true
      ---
      ${body}
    '';
in

# Re-key with hyphenated names so the caller can use them as directory paths.
lib.mapAttrs' (name: text: lib.nameValuePair (vibeName name) (renderSkill name text)) commands
