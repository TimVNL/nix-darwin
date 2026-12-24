{...}:
##############################################################################
# Host-specific overrides: TB50141 (work MacBook)
#
# This module is imported after the shared modules, so it can add to or
# override anything they define. List options (packages, brews, casks) are
# concatenated across modules.
##############################################################################
{
  ##########################################################################
  # Non-default Homebrew taps
  #
  # `opencode` is distributed through the anomalyco tap, not
  # homebrew-core. Without this tap, `brew bundle` cannot resolve the
  # formula on a fresh machine.
  ##########################################################################
  homebrew.taps = [
    "anomalyco/tap"
  ];

  ##########################################################################
  # Work-only applications
  #
  # Tools that belong to the work setup. Shared apps live in
  # modules/apps.nix; the lists from both modules are concatenated.
  ##########################################################################
  homebrew.brews = [
    "anomalyco/tap/opencode"

    # CLI tooling used for work development.
    "actionlint"
    "gh"
    "hadolint"
    "hugo"
    "mkdocs"
    "node"
    "php"
  ];

  homebrew.casks = [
    "slack"
    "opencode-desktop"

    # Work communication, VPN, file sync and headset tooling.
    "zoom"
    "viscosity"
    "onedrive"
    "jabra-direct"
  ];
}
