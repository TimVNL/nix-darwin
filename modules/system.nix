{
  config,
  pkgs,
  lib,
  username,
  ...
}:
##############################################################################
# macOS system configuration
#
# This module contains system-level macOS behavior managed through nix-darwin,
# such as UI defaults, shell integration, and authentication preferences.
#
# Option reference:
# https://daiderd.com/nix-darwin/manual/index.html#sec-options
##############################################################################
{
  system = {
    ##########################################################################
    # Compatibility version for nix-darwin stateful behavior.
    #
    # Only change this deliberately after reviewing release notes and any
    # migration steps required by nix-darwin.
    ##########################################################################
    stateVersion = 6;

    defaults = {
      ######################################################################
      # Menu bar
      ######################################################################
      menuExtraClock.Show24Hour = true;
      menuExtraClock.ShowDayOfWeek = false;

      ######################################################################
      # Global macOS preferences
      #
      # Use `NSGlobalDomain` for settings that apply broadly across apps.
      # Some preferences are not exposed through dedicated nix-darwin
      # submodules, so defining them here is the declarative alternative to
      # running `defaults write` manually.
      ######################################################################
      NSGlobalDomain = {
        # Always show file extensions in open/save dialogs and Finder where
        # supported.
        AppleShowAllExtensions = true;

        # Keep scroll bars visible at all times.
        AppleShowScrollBars = "Always";

        # Force dark mode instead of automatic appearance switching.
        AppleInterfaceStyle = "Dark";
        AppleInterfaceStyleSwitchesAutomatically = false;

        # Disable natural scrolling.
        "com.apple.swipescrolldirection" = false;

        # Expand print dialogs by default.
        PMPrintingExpandedStateForPrint = true;
        PMPrintingExpandedStateForPrint2 = true;

        # Expand save dialogs by default.
        NSNavPanelExpandedStateForSaveMode = true;
        NSNavPanelExpandedStateForSaveMode2 = true;
      };

      ######################################################################
      # Dock
      ######################################################################
      dock = {
        autohide = true;
        show-recents = false;
        tilesize = 48;
      };

      ######################################################################
      # Finder
      ######################################################################
      finder = {
        # Default search scope: current folder.
        FXDefaultSearchScope = "SCcf";

        # Default Finder view: list view.
        FXPreferredViewStyle = "Nlsv";

        AppleShowAllExtensions = true;
        QuitMenuItem = true;
        ShowPathbar = true;
        ShowStatusBar = true;

        # Open new Finder windows in the home directory.
        NewWindowTarget = "Home";
      };

      ######################################################################
      # Trackpad
      ######################################################################
      trackpad = {
        # Secondary click in the bottom-right corner.
        TrackpadCornerSecondaryClick = 2;
      };

      ######################################################################
      # Screenshot behavior
      ######################################################################
      screencapture = {
        location = "/Users/${username}/Pictures/Screenshots";
        disable-shadow = true;
      };

      ######################################################################
      # Login window
      ######################################################################
      loginwindow = {
        # Disable the guest account.
        GuestEnabled = false;
      };

      ######################################################################
      # Screensaver
      ######################################################################
      screensaver = {
        # Require a password as soon as sleep or the screensaver starts.
        askForPassword = true;
        askForPasswordDelay = 0;
      };
    };
  };

  ##########################################################################
  # Authentication
  #
  # Allow Touch ID for sudo where supported by the device.
  ##########################################################################
  security.pam.services.sudo_local.touchIdAuth = true;

  ##########################################################################
  # Shell integration
  #
  # Create `/etc/zshrc` so the nix-darwin environment is loaded correctly for
  # the default macOS shell.
  ##########################################################################
  programs.zsh = {
    enable = true;
    enableCompletion = true;
  };

  ##########################################################################
  # Shell aliases
  #
  # Added to all users' shells via the generated /etc/zshrc.
  # Note: nix-darwin has no `programs.zsh.shellAliases` option (that is
  # the Home Manager name); the declarative home for aliases here is
  # `environment.shellAliases`.
  ##########################################################################
  environment.shellAliases = {
    ll = "ls -lah";
    gs = "git status";
    gco = "git checkout";
    gp = "git push";
    gl = "git log --oneline --graph --decorate";
  };

  ##########################################################################
  # Screenshot directory
  #
  # Create the directory configured via `system.defaults.screencapture`.
  # nix-darwin does not create it automatically; without it, macOS
  # silently falls back to saving screenshots on the Desktop.
  #
  # All activation scripts run as root, so the directory is explicitly
  # chowned to the primary user.
  ##########################################################################
  system.activationScripts.screenshotsDir.text = ''
    mkdir -p "/Users/${username}/Pictures/Screenshots"
    chown "${username}:staff" "/Users/${username}/Pictures/Screenshots"
  '';
}
