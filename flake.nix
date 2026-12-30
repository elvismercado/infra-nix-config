{
  description = "Cross-platform NixOS, nix-darwin, and Home Manager configuration";

  inputs = {
    # Inactive upstream equivalent: github:nixos/nixpkgs?ref=nixos-unstable
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1"; # unstable alias; pinned until flake.lock is refreshed

    nixpkgs-stable.url = "https://flakehub.com/f/NixOS/nixpkgs/*"; # latest stable alias; pinned until flake.lock is refreshed

    # Nixpkgs 26.05 is the final release supporting x86_64-darwin, with its
    # support window ending 2026-12-31. Keep the Nixpkgs, nix-darwin, and
    # Home Manager 26.05 inputs together as the Intel compatibility stack;
    # Linux hosts continue to use their selected stable or unstable inputs.
    nixpkgs-intel-darwin.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2605";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master"; # unstable
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin-stable = {
      url = "https://flakehub.com/f/nix-darwin/nix-darwin/*"; # latest stable alias; pinned until flake.lock is refreshed
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nix-darwin-intel = {
      url = "https://flakehub.com/f/nix-darwin/nix-darwin/0.2605";
      inputs.nixpkgs.follows = "nixpkgs-intel-darwin";
    };

    home-manager = {
      url = "github:nix-community/home-manager"; # unstable (master)
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-stable = {
      url = "https://flakehub.com/f/nix-community/home-manager/*"; # latest stable alias; pinned until flake.lock is refreshed
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    home-manager-intel = {
      url = "https://flakehub.com/f/nix-community/home-manager/0.2605";
      inputs.nixpkgs.follows = "nixpkgs-intel-darwin";
    };

    # plasma-manager follows stable nixpkgs and Home Manager inputs. Any KDE
    # host using it, including standalone Home Manager hosts, must use those
    # stable inputs. An unstable KDE host needs a second plasma-manager input
    # following the unstable variants, or channel-aware input wiring.
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs-stable";
      inputs.home-manager.follows = "home-manager-stable";
    };

    openlogi = {
      url = "github:AprilNEA/OpenLogi?dir=packaging";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # determinate.url = "github:DeterminateSystems/determinate";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";

    # Local Nix binary-cache router for Linux hosts. Its own nixpkgs input is
    # left independent so the ncro package follows the upstream tested stack.
    ncro.url = "github:manic-systems/ncro";

    # Private overlay companion repo.
    # Holds PII-bearing per-host fields (timeZone, language, regionalFormat,
    # syncthing IDs/addresses).
    #
    # Fetched from a private GitHub repo via the `github:` URL scheme.
    # `flake = false` means we treat it as a plain source tree.
    #
    # ## Why `github:` and not `git+file:` / `path:` / `git+https:`
    #
    # Migrated 2026-05-19. Earlier forms all failed for different reasons:
    #
    #   - `git+file:../infra-nix-config-private` (sibling-on-disk) emits a
    #     deprecation warning on every rebuild
    #     (https://github.com/NixOS/nix/issues/12281) and is slated for
    #     removal.
    #
    #   - `path:../infra-nix-config-private` — broken on Determinate Nix 3.20.0
    #     / Nix 2.34.6. The parent flake is copied into the store first,
    #     so `outPath` resolves to `/nix/store/HASH-source/../infra-nix-config-private`
    #     (escapes the store). `pathExists` then trips
    #     "is too short to be a valid store path". The bare-path-value
    #     form `url = ../foo` uses the same fetcher and is equally broken.
    #
    #   - `git+https://github.com/...` — in the Nix versions used during
    #     this migration, the daemon-side Git fetcher shells out to Git,
    #     which did not use Nix's `access-tokens` setting in this setup.
    #     `sudo nixos-rebuild` prompted for a Git username/password and
    #     failed. `git+ssh://` also failed because root had no GitHub SSH key.
    #
    #   - `github:` — uses a GitHub tarball instead of the Git protocol.
    #     For this input, `access-tokens` was honored when passed to the
    #     rebuild invocation as
    #     `--option access-tokens "github.com=$(gh auth token)"`.
    #
    # ## Auth model
    #
    # The token is injected per-invocation via `gh auth token` in the
    # `switch*` aliases in `modules/home-manager/{linux,darwin}/aliases.nix`.
    # Nothing committed, nothing in `/etc/nix/nix.conf`. Each rebuilder
    # needs `gh auth login` (one-time, per user per host).
    #
    # ## Workflow caveat
    #
    # `git+file:` / `path:` read from the local sibling, so edits were
    # visible without pushing. `github:` fetches from GitHub, so edits
    # MUST be both committed AND pushed before they show up in a
    # rebuild. Commit and push companion-repo edits first, then use
    # `switchbumpprivate` to refresh and publish the public lock entry.
    private = {
      url = "github:elvismercado/infra-nix-config-private";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      ...
    }:
    let
      # Host configurations are defined in ./flake/default.nix
      configurations = import ./flake { inherit self inputs; };

      # Systems are derived from host configurations
      forAllSystems = nixpkgs.lib.genAttrs configurations.systems;
    in
    {
      # Official Nix formatter, available through 'nix fmt'
      formatter = forAllSystems (
        system:
        let
          formatterNixpkgs = if system == "x86_64-darwin" then inputs.nixpkgs-intel-darwin else nixpkgs;
        in
        formatterNixpkgs.legacyPackages.${system}.nixfmt-tree
      );

      inherit (configurations)
        nixosConfigurations
        darwinConfigurations
        homeConfigurations
        metadata
        ;
    };
}
