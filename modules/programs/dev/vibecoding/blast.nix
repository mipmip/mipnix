{ inputs, ... } : {
  flake.modules.homeManager.vibecoding-blast = { pkgs, ... }: {
    home.packages = [
      inputs.blast-flake.packages.${pkgs.stdenv.hostPlatform.system}.blast
    ];
  };
}
