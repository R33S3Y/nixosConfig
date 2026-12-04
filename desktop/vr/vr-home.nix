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
            -la)
            echo "waking lighthouses ..."
            svrbsctl discover -t 2 | awk -F'=' '{print $1}' | xargs -r svrbsctl set power awake && sleep 20 ;;
            -ls)
            echo "sleeping lighthouses ..."
            svrbsctl discover -t 2 | awk -F'=' '{print $1}' | xargs -r svrbsctl set power awake && sleep 20  ;;
            -h)
            echo "This (vr) is a bash function, that acts functionally an allis to some long commands. So you don't have to remember them."
            echo ""
            echo "it has the following options:"
            echo " -g (go) (default) starts wayvr and monado"
            echo " -r (restart) restarts monado then runs wayvr"
            echo " -s (stop) stops monado which will also crash wayvr if running"
            echo ""
            echo " -la (lighthouse awake) tries to wake up lighthouses."
            echo " -ls (lighthouse sleeping) tries to put the lighthouse to sleep."

            ;;
            *) echo "unknown option. try vr -h for options" ;;
          esac
        done
      }
    '';
  };
}
