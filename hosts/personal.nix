{...}:
##############################################################################
# Host-specific overrides: personal MacBook
#
# Inert until this host is enabled in the `hosts` inventory in flake.nix.
# Add the entry there first, then adjust this file.
##############################################################################
{
  # TODO: before the first deploy on this machine:
  # - enable the host in the `hosts` inventory in flake.nix (username,
  #   fullName, system) — identity lives there, not here
  # - review the shared casks in modules/apps.nix: they install on every
  #   host; move personal-only apps here, for example:
  #
  # homebrew.casks = [
  #   "whatsapp"
  # ];
  #
  # - review modules/system.nix defaults for personal preferences
}
