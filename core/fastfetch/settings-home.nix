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
        "os"
        "host"
        "kernel"
        {
          type = "datetime";
          key = "Date";
          format = "{1}-{3}-{11}";
        }
        {
          type = "datetime";
          key = "Time";
          format = "{14}:{17}:{20}";
        }

        "break"
        "player"
        "media"
      ];
    };
  };
}
