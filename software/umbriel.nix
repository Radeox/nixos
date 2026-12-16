{ pkgs, lib, ... }:
{
  # Enable Umbriel (also configures xdg-desktop-portal-umbriel and display manager session)
  programs.umbriel.enable = true;

  # Built-in XWayland support requires Xwayland on PATH
  environment.systemPackages = [
    pkgs.xwayland
  ];

  # Enable Umbriel GNOME keyring
  security.pam.services.umbriel.enableGnomeKeyring = true;

  # XDG Desktop Portals (programs.umbriel adds xdg-desktop-portal-umbriel and gtk)
  xdg.portal = {
    enable = true;
    extraPortals = [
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

      umbriel = {
        default = lib.mkForce [
          "umbriel"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
          "luciole"
          "gtk"
        ];
      };
    };
  };
}
