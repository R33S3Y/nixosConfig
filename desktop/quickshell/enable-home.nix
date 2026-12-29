{ ... }:
{
  programs.quickshell = {
    enable = true;
    configs = {
      config = ./config;
    };
    activeConfig = "config"; # ???
  };
}
