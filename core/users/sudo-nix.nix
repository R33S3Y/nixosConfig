{
  lib,
  config,
  system,
  ...
}:
let
  systemPath = "/nix/store/*-nixos-system-${system.host}-*";
  sh = ''/bin/sh -c exec /usr/bin/env -i PATH\="''${PATH-}"'';
  sudoRules = lib.mapAttrsToList (name: value: {
    users = [ name ];
    commands = [ "ALL" ];
  }) (lib.filterAttrs (name: value: value.access.canSudo) config.services.internal.users);
  deployRules = lib.mapAttrsToList (name: value: {
    users = [ name ];
    commands = [
      {
        command = ''${sh} "$@" sh nix-env -p /nix/var/nix/profiles/system --set ${systemPath}'';
        options = [ "NOPASSWD" ];
      }
      {
        command = ''${sh} LOCALE_ARCHIVE\="''${LOCALE_ARCHIVE-}" NIXOS_NO_CHECK\="''${NIXOS_NO_CHECK-}" NIXOS_INSTALL_BOOTLOADER\=0 "$@" sh systemd-run -E LOCALE_ARCHIVE -E NIXOS_INSTALL_BOOTLOADER -E NIXOS_NO_CHECK --collect --no-ask-password --pipe --quiet --service-type\=exec --unit\=nixos-rebuild-switch-to-configuration ${systemPath}/bin/switch-to-configuration switch'';
        options = [ "NOPASSWD" ];
      }
      {
        command = ''${sh} LOCALE_ARCHIVE\="''${LOCALE_ARCHIVE-}" NIXOS_NO_CHECK\="''${NIXOS_NO_CHECK-}" NIXOS_INSTALL_BOOTLOADER\=0 "$@" sh systemd-run -E LOCALE_ARCHIVE -E NIXOS_INSTALL_BOOTLOADER -E NIXOS_NO_CHECK --collect --no-ask-password --quiet --service-type\=exec --unit\=nixos-rebuild-switch-to-configuration --wait --verbose --output\=cat ${systemPath}/bin/switch-to-configuration switch'';
        options = [ "NOPASSWD" ];
      }
    ];
  }) (lib.filterAttrs (name: value: value.access.canDeploy) config.services.internal.users);
in
{
  security.sudo = {
    extraRules =
      sudoRules
      ++ deployRules
      ++ [
        {
          users = [ "rebuild" ];
          commands = [
            {
              command = "/run/current-system/sw/bin/nixos-rebuild";
              options = [ "NOPASSWD" ];
            }
            {
              command = "/run/current-system/sw/bin/nix-env --profile /nix/var/nix/profiles/system --delete-generations +5";
              options = [ "NOPASSWD" ];
            }
            {
              command = "/run/current-system/sw/bin/nix-collect-garbage";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];
  };
}
