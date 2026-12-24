{
  hostname,
  username,
  fullName ? username,
  self,
  ...
}:
##############################################################################
# Host and user configuration
#
# This module keeps machine identity and the primary local user in one place.
# It is a good fit for host-specific settings that may differ per Mac.
##############################################################################
{
  ##########################################################################
  # Provenance
  #
  # Record which git revision the running system was built from.
  # `dirtyRev` covers a source tree with uncommitted changes.
  ##########################################################################
  system.configurationRevision = self.rev or self.dirtyRev or null;

  ##########################################################################
  # Host identity
  #
  # Keep all macOS-visible host names aligned unless you intentionally need
  # different values for Bonjour, SMB, or shell/network tooling.
  ##########################################################################
  networking.hostName = hostname;
  networking.computerName = hostname;
  system.defaults.smb.NetBIOSName = hostname;

  ##########################################################################
  # Primary local user
  #
  # nix-darwin does not create the macOS user account itself in the same way
  # NixOS manages users. This mainly declares user metadata used by modules
  # and activation logic, so the account should already exist on the machine.
  ##########################################################################
  users.users.${username} = {
    home = "/Users/${username}";
    description = fullName;
  };

  ##########################################################################
  # Primary user for system-level activation tasks
  #
  # Many nix-darwin/macOS behaviors assume one main interactive user.
  ##########################################################################
  system.primaryUser = username;

  ##########################################################################
  # Nix trust
  #
  # Allow the main user to perform trusted Nix operations.
  # Keep this list intentionally small.
  ##########################################################################
  nix.settings.trusted-users = [username];
}
