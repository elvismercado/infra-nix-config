# Euro-Office Desktop Editors — Linux app façade (install-only)
#
# Installs the Euro-Office desktop suite for opening and editing local
# documents, spreadsheets, presentations, and PDFs.
#
# Usage:
#   imports = [ ../../../modules/apps/linux/euro-office.nix ];
#   custom.appEuroOffice.enable = true;

{
  config,
  lib,
  pkgs,
  userSettings,
  ...
}:

let
  cfg = config.custom.appEuroOffice;
in
{
  options.custom.appEuroOffice.enable = lib.mkEnableOption "Euro-Office Desktop Editors (nixpkgs binary, install-only)";

  config = lib.mkIf cfg.enable {
    home-manager.users.${userSettings.username}.home.packages = [ pkgs.euro-office-desktopeditors ];
  };
}
