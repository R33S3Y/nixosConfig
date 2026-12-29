{ system, ... }:
let
  users = builtins.mapAttrs (name: value: {
    isNormalUser = true;
    uid = value.uid;
    description = name;
    extraGroups = [
      "networkmanager"
      "jellyfin"
      "cms"
      "render"
    ];
    openssh.authorizedKeys.keys = value.publicKeys or [ ];
  }) system.users;
in
{
  users.users = users // {
    # uid = 1001 was rebuild
    jellyfin = {
      isSystemUser = true;
      uid = 1002;
      group = "jellyfin";
      description = "jellyfin";
    };
    cms = {
      isSystemUser = true;
      uid = 1003;
      group = "cms";
      description = "cms";
    };
  };
  users.groups = {
    # gid = 1001 was rebuild
    jellyfin = {
      gid = 1002;
    };
    cms = {
      gid = 1003;
    };
  };
}
