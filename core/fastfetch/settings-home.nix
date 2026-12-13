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
          type = "command";
          key = "Uptime";
          text = "echo \"$(uptime | sed 's/.*up \\([^,]*\\),.*/\\1/') as of $(date '+%H:%M')\"";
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
        {
          type = "Media";
          result = {
            player = {
              name = "strawberry";
              id = "strawberry";
              url = "";
            };
          };
        }

        "break"

        "Colors"
      ];
    };
  };
}
