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
  # Work-only applications
  #
  # Tools that belong to the work setup. Shared apps live in
  # modules/apps.nix; the lists from both modules are concatenated.
  ##########################################################################
  homebrew.brews = [
    "opencode"
  ];

  homebrew.casks = [
    "slack"
    "opencode-desktop"
  ];
}
