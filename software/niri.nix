{ pkgs, lib, ... }:
{
  # Enable Niri
  programs.niri.enable = true;

  # Enable Niri GNOME keyring
  security.pam.services.niri.enableGnomeKeyring = true;

  # XDG Desktop Portals
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-wlr
      pkgs.xdg-desktop-portal-gtk
      pkgs.luciole
    ];

    config = {
      common = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "luciole" ];
      };

      gamescope = {
        default = [ "gtk" ];
      };

      niri = {
        default = lib.mkForce [
          "wlr"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "luciole" ];
      };
    };
  };
}
