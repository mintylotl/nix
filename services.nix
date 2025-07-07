{ config, pkgs, ... }: {
  systemd = {
    services = {
      mounts = {
        enable = true;
        wantedBy = [ "multi-user.target" ];
        description = "Drives and Volume Mounter";
        path = [ pkgs.util-linux pkgs.coreutils ];

        serviceConfig = {
          ExecStart = "${pkgs.bash}/bin/bash /system/scripts/mounts.sh";
          ProtectHome = false;
          ProtectSystem = false;
        };
      };

      sys-init = {
        enable = true;
        #after = [ "mounts.service" ];
        wantedBy = [ "multi-user.target" ];
        description = "System Initializer";
        path = [ pkgs.util-linux pkgs.coreutils pkgs.kmod ];

        serviceConfig = {
          ExecStart = "${pkgs.bash}/bin/bash /system/scripts/init.sh";
          ProtectHome = false;
          ProtectSystem = false;
        };
      };
    };
  };
  services.udisks2.enable = true;
}
