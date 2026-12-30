# Nix binary caches routed through a local NCRO instance.
#
# NCRO races the configured upstream caches for cache metadata, remembers the
# fastest route, and streams archives without storing package contents locally.
# If NCRO cannot answer, Nix falls back to the same remote caches directly.
# Determinate Nix also appends its installer endpoint from its managed config.
#
# Usage:
#   imports = [ ../../../modules/systems/nixos/nix/binary-caches.nix ];
#   custom.sysNixBinaryCaches.enable = true;

{
  config,
  inputs,
  lib,
  ...
}:

{
  imports = [ inputs.ncro.nixosModules.default ];

  options.custom.sysNixBinaryCaches.enable = lib.mkEnableOption "NCRO-routed NixOS binary caches for Nixpkgs, Nix Community, Numtide, and CUDA";

  config = lib.mkIf config.custom.sysNixBinaryCaches.enable {
    services.ncro = {
      enable = true;
      settings = {
        server.listen = "localhost:8080";
        upstreams = [
          {
            url = "https://cache.nixos.org";
            priority = 10;
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }
          {
            url = "https://install.determinate.systems";
            priority = 15;
            public_key = "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM=";
          }
          {
            url = "https://nix-community.cachix.org";
            priority = 20;
            public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
          }
          # Enabled for now; recheck cache hits for JIN's Codex and ChatGPT
          # packages, which may be built from different Nixpkgs revisions.
          {
            url = "https://cache.numtide.com";
            priority = 30;
            public_key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
          }
          {
            url = "https://cache.nixos-cuda.org";
            priority = 40;
            public_key = "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=";
          }
        ];
        logging.timestamps = false;
      };
    };

    # Keep NCRO first, with direct upstream fallbacks for proxy outages or
    # upstream timeouts. Determinate Nix appends its installer cache separately.
    nix.settings.substituters = lib.mkForce [
      "http://localhost:8080"
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
      "https://cache.nixos-cuda.org"
    ];
  };
}
