{ ... }:
{
  # Run fastfetch on terminal startup
  programs.bash = {
    enable = true;

    bashrcExtra = ''
      # Only run fastfetch for interactive, non-SSH shells
      if [[ $- == *i* && -z "$SSH_CONNECTION" ]]; then
        fastfetch
      fi
    '';
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      general = {
        playerName = "strawberry";
      };
      logo = {
        source = "NixOS";
        padding = {
          right = 1;
        };
      };
      display = {
        size = {
          binaryPrefix = "si";
        };
        color = {
          #keys = "blue";
          title = "light_blue";
        };
        separator = ": ";
      };
      modules = [
        "title"
        "separator"
        "os"
        "kernel"
        {
          type = "custom";
          key = "Uptime";
          format = "{{ Uptime } as of {{ Datetime }";
        }

        "break"

        "CPU"
        "GPU"
        "Memory"
        "Disk"

        "break"

        "wm"
        "Terminal"
        "Shell"
        "Packages"
        "Media"

        "break"

        "Colors"
      ];
    };
  };
}
