{ builtins, ... }:
{
  programs.bash = {
    bashrcExtra = builtins.readFile ./deploy.sh;
  };
}
