{ lib, ... }:
{
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;

    settings = {
      font-size = 13;
      window-decoration = "none";
      resize-overlay = "never";

      # Background styling: frosted glass and dark
      background-opacity = lib.mkForce 0.9;
      background-blur = true;

      # Fix for legacy SSH terminal issues
      shell-integration-features = "ssh-env";

      # Reduce mouse scroll speed
      mouse-scroll-multiplier = 0.5;

      # Disable clipboard paste protection
      clipboard-paste-protection = false;

      # Move between split panes with Ctrl + arrow keys
      keybind = [
        "ctrl+arrow_left=goto_split:left"
        "ctrl+arrow_right=goto_split:right"
        "ctrl+arrow_up=goto_split:up"
        "ctrl+arrow_down=goto_split:down"
      ];
    };
  };
}
