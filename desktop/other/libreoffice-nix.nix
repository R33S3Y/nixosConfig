{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    libreoffice
    hunspell
    hunspellDicts.en-au-large
    zotero
  ];

  environment.variables.DICPATH = "${pkgs.hunspellDicts.en-au-large}/share/hunspell";

  # needed for zotero
  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];

  # org.openoffice.Office.Linguistic.General.DefaultLocale

  # Update 'Tools’ > ‘Options’ > ‘LibreOffice’ > ‘User Data' with system user info for comment user info
}
