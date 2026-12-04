{
  pkgs,
  system,
  lib,
  ...
}:
let
  svrbsctlExe = lib.getExe pkgs.internal.svrbsctl;
  awkExe = lib.getExe pkgs.gawk;
  sedExe = lib.getExe pkgs.gnused;
  xargsExe = lib.getExe' pkgs.findutils "xargs";
in
{

  # hardware stuff
  hardware.steam-hardware.enable = true;
  services.udev.packages = [ pkgs.monado ];

  users.users.${system.user}.extraGroups = [
    "plugdev"
    "input"
  ];

  environment.sessionVariables = {
    # Here so you don't need to add this to every game you launch
    PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES = "1";
    # technically, not need but why take chances
    XR_RUNTIME_JSON = "/home/${system.user}/.config/openxr/1/active_runtime.json";
    VR_OVERRIDE = "${pkgs.opencomposite}/lib/opencomposite";
    PRESSURE_VESSEL_FILESYSTEMS_RW = "/home/reese/.config/openxr/1/active_runtime.json";
  };

  services.monado = {
    enable = true;
    defaultRuntime = true;
    highPriority = true;
  };

  environment.systemPackages = with pkgs; [
    libsurvive # backend for lighthouse tracking
    opencomposite
    wayvr
    internal.svrbsctl
  ];

  # Monado service overrides:
  systemd.user.services.monado = {
    environment = {
      STEAMVR_LH_ENABLE = "0";
      # LH_HANDTRACKING = "0";
      SURVIVE_GLOBALSCENESOLVER = "0";
      PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES = "1";
    };

    # makes it so the lighthouses to spin up with monado
    preStart = "${svrbsctlExe} discover -t 2 | ${awkExe} -F'=' '{print $1}' | ${sedExe} 'N;s/\n/ /' | echo"; # | ${xargsExe} ${svrbsctlExe} set power awake | sleep 20";

    # makes it so the lighthouses will spin down with monado
    postStop = "${svrbsctlExe} discover -t 2 | ${awkExe} -F'=' '{print $1}' | ${sedExe} 'N;s/\n/ /' | echo"; # | ${xargsExe} ${svrbsctlExe} set power sleeping";
  };

  nixpkgs.overlays = [
    (final: prev: {
      internal = (prev.internal or { }) // {

        svrbsctl = prev.rustPlatform.buildRustPackage {
          pname = "svrbsctl";
          version = "unstable-2026-09-15";

          src = prev.fetchFromGitHub {
            owner = "chenxiaolong";
            repo = "svrbsctl";
            rev = "179f07f91d30a7507a35ad6384550aee21aa265a";
            hash = "sha256-L6oTHyWNQUGahXYZKuzb9pM5x92Rpb9vIzq9HUW+9Rs=";
          };

          cargoLock = {
            lockFile = "${
              prev.fetchFromGitHub {
                owner = "chenxiaolong";
                repo = "svrbsctl";
                rev = "179f07f91d30a7507a35ad6384550aee21aa265a";
                hash = "sha256-L6oTHyWNQUGahXYZKuzb9pM5x92Rpb9vIzq9HUW+9Rs=";
              }
            }/Cargo.lock";
          };

          nativeBuildInputs = [ prev.pkg-config ];
          buildInputs = [ prev.dbus ];

          meta = with lib; {
            description = "Control the operating state of SteamVR 2.0 Base Stations";
            homepage = "https://github.com/chenxiaolong/svrbsctl";
            license = licenses.gpl3Only;
            mainProgram = "svrbsctl";
          };
        };
      };
    })
  ];
}
