# Additional binary caches for Determinate Nix on macOS.
#
# EDGE is an Intel Mac with nix.enable = false, so cache settings go through
# Determinate's managed custom configuration instead of nix.settings.
#
# Usage:
#   imports = [ ../../../modules/systems/darwin/binary-caches.nix ];
#   custom.sysDarBinaryCaches.enable = true;

{
  config,
  lib,
  ...
}:

let
  caches = [
    "https://nix-community.cachix.org"
    "https://cache.numtide.com"
  ];
  cacheKeys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
  ];
  asNixConfValue = values: lib.concatStringsSep " " values;
in
{
  options.custom.sysDarBinaryCaches.enable = lib.mkEnableOption "Nix Community and Numtide binary caches through Determinate Nix";

  config = lib.mkIf config.custom.sysDarBinaryCaches.enable {
    determinateNix.customSettings = {
      extra-substituters = asNixConfValue caches;
      extra-trusted-substituters = asNixConfValue caches;
      extra-trusted-public-keys = asNixConfValue cacheKeys;
    };
  };
}
