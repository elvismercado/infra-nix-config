# Collabora Office — Linux app façade (install-only)
#
# Installs the Collabora Office desktop application under one host-facing
# toggle. It opens local documents; this is not the Collabora Online server.
#
# Usage:
#   imports = [ ../../../modules/apps/linux/collabora-office.nix ];
#   custom.appCollaboraOffice.enable = true;

{
  config,
  lib,
  pkgs,
  userSettings,
  ...
}:

let
  cfg = config.custom.appCollaboraOffice;
in
{
  options.custom.appCollaboraOffice.enable = lib.mkEnableOption "Collabora Office desktop suite (nixpkgs binary, install-only)";

  config = lib.mkIf cfg.enable {
    home-manager.users.${userSettings.username}.home.packages = [ pkgs.collabora-desktop ];
  };
}
