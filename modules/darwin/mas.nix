{
  config,
  hostName,
  lib,
  ...
}:
let
  allMacs = {
    Drafts = 1435957248;
    Dictionaries = 1380563956;
    Keynote = 361285480;
    "Microsoft Excel" = 462058435;
    "Microsoft PowerPoint" = 462062816;
    "Microsoft Word" = 462054704;
    Numbers = 361304891;
    Pages = 361309726;
    Xcode = 497799835;

    "Net Magic" = 6757392404;
    "wBlock" = 6746388723;
  };

  macbooks = {
    # Development
    "Apple Configurator" = 1037126344;
    DevHub = 6476452351;
    DevTutor = 6471227008;
    "Swift Playground" = 1496833156;
    TestFlight = 899247664;
    "Whisper Transcription" = 1668083311;

    # Documents and office
    ScanScan = 1249901692;
    UPDF = 1619925971;

    # Productivity
    Bear = 1091189122;
    Due = 524373870;
    # Dropover = 1355679052;
    PCalc = 403504866;
    Soulver = 1508732804;
    Things = 904280696;

    # Communication
    Telegram = 747648890;
    VooV = 1497685373;
    WeChat = 836500024;
    WhatsApp = 310633997;

    # Media
    VidHub = 1659622164;

    # Input
    CobraTyping = 6784869356;
  };

  macbookProM6 = {
    SnippetsLab = 1006087419;

    # Notes and writing
    # Craft = 1487937127;
    # "Craft Web Clipper" = 6748613311;
    Goodnotes = 1444383602;
  };
in
{
  programs.mas = {
    enable = true;
    packages = lib.mkMerge [
      allMacs
      (lib.mkIf config.profiles.macbook.enable macbooks)
      (lib.mkIf (hostName == "macbook-pro-m6") macbookProM6)
    ];
  };
}
