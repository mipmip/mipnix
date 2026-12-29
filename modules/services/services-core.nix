{
  flake.modules.nixos.services-core = { config, pkgs, lib, options, ... }: {

    services.openssh.enable = true;
    services.cron.enable = true;
    services.journald = if options.services.journald ? settings
      then { settings.Journal.SystemMaxUse = "100M"; }
      else { extraConfig = "SystemMaxUse=100M"; };

  };
}
