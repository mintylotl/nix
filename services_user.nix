{ config, pkgs, lib, ... }:
let HOME = "/home/panda";
in {
  systemd = {
    user.enable = true;
    #user.startServices = "sd-switch";

    user.sessionVariables = {
      #PATH =
      #  "/run/current-system/sw/bin:/home/jwm/.emacs.d/bin:/home/jwm/.scripts/scripts/nginxHtml:$PATH";
    };

    user.services = { };
  };
}
