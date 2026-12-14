{
  config,
  hostName,
  lib,
  ...
}:
{
  security.pam.services.sudo_local.touchIdAuth = true;

  system.defaults = {
    dock = {
      autohide = true;
      orientation = "left";
      tilesize = 36;
      persistent-apps = [
        "/System/Applications/Apps.app"
        "/System/Cryptexes/App/System/Applications/Safari.app"
        "/System/Applications/Mail.app"
        "/System/Applications/Calendar.app"
        "/System/Applications/Reminders.app"
        "/System/Applications/Notes.app"
        "/Applications/Drafts.app"
      ]
      ++ lib.optionals config.profiles.macbook.enable [
        "/Applications/Due.app"
        "/Applications/Things3.app"
      ]
      ++ [
        "/Applications/Visual Studio Code.app"
        "/Applications/Rex.app"
        "/Applications/sioyek.app"
        "/Applications/Zotero.app"
        "/Applications/PDF Expert.app"
        "/Applications/ChatGPT.app"
        "/Applications/Claude.app"
      ]
      ++ lib.optional (config.programs.mas.packages ? WeChat) "/Applications/WeChat.app"
      ++ lib.optional (hostName == "macbook-pro-m6") "/Applications/WhatsApp.app"
      ++ [
        "/System/Applications/Music.app"
        "/Applications/LaunchBar.app"
        "/System/Applications/App Store.app"
        "/System/Applications/System Settings.app"
      ]
      ++ lib.optional config.profiles.macbook.enable "/System/Applications/iPhone Mirroring.app";
    };

    finder = {
      AppleShowAllExtensions = true;
      # AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      # _FXShowPosixPathInTitle = false;
      FXDefaultSearchScope = "SCcf";
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv";
      _FXSortFoldersFirst = true;
      NewWindowTarget = "Home";
    };

    loginwindow.GuestEnabled = false;

    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = true;
    };

    NSGlobalDomain = {
      # AppleICUForce24HourTime = false;
      # AppleInterfaceStyleSwitchesAutomatically = true;
      AppleMeasurementUnits = "Centimeters";
      AppleMetricUnits = 1;
      AppleTemperatureUnit = "Celsius";
      # InitialKeyRepeat = 10;
      # KeyRepeat = 1;
    };

    desktopservices = {
      DSDontWriteNetworkStores = true;
      DSDontWriteUSBStores = true;
    };

    CustomUserPreferences = {
      "com.apple.finder" = {
        RelativeDates = false;
      };
      "com.apple.TimeMachine".DoNotOfferNewDisksForBackup = true;
    };

    CustomSystemPreferences."/Library/Preferences/com.apple.SoftwareUpdate" = {
      AutomaticDownload = false;
      CriticalUpdateInstall = true;
    };
  };

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };
}
