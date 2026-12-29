{
inputs,
...
}:
{
  flake.modules.homeManager.pim-hip = { lib, pkgs, ... }:
    let
      hip-tmux-switch = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.hip-tmux-switch;

      # Reproduces the current working ~/.config/hip/config.yaml verbatim,
      # except the multiplex switch_command, which points at the wrapper above
      # by store path (hermetic — no PATH dependency).
      hipConfig = {
        base_dir = "~";
        clone_pattern_tpl = "{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}";
        search_strategy= "substring";
        # Clone colocated: `jj git clone --colocate`, so a real top-level .git
        # remains and `hip sync` plus every git tool keep working on the checkout.
        clone_vcs = "jj";
        providers = [
          {
            name = "github";
            type = "github";
            short = "gh";
            username = "mipmip";
            web_url = "https://github.com";
            clone_protocol = "ssh";
            auth = {
              cli = "gh";
              env = "HIP_GITHUB_TOKEN";
            };
            all_owners = true;
            include_archived = false;
            include_forks = true;
          }
          {
            name = "tangled-mipmip";
            type = "tangled";
            short = "tg";
            username = "mipmip.tngl.sh";
            auth = {
              cli = "tangled";
              env = "HIP_TANGLED_TOKEN";
            };
          }
          {
            name = "tangled-mipselaer";
            type = "tangled";
            short = "tgm";
            username = "mipselaer.bsky.social";
          }
        ];

        default_mode = "management";
        modes = {
          management = {
            header = [ "breadcrumb" ];
            footer = [ "filter" "facet_status" "status_message" "position_indicator" "action_menu" ];
          };
          multiplex = {
            header = [ ];
            footer = [ "switch_hint" "filter" ];
            switch_command =
              "'${hip-tmux-switch}/bin/hip-tmux-switch' '{{if .Collection}}col->{{.Collection}}{{else}}{{.Short}}->{{.OwnerLower}}{{end}}' '{{.Repo}}' '{{.Target}}'";
          };
        };
      };
    in
    {
      home.packages = [
        inputs.hip.packages."${pkgs.stdenv.hostPlatform.system}".default
      ];

      xdg.configFile."hip/config.yaml".source =
        (pkgs.formats.yaml { }).generate "hip-config.yaml" hipConfig;
    };
}
