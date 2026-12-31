{
  inputs = {


    # GRANNYOS
    nixpkgs-mama.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-mama-moving.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    #zonnehoed / janine
    nixpkgs-zonnehoed.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixpkgs-2511.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-2505.url = "github:NixOS/nixpkgs/nixos-25.05";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    unstable-hyprland.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    nixos-boot-grannyos.url = "github:mipmip/nixos-boot-grannyos";

    darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-25.11";
    darwin.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:nixos/nixos-hardware";
    nixos-hardware-t2.url = "github:nixos/nixos-hardware";

    ags = {
      url = "github:aylur/ags";
      inputs.nixpkgs.follows = "unstable";
    };

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Track the nixvim release branch matching nixpkgs (26.05); `main` follows
    # nixpkgs-unstable and warns about a version mismatch.
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    pre-commit-hooks.url = "github:cachix/pre-commit-hooks.nix";
    pre-commit-hooks.inputs.nixpkgs.follows = "nixpkgs";

    hm-ricing-mode.url = "github:mipmip/hm-ricing-mode";
    hm-ricing-mode.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:ryantm/agenix";

    bmc.url = "github:wearetechnative/bmc";
    race.url = "github:wearetechnative/race";

    jsonify-aws-dotfiles.url = "github:mipmip/jsonify-aws-dotfiles";
    myhotkeys.url = "github:mipmip/gnome-hotkeys.cr/0.2.7";

    dirty-repo-scanner.url = "github:mipmip/dirty-repo-scanner";
    jjay.url = "github:speclib/jjay";
    teejay.url = "github:mipmip/teejay";
    specgetty.url = "github:speclib/specgetty";
    verynix.url = "github:mipmip/verynix";
    rme.url = "github:mipmip/rme";

    # ragenx: decrypt/rekey agenix secrets with an ssh key held in rbw, without
    # writing the private key to disk. Its agenix follows ours so the two do not
    # pull separate copies of ryantm/agenix.
    ragenx.url = "github:torreirow/ragenx";
    ragenx.inputs.nixpkgs.follows = "nixpkgs";
    ragenx.inputs.agenix.follows = "agenix";

    skull.url = "github:mipmip/skull";
    mip.url = "github:mipmip/mip.rs";
    hypr-network-manager.url = "github:mipmip/hypr-network-manager";
    fred.url = "github:linden-project/fred";
    linny-mcp.url = "github:linden-project/linny-mcp-server/v0.3.0";
    linny-mcp.inputs.nixpkgs.follows = "nixpkgs";
    linden-index.url = "github:linden-project/linden-index/v0.2.0";
    linden-index.inputs.nixpkgs.follows = "nixpkgs";
    startaste.url = "github:mipmip/startaste";
    startaste.inputs.nixpkgs.follows = "nixpkgs";
    ook.url = "github:mipmip/ook";
    ook.inputs.nixpkgs.follows = "nixpkgs";
    hip.url = "github:mipmip/hip";
    beandex.url = "github:speclib/beandex";
    gradient.url = "github:wavelens/gradient/v2.0.1";
    hermes-agent.url = "github:NousResearch/hermes-agent";

    # The two halves of the prefix + M monitoring popup. Both were invoked as
    # `nix run github:mipmip/...` from the smug monitoring session; a popup
    # bound to a key cannot pay for a flake resolution, and a monitor that
    # needs the network up is no use for reporting that the network is down.
    nping.url = "github:mipmip/nping";
    nping.inputs.nixpkgs.follows = "nixpkgs";
    updo.url = "github:mipmip/updo";
    updo.inputs.nixpkgs.follows = "nixpkgs";

    nivis.url = "github:nivis-project/nivis";
    nivis.inputs.nixpkgs.follows = "nixpkgs";

    beans-nvim.url = "github:speclib/beans.nvim";
    beans-nvim.flake = false;

    beans-listmod.url = "github:speclib/beans-listmod";
    beans-listmod.flake = false;

    humanizer.url = "github:blader/humanizer";
    humanizer.flake = false;

    dutch-style-guide.url = "github:lboshuizen/dutch-style-guide";
    dutch-style-guide.flake = false;

    opencode-beans = {
      url = "github:speclib/opencode-beans";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    opencode-openspec-sidepanel = {
      url = "github:speclib/opencode-openspec-sidepanel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blast-flake = {
      url = "github:mipmip/blast-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    opencode-vim-navigation = {
      url = "github:Raaghav-Arya/opencode-vim-navigation";
      flake = false;
    };

    # REMOVE
    aoe.url = "github:njbrake/agent-of-empires";

    studio-mint-v3.url = "git+ssh://git@github.com/mintglasinlood/v3.studio-mint.shop.git";
    studio-mint-v3.inputs.nixpkgs.follows = "nixpkgs";

    # The two static sites. Plain HTML, so no flake of their own: each arrives
    # as a bare store path and flake.nix turns it into a served directory, the
    # same way packages/pimsnel-website is handled.
    studio-mint-apex.url = "git+ssh://git@github.com/mintglasinlood/studio-mint.shop.git";
    studio-mint-apex.flake = false;

    studio-mint-v2.url = "git+ssh://git@github.com/mintglasinlood/v2.studio-mint.shop.git";
    studio-mint-v2.flake = false;

    # Quiqr ChatCMS: the application, and the front page that leads to it. The
    # application is public and carries its own NixOS module; the front page is
    # private, plain HTML, and arrives as a bare store path.
    chatcms.url = "github:quiqr/chatcms-app";
    chatcms.inputs.nixpkgs.follows = "nixpkgs";

    chatcms-www.url = "git+ssh://git@github.com/quiqr/chatcms.eu.git";
    chatcms-www.flake = false;

    nixpkgs-pine64.url = "nixpkgs/dfd82985c273aac6eced03625f454b334daae2e8";
    mobile-nixos = {
      url = "github:nixos/mobile-nixos/efbe2c3c5409c868309ae0770852638e623690b5";
      flake = false;
    };
    home-manager-pine64.url = "github:nix-community/home-manager/release-22.05";

    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/release-24.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm.url = "github:astro/microvm.nix";
    microvm.inputs.nixpkgs.follows = "nixpkgs";

    import-tree.url = "github:vic/import-tree";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    deploy-rs.url = "github:serokell/deploy-rs";
    deploy-rs.inputs.nixpkgs.follows = "nixpkgs";

    nivis-tunnel.url = "github:nivis-project/nivis-tunnel";
    nivis-tunnel.inputs.nixpkgs.follows = "nixpkgs";

  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {

      imports = [
        inputs.flake-parts.flakeModules.modules
        inputs.home-manager.flakeModules.home-manager
        (inputs.import-tree ./modules)
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
      ];

      # Preserve templates
      flake.templates = {
        default = {
          path = ./templates/devshell;
          description = ''
            A minimal flake using flake-parts.
          '';
        };
      };

      # Optional: per-system outputs (formatter, devShells, etc.)
      perSystem = { system, pkgs, ... }:
        let
          pkgs-unstable = import inputs.unstable {
            inherit system;
            config.allowUnfree = true;
          };

          nixvimLib = inputs.nixvim.lib.${system};
          nixvim' = inputs.nixvim.legacyPackages.${system};
          pkgs-nixvim = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          nixvimModule = {
            pkgs = pkgs-nixvim;
            module = {
              imports = [
                (inputs.import-tree ./packages/mipvim/config)
              ];
            };
            extraSpecialArgs = {
              inherit inputs;
              mipColors = import ./lib/colors.nix;
            };
          };

          mipbar-astalPackages = with inputs.ags.packages.${system}; [
            io
            astal4
            hyprland
            network
            battery
            tray
            wireplumber
            bluetooth
          ];

          mipbar-extraPackages = mipbar-astalPackages ++ [
            pkgs-unstable.libadwaita
            pkgs-unstable.libsoup_3
          ];

          ssh-key-state = pkgs-unstable.writeShellScriptBin "ssh-key-state"
            (builtins.readFile ./packages/ssh-key-state/ssh-key-state.sh);

          hip-tmux-switch = pkgs.writeShellScriptBin "hip-tmux-switch" (''
            export TMUX_CMD=${pkgs.tmux}/bin/tmux
          '' + builtins.readFile ./packages/tmux-switch/hip-tmux-switch.sh);

          drs-switch = pkgs.writeShellScriptBin "drs-switch" (''
            export TMUX_CMD=${pkgs.tmux}/bin/tmux
            export HIP_TMUX_SWITCH=${hip-tmux-switch}/bin/hip-tmux-switch
          '' + builtins.readFile ./packages/tmux-switch/drs-switch.sh);

          drs-open = pkgs.writeShellScriptBin "drs-open" (''
            export TMUX_CMD=${pkgs.tmux}/bin/tmux
            export DRS_SWITCH=${drs-switch}/bin/drs-switch
            export PATH=${pkgs.lib.makeBinPath [ pkgs.coreutils pkgs.jq pkgs.procps pkgs.libnotify ]}:$PATH
          '' + builtins.readFile ./packages/tmux-switch/drs-open.sh);
        in
        {
          packages.mipvim = nixvim'.makeNixvimWithModule nixvimModule;
          checks.mipvim = nixvimLib.check.mkTestDerivationFromNixvimModule nixvimModule;

          packages.ssh-key-state = ssh-key-state;
          packages.hip-tmux-switch = hip-tmux-switch;
          packages.drs-switch = drs-switch;
          packages.drs-open = drs-open;

          checks.tmux-switch = pkgs.runCommand "tmux-switch-tests"
            {
              nativeBuildInputs = [
                pkgs.bash
                pkgs.coreutils
                pkgs.gnugrep
                pkgs.gnused
                pkgs.jq
              ];
              src = ./packages/tmux-switch;
            }
            ''
              cp -r $src ./tmux-switch
              cd ./tmux-switch
              bash ./test.sh
              touch $out
            '';

          checks.tmux-status = pkgs.runCommand "tmux-status-tests"
            {
              nativeBuildInputs = [
                pkgs.bash
                pkgs.coreutils
                pkgs.gawk
                pkgs.gnugrep
              ];
              src = ./packages/tmux-status;
              sshKeyState = ./packages/ssh-key-state/ssh-key-state.sh;
            }
            ''
              cp -r $src ./tmux-status
              cp $sshKeyState ./ssh-key-state.sh
              cd ./tmux-status
              SSH_KEY_STATE_SCRIPT=$PWD/../ssh-key-state.sh bash ./test.sh
              touch $out
            '';

          # Unit tests for mipbar's pure helpers. widget/displays.ts imports
          # nothing from GTK or AGS precisely so its arithmetic (scale snapping,
          # mode deduplication, density) can be tested headless: esbuild strips
          # the types, node runs the result.
          checks.mipbar-displays = pkgs.runCommand "mipbar-displays-tests"
            {
              nativeBuildInputs = [ pkgs.esbuild pkgs.nodejs ];
              src = ./packages/mipbar;
            }
            ''
              cp -r $src/. ./mipbar
              esbuild --bundle ./mipbar/widget/displayInfo.test.ts \
                --outfile=./tests.js --platform=node --log-level=warning
              node ./tests.js
              touch $out
            '';

          checks.mipbar-camera = pkgs.runCommand "mipbar-camera-tests"
            {
              nativeBuildInputs = [ pkgs.esbuild pkgs.nodejs ];
              src = ./packages/mipbar;
            }
            ''
              cp -r $src/. ./mipbar
              esbuild --bundle ./mipbar/widget/cameraUsers.test.ts \
                --outfile=./tests.js --platform=node --log-level=warning
              node ./tests.js
              touch $out
            '';

          checks.mipbar-icon-buttons = pkgs.runCommand "mipbar-icon-buttons-tests"
            {
              nativeBuildInputs = [ pkgs.esbuild pkgs.nodejs ];
              src = ./packages/mipbar;
            }
            ''
              cp -r $src/. ./mipbar
              esbuild --bundle ./mipbar/widget/iconButtons.test.ts \
                --outfile=./tests.js --platform=node --log-level=warning
              node ./tests.js
              touch $out
            '';

          checks.mipbar-dirty-repos = pkgs.runCommand "mipbar-dirty-repos-tests"
            {
              nativeBuildInputs = [ pkgs.esbuild pkgs.nodejs ];
              src = ./packages/mipbar;
            }
            ''
              cp -r $src/. ./mipbar
              esbuild --bundle ./mipbar/widget/dirtyRepoStatus.test.ts \
                --outfile=./tests.js --platform=node --log-level=warning
              node ./tests.js
              touch $out
            '';

          checks.mipbar-last-notification =pkgs.runCommand "mipbar-last-notification-tests"
            {
              nativeBuildInputs = [ pkgs.esbuild pkgs.nodejs ];
              src = ./packages/mipbar;
            }
            ''
              cp -r $src/. ./mipbar
              esbuild --bundle ./mipbar/state/notification.test.ts \
                --outfile=./tests.js --platform=node --log-level=warning
              node ./tests.js
              touch $out
            '';

          devShells.default = pkgs.mkShell {
            buildInputs = [
              (inputs.ags.packages.${system}.default.override {
                extraPackages = mipbar-extraPackages;
              })
            ];
          };

          packages.mipbar = pkgs-unstable.stdenv.mkDerivation {
            name = "mipbar";
            src = ./packages/mipbar;

            nativeBuildInputs = with pkgs-unstable; [
              wrapGAppsHook3
              gobject-introspection
              librsvg # rsvg-convert: rasterize device SVGs to PNG at build time
              inputs.ags.packages.${system}.default
            ];

            buildInputs = mipbar-extraPackages ++ [ pkgs-unstable.gjs ];

            installPhase = ''
              runHook preInstall

              mkdir -p $out/bin
              mkdir -p $out/share
              cp -r * $out/share

              # Tests are a build-time check (checks.mipbar-displays), not part
              # of the shipped bundle.
              rm -f $out/share/widget/*.test.ts
              rm -f $out/share/state/*.test.ts

              # Rasterize device illustrations to PNG so the runtime never needs
              # an SVG pixbuf loader. deviceImage() loads these from $SRC/assets.
              for svg in $out/share/assets/*.svg; do
                rsvg-convert -w 116 -h 84 "$svg" -o "''${svg%.svg}.png"
              done

              ags bundle app.ts $out/bin/mipbar \
                -d "SRC='$out/share'" \
                -d "ASKPASS='${pkgs-unstable.lxqt.lxqt-openssh-askpass}/bin/lxqt-openssh-askpass'" \
                -d "SSH_KEY_STATE='${ssh-key-state}/bin/ssh-key-state'"

              ln -s ${pkgs-unstable.lxqt.lxqt-openssh-askpass}/bin/lxqt-openssh-askpass $out/bin/askpass

              runHook postInstall
            '';
          };

          packages.pimsnel-website = pkgs.runCommand "pimsnel-website" {} ''
            mkdir -p $out
            cp -r ${./packages/pimsnel-website}/* $out/
          '';

          # The two static Studio MINT sites. Their inputs are `flake = false`,
          # so the whole repository is the store path: without the `rm` the
          # README would be served next to index.html.
          packages.studio-mint-apex = pkgs.runCommand "studio-mint-apex" {} ''
            mkdir -p $out
            cp -r ${inputs.studio-mint-apex}/* $out/
            rm -f $out/README.md
          '';

          packages.studio-mint-v2 = pkgs.runCommand "studio-mint-v2" {} ''
            mkdir -p $out
            cp -r ${inputs.studio-mint-v2}/* $out/
            rm -f $out/README.md
          '';

          # The ChatCMS front page, the same way: a repository of plain files,
          # minus the two that are about the repository rather than the site.
          packages.chatcms-www = pkgs.runCommand "chatcms-www" {} ''
            mkdir -p $out
            cp -r ${inputs.chatcms-www}/* $out/
            rm -f $out/README.md $out/NOTICE
          '';

            # Lint Text generated by AI
            packages.prose-lint = pkgs.runCommand "prose-lint" { } ''
            mkdir -p $out/bin
            {
              echo '#!${pkgs.python3}/bin/python3'
              cat ${./packages/prose-lint/prose_lint.py}
            } > $out/bin/prose-lint
            substituteInPlace $out/bin/prose-lint \
              --replace-fail '@FILLER_WORDS@' '${./packages/prose-lint/filler-words.json}'
            chmod +x $out/bin/prose-lint
          '';

          checks.prose-lint = pkgs.runCommand "prose-lint-tests"
            {
              nativeBuildInputs = [ pkgs.python3 ];
              src = ./packages/prose-lint;
            }
            ''
              cp -r $src/. ./prose-lint
              cd ./prose-lint
              python3 test_prose_lint.py
              touch $out
            '';
        };
    };
}
