{
  pkgs,
  system,
  options,
  lib,
  config,
  ...
}:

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
    # package = pkgs.internal.monado-git;
  };

  environment.systemPackages = with pkgs; [
    monado
    internal.libsurvive-git # backend for lighthouse tracking
    opencomposite
  ];

  # Monado service overrides:
  systemd.user.services.monado = {
    environment = {
      STEAMVR_LH_ENABLE = "0";
      # LH_HANDTRACKING = "0";
      SURVIVE_GLOBALSCENESOLVER = "0";
      PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES = "1";
    };
    serviceConfig = {
      ExecStart = lib.mkForce (
        lib.getExe (
          pkgs.writeShellScriptBin "start-monado-server" ''
            # The server needs Steam in PATH to open Steam games from the application launcher
            export PATH="${lib.makeBinPath [ options.programs.steam.package ]}:$PATH"
            ${
              # this tall thing exists to avoids a crash in init_epoll in ipc_server_mainloop_linux.c : 187
              if config.services.monado.highPriority then
                "tail -f /dev/null | exec ${config.security.wrapperDir}/monado-service"
              else
                "tail -f /dev/null | exec ${lib.getExe' options.services.monado.package "monado-service"}"
            }
          ''
        )
      );
    };
  };

  # Monado Git
  nixpkgs.overlays = [
    (final: prev: {
      internal = (prev.internal or { }) // {
        monado-git = prev.monado.overrideAttrs (old: {
          version = "git";
          src = prev.fetchFromGitLab {
            domain = "gitlab.freedesktop.org";
            owner = "monado";
            repo = "monado";
            rev = "2069b76b3a66fb5916e3cedae84d9524c1ebab4a";
            sha256 = "sha256-mhNliaQ4ArBjaIt2WmpP4puxAtyMcfOB+i6mc7q8kWA=";
          };
          patches = [ ];
        });
        libsurvive-git = prev.libsurvive.overrideAttrs (old: {
          version = "git";
          src = prev.fetchFromGitHub {
            owner = "collabora";
            repo = "libsurvive";
            fetchSubmodules = true;
            rev = "44b1e2f0cb95e5697bc0b86f58fd8520a813b713";
            hash = "sha256-+2FMtxX12f6NMJVwAv0647Tk7Ytg5aefLgyE7zst984=";
          };
          patches = [ ];
        });
      };
    })
  ];

}
