{ config, pkgs, ... }: {
  systemd = {
    services = {
      mounts = {
        enable = false;
        wantedBy = [ "multi-user.target" ];
        description = "Drives and Volume Mounter";
        path = [ pkgs.util-linux pkgs.coreutils ];

        serviceConfig = {
          ExecStart = "${pkgs.bash}/bin/bash /system/scripts/mounts.sh";
          ProtectHome = false;
          ProtectSystem = false;
        };
      };
    };
  };
  services.udisks2.enable = true;
}
