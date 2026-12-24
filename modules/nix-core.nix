{
  pkgs,
  lib,
  inputs,
  ...
}:
##############################################################################
# Nix core configuration
#
# System-wide Nix settings belong here so they remain declarative and
# reproducible across rebuilds.
##############################################################################
{
  nix = {
    ##########################################################################
    # Let nix-darwin manage the local Nix installation and daemon.
    # Disable this only when another tool, such as Determinate Nix, is
    # responsible for managing Nix on the machine.
    ##########################################################################
    enable = true;

    ##########################################################################
    # Use the Nix package from the pinned nixpkgs revision.
    ##########################################################################
    package = pkgs.nix;

    settings = {
      ######################################################################
      # Required for modern CLI usage and flake-based workflows.
      ######################################################################
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      ######################################################################
      # Additional trusted binary caches.
      #
      # `cache.nixos.org` is already available by default, so only add caches
      # here that provide packages you actually use.
      ######################################################################
      substituters = [
        "https://nix-community.cachix.org"
      ];

      ######################################################################
      # Signing keys for the extra caches above.
      ######################################################################
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];

      ######################################################################
      # Prefer downloading trusted binaries over rebuilding locally.
      ######################################################################
      builders-use-substitutes = true;

      ######################################################################
      # Keep dependencies of development shells out of reach of the
      # periodic garbage collection, so `nix develop` environments stay
      # reusable between GC runs.
      ######################################################################
      keep-derivations = true;
      keep-outputs = true;

      ######################################################################
      # Disabled because of known store hard-linking issues.
      ######################################################################
      auto-optimise-store = false;
    };

    ##########################################################################
    # Reclaim old store paths automatically.
    ##########################################################################
    gc = {
      automatic = lib.mkDefault true;
      options = lib.mkDefault "--delete-older-than 7d";
    };
  };

  ##########################################################################
  # Pin the nixpkgs registry entry
  #
  # Ad-hoc commands such as `nix run nixpkgs#htop` resolve `nixpkgs`
  # through the flake registry, which otherwise tracks the latest
  # unstable revision. Point it at this flake's pinned input instead so
  # ad-hoc shells match the packages the system itself uses.
  ##########################################################################
  nix.registry.nixpkgs.flake = inputs.nixpkgs;
}
