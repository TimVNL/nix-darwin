{
  description = "macOS system configuration with nix-darwin";

  ##########################################################################
  # Flake-local Nix settings
  #
  # These settings only apply when this flake is evaluated/built.
  # They do not replace machine-wide Nix settings configured in nix-darwin.
  #
  # Keep this minimal. Prefer declaring long-term Nix daemon settings in
  # your Nix modules so the system remains fully reproducible.
  ##########################################################################
  nixConfig = {
    substituters = [
      "https://cache.nixos.org"
    ];
  };

  ##########################################################################
  # Inputs
  #
  # - `nixpkgs` is the package source used by the system.
  # - `darwin` provides nix-darwin modules and activation logic.
  #
  # Best practice:
  # Keep nix-darwin following the same nixpkgs revision to avoid mismatched
  # package/module behavior.
  ##########################################################################
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-26.05-darwin";
    # nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    darwin = {
      url = "github:lnl7/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    darwin,
    ...
  } @ inputs: let
    ########################################################################
    # Host inventory
    #
    # One entry per Mac. The key becomes the configuration name
    # (`darwinConfigurations.<key>`, used by `make deploy`) and the entry
    # carries the values that differ per machine. Host-specific overrides
    # live in `hosts/<key>.nix`.
    #
    # To onboard a new machine: add an entry here, create
    # `hosts/<key>.nix`, and run `make deploy HOST=<key>` on that machine.
    ########################################################################
    hosts = {
      # Work MacBook
      TB50141 = {
        username = "tim.veluwenkamp";
        fullName = "Tim Veluwenkamp"; # account description / display name
        system = "aarch64-darwin"; # Apple Silicon. Use x86_64-darwin for Intel.
      };

      # Personal MacBook — coming soon. Fill in the values, then deploy
      # from that machine with `make deploy HOST=personal`.
      # personal = {
      #   username = "tim.veluwenkamp";
      #   system = "aarch64-darwin";
      # };
    };

    ########################################################################
    # Values passed into all imported modules.
    #
    # Every field of a host entry becomes a module argument automatically
    # (username, fullName, ...), so per-host fields need no extra plumbing.
    #
    # Best practice:
    # Pass only what your modules may actually need instead of flattening
    # all flake inputs into the module argument namespace.
    ########################################################################
    mkSpecialArgs = name: host:
      {
        inherit self inputs;
        hostname = name;
      }
      // host;

    ########################################################################
    # System definition for one host.
    #
    # Module ordering matters when options overlap:
    # - core Nix settings
    # - generic system configuration
    # - shared package/app definitions
    # - host-specific overrides last
    ########################################################################
    mkDarwinSystem = name: host:
      darwin.lib.darwinSystem {
        inherit (host) system;
        specialArgs = mkSpecialArgs name host;
        modules = [
          ./modules/nix-core.nix
          ./modules/system.nix
          ./modules/apps.nix
          ./modules/host-users.nix
          ./hosts/${name}.nix
        ];
      };

    ########################################################################
    # Formatter wrapper (alejandra).
    #
    # Recent Nix versions run the formatter without any arguments, which
    # makes bare `alejandra` read from stdin and fail. This wrapper
    # defaults to the flake root while still forwarding flags such as
    # `--check` from `nix fmt -- --check`.
    ########################################################################
    mkFormatter = pkgs:
      pkgs.writeShellScriptBin "formatter" ''
        hasPath=false
        for arg in "$@"; do
          case "$arg" in
            -*) ;;
            *) hasPath=true ;;
          esac
        done
        if [ "$hasPath" = false ]; then
          set -- "$@" .
        fi
        exec ${pkgs.alejandra}/bin/alejandra "$@"
      '';

    ########################################################################
    # Formatter package sets.
    #
    # The Linux entry exists so `nix fmt` also works in CI, which runs on
    # x86_64-linux.
    ########################################################################
    formatterPkgs = {
      aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin;
      x86_64-linux = nixpkgs.legacyPackages.x86_64-linux;
    };
  in {
    ########################################################################
    # nix-darwin system definitions
    #
    # Apply with:
    #   darwin-rebuild switch --flake .#<hostname>
    ########################################################################
    darwinConfigurations = builtins.mapAttrs mkDarwinSystem hosts;

    ########################################################################
    # Formatter — exposed per system so `nix fmt` works on macOS and CI.
    ########################################################################
    formatter = builtins.mapAttrs (_: pkgs: mkFormatter pkgs) formatterPkgs;
  };
}
