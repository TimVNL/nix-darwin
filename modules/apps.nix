{pkgs, ...}:
##############################################################################
# Applications and packages
#
# Use this module for software installed system-wide.
# A practical macOS split is:
# - Nix packages for CLI tools and reproducible software
# - Homebrew for GUI apps and macOS-native tooling when needed
##############################################################################
{
  ##########################################################################
  # System packages from nixpkgs
  #
  # These packages are installed declaratively, are available system-wide,
  # and participate in rollbacks.
  ##########################################################################
  environment.systemPackages = with pkgs; [
    # Core CLI tools
    git
    htop
    nano

    # Nix helper tools
    nh # flake-aware Nix helper (nh clean, nh switch, ...)
    nix-output-monitor # progress-rich build output (`nom build`)
  ];

  ##########################################################################
  # Homebrew packages
  #
  # Homebrew is often still useful on macOS, especially for GUI apps that are
  # better supported there than in nixpkgs.
  #
  # Note:
  # Homebrew itself must be installed and supported by your nix-darwin setup.
  ##########################################################################
  homebrew = {
    enable = true;

    ########################################################################
    # Actions performed during activation.
    ########################################################################
    onActivation = {
      autoUpdate = true;

      # Uncomment to remove formulae/casks not declared in this config.
      # Be careful: `zap` is aggressive and may also delete related files.
      # cleanup = "zap";
    };

    ########################################################################
    # Default cask installation arguments.
    ########################################################################
    caskArgs = {
      appdir = "/Applications";
    };

    ########################################################################
    # GUI applications installed through Homebrew Cask
    # (`brew install --cask`).
    #
    # Shared across hosts. Work-only apps live in hosts/TB50141.nix; the
    # lists from both modules are concatenated during evaluation.
    ########################################################################
    casks = [
      "1password"
      "firefox"
      "google-chrome"
      "maccy"
      "obsidian"
      "puremac"
      "visual-studio-code"
      "whatsapp"
      "openlogi"
      "pangolin"
    ];
  };
}
