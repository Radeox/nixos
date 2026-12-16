{ ... }:
{
  imports = [
    ../skills
    ./ghostty.nix
    ./git.nix
    ./herdr.nix
    ./neovim.nix
    ./umbriel.nix
    ./noctalia.nix
    ./programs.nix
    ./shell.nix
    ./theme.nix
    ./xdg.nix
  ];

  # Enable Home Manager
  programs.home-manager.enable = true;

  # Home configuration
  home = {
    username = "radeox";
    homeDirectory = "/home/radeox";
    stateVersion = "26.05";
  };
}
