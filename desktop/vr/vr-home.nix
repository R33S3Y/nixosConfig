{
  pkgs,
  system,
  lib,
  ...
}:
{
  home.file = {
    ".config/openxr/1/active_runtime.json".source = "${pkgs.monado}/share/openxr/1/openxr_monado.json";

    ".local/share/Steam/steamapps/common/SteamVR/steamxr_linux64.json".source =
      "${pkgs.monado}/share/openxr/1/openxr_monado.json";
    ".local/share/Steam/steamapps/common/SteamVR/active_runtime.json".source =
      "${pkgs.monado}/share/openxr/1/openxr_monado.json";

    # Allows you to enable hand tracking without monado crashing
    ".local/share/monado/hand-tracking-models".source = pkgs.fetchgit {
      url = "https://gitlab.freedesktop.org/monado/utilities/hand-tracking-models";
      sha256 = "x/X4HyyHdQUxn3CdMbWj5cfLvV7UyQe1D01H93UCk+M=";
      fetchLFS = true;
    };

    #open vr
    ".config/openvr/openvrpaths.vrpath".text = lib.toJSON {
      config = [ "/home/${system.user}/.local/share/Steam/config" ];
      external_drivers = null;
      jsonid = "vrpathreg";
      log = [ "/home/${system.user}/.local/share/Steam/logs" ];
      runtime = [ "${pkgs.opencomposite}/lib/opencomposite" ];
    };
  };

  # Run fastfetch on terminal startup
  programs.bash = {
    bashrcExtra = ''
      vr() {
        if [ $# -eq 0 ]; then
          wayvr
          return
        fi
        for arg in "$@"; do
          case $arg in
            -g) wayvr ;;
            -r)
            echo "restarting monado..."
            systemctl restart monado.service --user
            wayvr ;;
            -s)
            echo "stopping monado..."
            systemctl stop monado.service --user ;;
            *) echo "unknown option. try -g (go), -r (restart) or -s (stop)" ;;
          esac
        done
      }
    '';
  };
}
