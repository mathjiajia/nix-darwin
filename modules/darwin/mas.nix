{
  config,
  hostName,
  lib,
  ...
}:
let
  allMacs = {
    # Development
    Xcode = 497799835;

    # Notes and writing
    Drafts = 1435957248;

    # Reading and reference
    Dictionaries = 1380563956;

    # Documents and office
    Keynote = 361285480;
    "Microsoft Excel" = 462058435;
    "Microsoft PowerPoint" = 462062816;
    "Microsoft Word" = 462054704;
    Numbers = 361304891;
    Pages = 361309726;

    # Network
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

    # Notes and writing
    Bear = 1091189122;

    # Documents and office
    ScanScan = 1249901692;
    UPDF = 1619925971;

    # Productivity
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
    "Whisper Transcription" = 1668083311;

    # Input
    CobraTyping = 6784869356;
  };

  macbookProM6 = {
    # Development
    SnippetsLab = 1006087419;

    # Notes and writing
    # Craft = 1487937127;
    # "Craft Web Clipper" = 6748613311;
    Goodnotes = 1444383602;

    # Network
    Shadowrocket = 932747118;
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
