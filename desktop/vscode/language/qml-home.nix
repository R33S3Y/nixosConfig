{ pkgs, ... }:
{
  home.packages = [
    pkgs.kdePackages.qtdeclarative
  ];

  nixpkgs.overlays = [
    (final: prev: {
      internal = (prev.internal or { }) // {

      };
    })
  ];
}
