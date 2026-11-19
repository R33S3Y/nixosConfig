{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    libreoffice
    hunspell
    hunspellDicts.en-au-large
    zotero-beta
  ];

  environment.variables.DICPATH = "${pkgs.hunspellDicts.en-au-large}/share/hunspell";

  # org.openoffice.Office.Linguistic.General.DefaultLocale
}
