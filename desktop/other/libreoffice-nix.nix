{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    libreoffice
    hunspell
    hunspellDicts.en-au-large
  ];

  environment.variables.DICPATH = "${pkgs.hunspellDicts.en-au-large}/share/hunspell";

  # org.openoffice.Office.Linguistic.General.DefaultLocale

  # Update 'Tools’ > ‘Options’ > ‘LibreOffice’ > ‘User Data' with system user info for comment user info
}
