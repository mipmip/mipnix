{ inputs, ... } : {
  flake.modules.homeManager.dev-vcs-tangled = { unstable, ... }: {
    home.packages = [
      unstable.tangled-cli
    ];
  };
}
