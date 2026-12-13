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
          type = "command";
          key = "Uptime";
          text = "echo \"$(awk '{s=int($1); d=int(s/86400); h=int((s%86400)/3600); m=int((s%3600)/60); o=\"\"; if(d>0) o=d (d==1?\" day\":\" days\"); if(h>0) o=o (o?\" \":\"\") h (h==1?\" hour\":\" hours\"); o=o (o?\" & \":\"\") m (m==1?\" min\":\" mins\"); print o}' /proc/uptime) as of $(date)\"";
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
