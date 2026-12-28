{ config, pkgs, lib, ... }: {

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
      vulkan-loader
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
      vulkan-loader
    ];
  };

  services.xserver = { enable = false; };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;

    #theme = "sddm-astronaut-theme";
  };

  services.desktopManager.plasma6.enable = true;
}
