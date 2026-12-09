{ ... }:
{
  flake.modules.nixos.dapperehaan = { ... }:
  {
    services.vsftpd = {
      enable = true;
      localUsers = true;
      writeEnable = true;
      userlistEnable = true;
      userlistDeny = false;
      userlist = [ "pim" ];
      extraConfig = ''
        local_umask=022
        pasv_min_port=50000
        pasv_max_port=50100
      '';
    };

    security.pam.services.vsftpd = { };

    systemd.tmpfiles.rules = [
      "d /home/pim/Work/Scanner 0755 pim users -"
    ];
  };
}
