--!strict
local settings: OmniWMSettings = {
    appRules = {
        {
            assignToWorkspace = "1",
            bundleId = "com.openai.codex",
            id = "23F01FF1-6D39-4B14-B9D6-3ECE2A64D5C6",
        },
        {
            assignToWorkspace = "1",
            bundleId = "com.deepseek.dsh",
            id = "11387238-2071-456E-9E89-1605F02FE633",
        },
        {
            assignToWorkspace = "1",
            bundleId = "com.anthropic.claudefordesktop",
            id = "EFD75D75-9BBF-472F-A15B-CC4D791B5A29",
        },
        {
            assignToWorkspace = "1",
            bundleId = "com.yetone.magpie",
            id = "873E48CB-BADF-41F2-980A-D079047BDD0B",
            layout = "float",
        },
        {
            assignToWorkspace = "1",
            bundleId = "app.llama.Llama",
            id = "705DD8C8-F5E8-4AA4-9576-CE12A298CE04",
        },
        {
            assignToWorkspace = "1",
            bundleId = "com.dalcu.mlx-core",
            id = "DB3E2D7D-576B-483A-9399-B40DE5541DB4",
        },
        {
            assignToWorkspace = "1",
            bundleId = "app.omlx",
            id = "50971363-34FC-443C-952E-CE8B229171A7",
        },
        {
            assignToWorkspace = "1",
            bundleId = "com.apple.GenerativePlaygroundApp",
            id = "8FEEC31B-FB08-481A-AABE-80A7E1B281E9",
        },
        {
            assignToWorkspace = "2",
            bundleId = "com.apple.Safari",
            id = "81426D13-C1A5-475E-AFBC-00BBA05042D0",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.apple.mail",
            id = "44765659-4B44-4F87-B34E-2E50011823ED",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.tencent.xinWeChat",
            id = "D415A154-5F95-468E-BD03-3E075CC65CEF",
            layout = "float",
        },
        {
            assignToWorkspace = "3",
            bundleId = "net.whatsapp.WhatsApp",
            id = "EC2494B5-11D8-41BB-B5E0-2B4E7F357E77",
        },
        {
            assignToWorkspace = "3",
            bundleId = "ru.keepcoder.Telegram",
            id = "567257AC-3261-4D52-A510-8D28A3A5F2B0",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.hnc.Discord",
            id = "AF752D95-8497-4844-BE20-4C93E73BAEF2",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.tinyspeck.slackmacgap",
            id = "48EDEA4C-6A4A-42D1-9121-62C692926553",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.tencent.qq",
            id = "38149173-6E70-4C71-839F-4893C128D120",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.apple.MobileSMS",
            id = "8395E04F-1352-4FF3-A779-3C92981B4D64",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.apple.mobilephone",
            id = "9ABE2DA4-134A-4BDB-8AE1-2A8D5BDA3A82",
        },
        {
            assignToWorkspace = "3",
            bundleId = "com.apple.FaceTime",
            id = "6D887901-3C73-4054-A9A4-0E1F6CC09DC4",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.microsoft.VSCode",
            id = "A57BEBD3-7FF6-4EFD-8CB1-58062AE3C717",
        },
        {
            assignToWorkspace = "4",
            bundleId = "dev.zed.Zed",
            id = "979F05F4-FFA2-4EDD-B23F-08A9944C759F",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.apple.dt.Xcode",
            id = "DEDE85D6-C0D0-4608-B060-A2D10ED79F95",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.apple.PlaygroundsMac",
            id = "17E51E21-9BF6-4F10-BBEC-DBDA363A22F8",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.wangchujiang.DevHub",
            id = "3618C83B-D218-4CBB-A989-531B753E9168",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.wangchujiang.SwiftTutorial",
            id = "06145D65-5141-4D4B-87C9-556696510EAF",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.renfei.SnippetsLab",
            id = "A1BE3B1F-CA86-43CB-BEBB-A97FB0821F83",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.jzb.tower",
            id = "09514DC5-0A13-4D68-B96B-2BC2AE8AE25E",
        },
        {
            assignToWorkspace = "4",
            bundleId = "TeXShop",
            id = "FF45896A-1DA5-44FD-B1D1-091FCCB2C3BB",
        },
        {
            assignToWorkspace = "4",
            bundleId = "fr.chachatelier.pierre.LaTeXiT",
            id = "AA1B3963-76DF-48A2-B606-44AA9D32DDB3",
        },
        {
            assignToWorkspace = "4",
            bundleId = "com.apple.ScriptEditor2",
            id = "533DB0C8-6FED-4E4B-ACBB-A2850146CBD7",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.agiletortoise.Drafts-OSX",
            id = "7187A118-DD32-43D6-A8DC-4DF5BBCBB2C8",
            layout = "float",
        },
        {
            assignToWorkspace = "5",
            bundleId = "app.cyan.markedit",
            id = "45F3A41B-08DD-476C-B05A-82112B6258EA",
        },
        {
            assignToWorkspace = "5",
            bundleId = "net.shinyfrog.bear",
            id = "052CA5B8-DBDA-44D4-BE40-8CBCB498A96C",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.lukilabs.lukiapp",
            id = "EB17BED6-0736-49D3-95A5-088F560D906C",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.goodnotesapp.x",
            id = "1188C479-AC29-4A4F-BEA6-D59C65FC5E85",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.apple.Notes",
            id = "38DE2457-393C-49FA-9064-8D620BD53F5A",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.apple.freeform",
            id = "B4AA7E13-9D70-4E4D-99DA-1C907ACB4A3B",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.apple.journal",
            id = "D61EB206-3CD8-41BE-9297-1C6248ACDE9F",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.apple.TextEdit",
            id = "DAB0E2E8-B204-41E2-8A48-EEC33C6B3B14",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.microsoft.Word",
            id = "6AA65D30-6AE5-460A-BDA7-0E22E87FF918",
        },
        {
            assignToWorkspace = "5",
            bundleId = "com.apple.Pages",
            id = "5E5D1E05-5FDD-4FC8-A395-F454BA54ED8E",
        },
        {
            assignToWorkspace = "6",
            bundleId = "com.superlogical.rex",
            id = "D439AA56-5E9C-4E67-8161-67E78451491B",
        },
        {
            assignToWorkspace = "6",
            bundleId = "com.mitchellh.ghostty",
            id = "254FD596-42F5-47D5-AFC5-70A2239028E2",
        },
        {
            assignToWorkspace = "6",
            bundleId = "net.kovidgoyal.kitty",
            id = "082CB296-EEC8-4994-8D38-0156D522D17B",
        },
        {
            assignToWorkspace = "6",
            bundleId = "com.neovide.neovide",
            id = "7129E7FC-3BBF-4776-AD19-2B7CD915669B",
        },
        {
            assignToWorkspace = "6",
            bundleId = "com.apple.Terminal",
            id = "B1A60334-E664-4B7D-81E4-028028CB8D91",
        },
        {
            assignToWorkspace = "6",
            bundleId = "info.sioyek.sioyek",
            id = "9B071350-A881-4D9C-9B8E-8B7CB4F361F6",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.readdle.PDFExpert-Mac",
            id = "493C74A8-A12E-459D-A207-7CE834478694",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.superace.updf.mac",
            id = "A7F48777-1E27-467C-9B9F-21FFF57A1A3E",
        },
        {
            assignToWorkspace = "7",
            bundleId = "org.zotero.zotero",
            id = "48EA3635-A07B-4A26-BF36-1670B8137680",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.bilingify.readest",
            id = "2BD3375B-6A28-4F8C-A220-CD265F84B03A",
        },
        {
            assignToWorkspace = "7",
            bundleId = "net.sourceforge.skim-app.skim",
            id = "7D9439C4-D843-448D-BA7D-43C677D61EFC",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.apple.iBooksX",
            id = "DC0EB156-050C-4625-9231-3B1073A04668",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.apple.Preview",
            id = "6BA85F85-054E-4AE3-ACF4-5D0CAB026699",
        },
        {
            assignToWorkspace = "7",
            bundleId = "jp.monokakido.Dictionaries",
            id = "BB270CC9-D8CF-4382-8333-3A99BD99C05A",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.apple.Dictionary",
            id = "859C1E8C-24B3-44E1-B8E1-BBBE75B2A67D",
        },
        {
            assignToWorkspace = "7",
            bundleId = "zlibrary",
            id = "B0729F03-5156-4153-A376-B8CB1E163AE8",
        },
        {
            assignToWorkspace = "7",
            bundleId = "edu.ucsd.cs.mmccrack.bibdesk",
            id = "589C9105-981D-41B1-899E-022CFA96171B",
        },
        {
            assignToWorkspace = "7",
            bundleId = "edu.hm.cs.hint.hintview",
            id = "81BC9BC4-436D-4F76-8237-E79DE510DB1F",
        },
        {
            assignToWorkspace = "7",
            bundleId = "com.charsunny.poetry",
            id = "C702C0C9-020A-4F5E-B5DF-EA490706810F",
        },
        {
            assignToWorkspace = "8",
            bundleId = "us.zoom.xos",
            id = "4246F44D-8529-4042-8E6C-9BF9FDC126D9",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.tencent.tencentmeeting",
            id = "E51B9FB9-BAF8-40EC-BE80-DF3E7FA21768",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.colliderli.iina",
            id = "61DF890F-CD30-4B87-9E00-35FC12408C6E",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.firecore.infuse",
            id = "5818B6A0-4D21-4179-93E7-7256FCA89CCA",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.2k.civ7aa",
            id = "B48A76EB-AC0C-4060-8463-ED52B1B68BA0",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.apple.QuickTimePlayerX",
            id = "B309E5D3-1A75-417D-AB1B-C871670ADA15",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.apple.TV",
            id = "21345B05-B5E5-4176-AF6C-63D531EF7D0D",
        },
        {
            assignToWorkspace = "8",
            bundleId = "com.apple.iMovieApp",
            id = "7BF096F9-D557-4EF4-A780-31733BB1998B",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.dinopoloclub.minimetro.arcade",
            id = "3C694BD7-3E0E-43DD-A6D5-12FA4776EC55",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.dinopoloclub.minimotorways.macos",
            id = "BF26E8B7-15DD-48DC-B110-BADFB5B3D17C",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.Chess",
            id = "77FA8B00-C60E-4D46-AB73-0968DC6F425C",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.microsoft.Excel",
            id = "6139891F-7B8A-448C-8EC9-B223B80DF7FA",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.microsoft.Powerpoint",
            id = "B9F4F524-0CE8-4E75-AAAA-864FEBFBED8D",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.Numbers",
            id = "C89A44B5-3DB3-479F-8759-FAEE8D694974",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.Keynote",
            id = "26FCDE12-3031-41DB-BBF7-CF8515C424EF",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.iCal",
            id = "FDB632AB-7872-44D9-87EE-C8D2E138E7E3",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.reminders",
            id = "4F603B6A-601B-4C85-8483-6FAC7B5B660C",
        },
        {
            assignToWorkspace = "9",
            bundleId = "app.soulver.appstore.mac",
            id = "8B6A7E03-86C0-4095-BE8A-D1F4E9D829C2",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.Photos",
            id = "DD120683-4A3E-486A-BE4E-CD5811F5362E",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.Music",
            id = "DDF50ECC-E62A-4A60-86B9-D260FDCFE0F7",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.podcasts",
            id = "294CB023-3649-4B4D-8924-F58B7A96250D",
        },
        {
            assignToWorkspace = "9",
            bundleId = "org.inkscape.Inkscape",
            id = "EACBF5DF-699C-4FE3-953E-B6992F67D99E",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.mathworks.matlab",
            id = "A422F168-CF54-4D3A-A1F6-2A01ED6EAE90",
        },
        {
            assignToWorkspace = "9",
            bundleId = "org.geogebra.calculator.suite",
            id = "159E8E63-E246-4181-856B-739D3925186D",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.wolfram.WolframApp",
            id = "F695B812-A730-4D96-B4A8-9DF7641FA30F",
        },
        {
            assignToWorkspace = "9",
            bundleId = "org.computop.SageMath",
            id = "50D01A23-B82D-4326-89CF-326F6A904F77",
        },
        {
            assignToWorkspace = "9",
            bundleId = "com.apple.AppStore",
            id = "AD1FC6FB-DFF4-4296-8C8F-0CAE0C718877",
        },
        {
            bundleId = "com.apple.Stickies",
            id = "0E0D53F2-6D06-4B45-B396-670EE05C55F6",
            layout = "float",
        },
        {
            bundleId = "com.apple.calculator",
            id = "6952ED59-6479-453E-9134-4B21C32EEDA2",
            layout = "float",
        },
        {
            bundleId = "com.apple.systempreferences",
            id = "BAE3633E-6197-42AD-B542-88FEC06770CC",
            layout = "float",
        },
        {
            bundleId = "com.culturedcode.ThingsMac",
            id = "24B5FB7B-B15C-4222-8D28-152E3C12A2A5",
            layout = "float",
        },
        {
            bundleId = "uk.co.tla-systems.pcalc",
            id = "DCE5CD33-B391-4207-8EE1-2CF406D55462",
            layout = "float",
        },
        {
            bundleId = "com.phocusllp.duemac",
            id = "2A81A0AF-C955-485A-9045-1FDECFB129B3",
            layout = "float",
        },
        {
            bundleId = "com.apple.finder",
            id = "B74B528F-4EDB-413C-9BEC-8BA264703FBC",
            layout = "float",
        },
    },
    appTheming = {
        custom = {},
        ghostty = {
            enabled = false,
        },
        kitty = {
            enabled = false,
        },
        neovim = {
            enabled = false,
        },
        terminalColors = "palette",
    },
    appearance = {
        tabRailAppIcons = false,
    },
    borders = {
        color = {
            alpha = 1,
            blue = 0.979300037944676,
            green = 1,
            red = 0.08458520228437894,
        },
        enabled = false,
        width = 5,
    },
    clipboard = {
        historyEnabled = false,
        ignoredTypes = {},
        maxItemBytes = 8388608,
        maxItems = 200,
        maxTotalBytes = 67108864,
    },
    commandPalette = {
        disabledModes = {},
        openExpanded = false,
        searchedModes = {
            "windows",
            "applications",
            "commands",
            "files",
        },
        unifiedSearch = false,
    },
    dwindle = {
        defaultSplitRatio = 1,
        moveToRootStable = true,
        singleWindowFit = "fill",
        smartSplit = true,
        splitWidthMultiplier = 1,
        useGlobalGaps = true,
    },
    focus = {
        clickFocusWithoutScrolling = false,
        crossesMonitorAtEdge = false,
        edgeNavigationEnabled = true,
        edgeNavigationInterval = 1.5,
        followsMouse = false,
        followsMouseOnlyFullyVisible = false,
        followsWindowToMonitor = false,
        lockModifier = "off",
        moveCrossesMonitorAtEdge = false,
        moveMouseToFocusedWindow = false,
        parkingEdgeMasksEnabled = true,
        raiseOnMouseFocus = false,
    },
    gaps = {
        fullscreenUsesOuterGaps = true,
        outer = {
            bottom = 8,
            left = 8,
            right = 8,
            top = 8,
        },
        size = 8,
    },
    general = {
        animationSpeed = 1,
        animationsEnabled = true,
        defaultLayoutType = "dwindle",
        hotkeysEnabled = true,
        hyperKeyModifiers = "Control+Option+Shift+Command",
        ipcEnabled = false,
        pausePalettePasteDuringSecureInput = true,
        preventSleepEnabled = false,
        restoreReopenedAppWindows = false,
        showSecureInputExplanation = true,
        slideWorkspaceSwitches = false,
        systemHyperTrigger = "None",
        updateChecksEnabled = false,
        workspaceAutoBackAndForth = false,
        workspaceSwitchWrapAround = true,
    },
    gestures = {
        dwindleGroupDragAcrossDisplays = "group",
        fingerCount = 3,
        invertDirection = true,
        mouseWheelSensitivity = 1,
        overviewGestureEnabled = false,
        overviewGestureFingerCount = 4,
        scrollEnabled = false,
        scrollModifierKey = "optionShift",
        scrollSensitivity = 5,
        trackpadScrollStyle = "snap",
        windowGestureSensitivity = 1,
        windowMoveEnabled = true,
        windowMoveFingerCount = 4,
        windowMoveSensitivity = 2,
        windowResizeEnabled = false,
        windowResizeFingerCount = 3,
        workspaceSwipeAxis = "vertical",
        workspaceSwipeEdgeBehavior = "cycle",
        workspaceSwipeEnabled = false,
        workspaceSwipeFingerCount = 3,
        workspaceSwipeSensitivity = 1,
    },
    hiddenBar = {
        enabled = true,
        hiddenBundleIDs = {},
        rehideIntervalSeconds = 5,
    },
    hotkeys = {
        {
            binding = "Unassigned",
            id = "toggleScratchpad.1",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.1",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.2",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.2",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.3",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.3",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.4",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.4",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.5",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.5",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.6",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.6",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.7",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.7",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.8",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.8",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.9",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.9",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.10",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.10",
        },
        {
            binding = "Option+1",
            id = "switchWorkspace.0",
        },
        {
            binding = "Option+Shift+1",
            id = "moveToWorkspace.0",
        },
        {
            binding = "Option+2",
            id = "switchWorkspace.1",
        },
        {
            binding = "Option+Shift+2",
            id = "moveToWorkspace.1",
        },
        {
            binding = "Option+3",
            id = "switchWorkspace.2",
        },
        {
            binding = "Option+Shift+3",
            id = "moveToWorkspace.2",
        },
        {
            binding = "Option+4",
            id = "switchWorkspace.3",
        },
        {
            binding = "Option+Shift+4",
            id = "moveToWorkspace.3",
        },
        {
            binding = "Option+5",
            id = "switchWorkspace.4",
        },
        {
            binding = "Option+Shift+5",
            id = "moveToWorkspace.4",
        },
        {
            binding = "Option+6",
            id = "switchWorkspace.5",
        },
        {
            binding = "Option+Shift+6",
            id = "moveToWorkspace.5",
        },
        {
            binding = "Option+7",
            id = "switchWorkspace.6",
        },
        {
            binding = "Option+Shift+7",
            id = "moveToWorkspace.6",
        },
        {
            binding = "Option+8",
            id = "switchWorkspace.7",
        },
        {
            binding = "Option+Shift+8",
            id = "moveToWorkspace.7",
        },
        {
            binding = "Option+9",
            id = "switchWorkspace.8",
        },
        {
            binding = "Option+Shift+9",
            id = "moveToWorkspace.8",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.1",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.1",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.2",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.2",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.3",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.3",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.4",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.4",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.5",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.5",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.6",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.6",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.7",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.7",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.8",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.8",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.9",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.9",
        },
        {
            binding = "Control+Option+Tab",
            id = "workspaceBackAndForth",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspace.next",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspace.previous",
        },
        {
            binding = "Option+Left Arrow",
            id = "focus.left",
        },
        {
            binding = "Option+Down Arrow",
            id = "focus.down",
        },
        {
            binding = "Option+Up Arrow",
            id = "focus.up",
        },
        {
            binding = "Option+Right Arrow",
            id = "focus.right",
        },
        {
            binding = "Option+Tab",
            id = "focusPrevious",
        },
        {
            binding = "Unassigned",
            id = "focusDownOrLeft",
        },
        {
            binding = "Unassigned",
            id = "focusUpOrRight",
        },
        {
            binding = "Unassigned",
            id = "focusWindowTop",
        },
        {
            binding = "Unassigned",
            id = "focusWindowBottom",
        },
        {
            binding = "Unassigned",
            id = "focusWindowDownOrTop",
        },
        {
            binding = "Unassigned",
            id = "focusWindowUpOrBottom",
        },
        {
            binding = "Unassigned",
            id = "focusWindowOrWorkspaceDown",
        },
        {
            binding = "Unassigned",
            id = "focusWindowOrWorkspaceUp",
        },
        {
            binding = "Unassigned",
            id = "centerColumn",
        },
        {
            binding = "Unassigned",
            id = "centerVisibleColumns",
        },
        {
            binding = "Control+Option+Shift+Up Arrow",
            id = "moveWindowToWorkspaceUp",
        },
        {
            binding = "Control+Option+Shift+Down Arrow",
            id = "moveWindowToWorkspaceDown",
        },
        {
            binding = "Control+Option+Shift+Page Up",
            id = "moveColumnToWorkspaceUp",
        },
        {
            binding = "Control+Option+Shift+Page Down",
            id = "moveColumnToWorkspaceDown",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.0",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.1",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.2",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.3",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.4",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.5",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.6",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.7",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.8",
        },
        {
            binding = "Option+Shift+Left Arrow",
            id = "move.left",
        },
        {
            binding = "Option+Shift+Down Arrow",
            id = "move.down",
        },
        {
            binding = "Option+Shift+Up Arrow",
            id = "move.up",
        },
        {
            binding = "Option+Shift+Right Arrow",
            id = "move.right",
        },
        {
            binding = "Unassigned",
            id = "moveWindowDown",
        },
        {
            binding = "Unassigned",
            id = "moveWindowUp",
        },
        {
            binding = "Unassigned",
            id = "moveWindowDownOrToWorkspaceDown",
        },
        {
            binding = "Unassigned",
            id = "moveWindowUpOrToWorkspaceUp",
        },
        {
            binding = "Unassigned",
            id = "consumeWindowIntoColumn",
        },
        {
            binding = "Unassigned",
            id = "expelWindowFromColumn",
        },
        {
            binding = "Control+Command+Tab",
            id = "focusMonitorNext",
        },
        {
            binding = "Unassigned",
            id = "focusMonitorPrevious",
        },
        {
            binding = "Control+Command+Grave",
            id = "focusMonitorLast",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.left",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.right",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.up",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.down",
        },
        {
            binding = "Unassigned",
            id = "moveWindowToMonitor.left",
        },
        {
            binding = "Unassigned",
            id = "moveWindowToMonitor.right",
        },
        {
            binding = "Unassigned",
            id = "moveWindowToMonitor.up",
        },
        {
            binding = "Unassigned",
            id = "moveWindowToMonitor.down",
        },
        {
            binding = "Option+Return",
            id = "toggleFullscreen",
        },
        {
            binding = "Unassigned",
            id = "toggleNativeFullscreen",
        },
        {
            binding = "Control+Option+Shift+Left Arrow",
            id = "moveColumn.left",
        },
        {
            binding = "Control+Option+Shift+Right Arrow",
            id = "moveColumn.right",
        },
        {
            binding = "Unassigned",
            id = "moveColumn.up",
        },
        {
            binding = "Unassigned",
            id = "moveColumn.down",
        },
        {
            binding = "Control+Option+Home",
            id = "moveColumnToFirst",
        },
        {
            binding = "Control+Option+End",
            id = "moveColumnToLast",
        },
        {
            binding = "Option+T",
            id = "toggleColumnTabbed",
        },
        {
            binding = "Option+Home",
            id = "focusColumnFirst",
        },
        {
            binding = "Option+End",
            id = "focusColumnLast",
        },
        {
            binding = "Control+Option+1",
            id = "focusColumn.0",
        },
        {
            binding = "Control+Option+2",
            id = "focusColumn.1",
        },
        {
            binding = "Control+Option+3",
            id = "focusColumn.2",
        },
        {
            binding = "Control+Option+4",
            id = "focusColumn.3",
        },
        {
            binding = "Control+Option+5",
            id = "focusColumn.4",
        },
        {
            binding = "Control+Option+6",
            id = "focusColumn.5",
        },
        {
            binding = "Control+Option+7",
            id = "focusColumn.6",
        },
        {
            binding = "Control+Option+8",
            id = "focusColumn.7",
        },
        {
            binding = "Control+Option+9",
            id = "focusColumn.8",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.1",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.2",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.3",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.4",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.5",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.6",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.7",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.8",
        },
        {
            binding = "Unassigned",
            id = "focusWindowInColumn.9",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.1",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.2",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.3",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.4",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.5",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.6",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.7",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.8",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.9",
        },
        {
            binding = "Option+Period",
            id = "cycleSizeForward",
        },
        {
            binding = "Option+Comma",
            id = "cycleSizeBackward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowPrimarySpanForward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowPrimarySpanBackward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowSecondarySpanForward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowSecondarySpanBackward",
        },
        {
            binding = "Option+Shift+F",
            id = "toggleContainerFullPrimarySpan",
        },
        {
            binding = "Control+Option+F",
            id = "expandContainerToAvailablePrimarySpan",
        },
        {
            binding = "Control+Option+R",
            id = "resetWindowSecondarySpan",
        },
        {
            binding = "Option+Minus",
            id = "resizeContainerPrimarySpan.shrink",
        },
        {
            binding = "Option+Equal",
            id = "resizeContainerPrimarySpan.grow",
        },
        {
            binding = "Unassigned",
            id = "resizeWindowPrimarySpan.shrink",
        },
        {
            binding = "Unassigned",
            id = "resizeWindowPrimarySpan.grow",
        },
        {
            binding = "Option+Shift+Minus",
            id = "resizeWindowSecondarySpan.shrink",
        },
        {
            binding = "Option+Shift+Equal",
            id = "resizeWindowSecondarySpan.grow",
        },
        {
            binding = "Option+Shift+B",
            id = "balanceSizes",
        },
        {
            binding = "Unassigned",
            id = "moveToRoot",
        },
        {
            binding = "Unassigned",
            id = "toggleSplit",
        },
        {
            binding = "Unassigned",
            id = "swapSplit",
        },
        {
            binding = "Unassigned",
            id = "setVisibleContainers.0",
        },
        {
            binding = "Unassigned",
            id = "setVisibleContainers.1",
        },
        {
            binding = "Unassigned",
            id = "setVisibleContainers.2",
        },
        {
            binding = "Unassigned",
            id = "setVisibleContainers.3",
        },
        {
            binding = "Unassigned",
            id = "setVisibleContainers.4",
        },
        {
            binding = "Unassigned",
            id = "setVisibleContainers.5",
        },
        {
            binding = "Unassigned",
            id = "resizeGrow.horizontal",
        },
        {
            binding = "Unassigned",
            id = "resizeGrow.vertical",
        },
        {
            binding = "Unassigned",
            id = "resizeShrink.horizontal",
        },
        {
            binding = "Unassigned",
            id = "resizeShrink.vertical",
        },
        {
            binding = "Unassigned",
            id = "resizeFocusedWindow.grow",
        },
        {
            binding = "Unassigned",
            id = "resizeFocusedWindow.shrink",
        },
        {
            binding = "Unassigned",
            id = "resizeInDirection.left",
        },
        {
            binding = "Unassigned",
            id = "resizeInDirection.right",
        },
        {
            binding = "Unassigned",
            id = "resizeInDirection.up",
        },
        {
            binding = "Unassigned",
            id = "resizeInDirection.down",
        },
        {
            binding = "Unassigned",
            id = "preselect.left",
        },
        {
            binding = "Unassigned",
            id = "preselect.right",
        },
        {
            binding = "Unassigned",
            id = "preselect.up",
        },
        {
            binding = "Unassigned",
            id = "preselect.down",
        },
        {
            binding = "Unassigned",
            id = "preselectClear",
        },
        {
            binding = "Unassigned",
            id = "volumeUp",
        },
        {
            binding = "Unassigned",
            id = "volumeDown",
        },
        {
            binding = "Unassigned",
            id = "volumeMute",
        },
        {
            binding = "Unassigned",
            id = "mediaPlayPause",
        },
        {
            binding = "Unassigned",
            id = "mediaNext",
        },
        {
            binding = "Unassigned",
            id = "mediaPrevious",
        },
        {
            binding = "Unassigned",
            id = "toggleShortcutPause",
        },
        {
            binding = "Unassigned",
            id = "beginPrefix",
        },
        {
            binding = "Unassigned",
            id = "toggleWindowMode",
        },
        {
            binding = "Unassigned",
            id = "exitKeyboardMode",
        },
        {
            binding = "Unassigned",
            id = "openShellApp.example",
        },
        {
            binding = "Unassigned",
            id = "newShellAppWindow.example",
        },
        {
            binding = "Option+Command+Z",
            id = "undo",
        },
        {
            binding = "Option+Shift+Command+Z",
            id = "redo",
        },
        {
            binding = "Default",
            id = "palette.mode.windows",
        },
        {
            binding = "Default",
            id = "palette.mode.menu",
        },
        {
            binding = "Default",
            id = "palette.mode.clipboard",
        },
        {
            binding = "Default",
            id = "palette.mode.commands",
        },
        {
            binding = "Default",
            id = "palette.mode.applications",
        },
        {
            binding = "Default",
            id = "palette.mode.files",
        },
        {
            binding = "Default",
            id = "palette.topHit.1",
        },
        {
            binding = "Default",
            id = "palette.topHit.2",
        },
        {
            binding = "Default",
            id = "palette.topHit.3",
        },
        {
            binding = "Default",
            id = "palette.nextGroup",
        },
        {
            binding = "Default",
            id = "palette.previousGroup",
        },
        {
            binding = "Default",
            id = "palette.nextResult",
        },
        {
            binding = "Default",
            id = "palette.previousResult",
        },
        {
            binding = "Default",
            id = "palette.togglePreview",
        },
        {
            binding = "Default",
            id = "palette.quickLook",
        },
        {
            binding = "Default",
            id = "palette.reveal",
        },
        {
            binding = "Default",
            id = "palette.alternate",
        },
        {
            binding = "Default",
            id = "palette.setMark",
        },
        {
            binding = "Default",
            id = "palette.removeMark",
        },
        {
            binding = "Default",
            id = "overview.nextDisplay",
        },
        {
            binding = "Default",
            id = "overview.previousDisplay",
        },
        {
            binding = "Default",
            id = "overview.nextSelection",
        },
        {
            binding = "Default",
            id = "overview.previousSelection",
        },
        {
            binding = "Default",
            id = "overview.closeSelection",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette.windows",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette.menu",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette.clipboard",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette.commands",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette.applications",
        },
        {
            binding = "Unassigned",
            id = "openCommandPalette.files",
        },
        {
            binding = "Option+Shift+R",
            id = "raiseAllFloatingWindows",
        },
        {
            binding = "Unassigned",
            id = "toggleFloatingFocus",
        },
        {
            binding = "Unassigned",
            id = "rescueOffscreenWindows",
        },
        {
            binding = "Unassigned",
            id = "toggleFocusedWindowFloating",
        },
        {
            binding = "Unassigned",
            id = "closeFocusedWindow",
        },
        {
            binding = "Control+Option+M",
            id = "openMenuAnywhere",
        },
        {
            binding = "Unassigned",
            id = "openSettings",
        },
        {
            binding = "Unassigned",
            id = "setWindowMark",
        },
        {
            binding = "Unassigned",
            id = "removeWindowMark",
        },
        {
            binding = "Unassigned",
            id = "toggleWorkspaceBarVisibility",
        },
        {
            binding = "Unassigned",
            id = "toggleHiddenBarPanel",
        },
        {
            binding = "Option+Grave",
            id = "toggleQuakeTerminal",
        },
        {
            binding = "Option+Shift+L",
            id = "toggleWorkspaceLayout",
        },
        {
            binding = "Option+Shift+O",
            id = "toggleOverview",
        },
        {
            binding = "Unassigned",
            id = "toggleSystemStats",
        },
    },
    island = {
        enabled = false,
    },
    keyboardModes = {},
    launcher = {
        appFolders = {},
        cliFolders = {},
        entries = {},
        shell = "system",
        shellExecutable = "",
        terminal = "terminal",
    },
    monitorBarOverrides = {},
    monitorDwindleOverrides = {},
    monitorGapOverrides = {},
    monitorNiriOverrides = {},
    monitorOrientationOverrides = {},
    mouseWarp = {
        constrainToArrangement = false,
        crossingAlignment = "proportional",
        enabled = false,
        margin = 1,
    },
    niri = {
        allowOverscroll = false,
        alwaysCenterSingleColumn = false,
        centerFocusedColumn = "never",
        containerPrimarySpanPresets = {
            0.3333333333333333,
            0.5,
            0.6666666666666666,
        },
        defaultContainerPrimarySpan = 0.5,
        edgeGaps = true,
        edgePeekPercent = 0,
        fitToVisibleContainerCount = false,
        infiniteLoop = false,
        keepExistingWindowWidth = false,
        keepSizeOnUnstack = false,
        keepSizesOnDisplayMove = false,
        keepSizesOnSettingsChange = false,
        keepStripEndsOnScreen = false,
        moveWindowStacksIntoColumn = true,
        overscrollVisibleStripPercent = 5,
        resizeStepPercent = 5,
        shrinkToFit = false,
        singleWindowFit = "fill",
        visibleContainerCount = 2,
    },
    overview = {
        backdrop = {
            alpha = 0,
            blue = 0.08,
            green = 0.05,
            red = 0.05,
        },
        enabled = true,
        invertScrollDirection = false,
        matchFocusBorder = true,
        mouseScrollSpeed = 1,
        windowBorders = {
            hovered = {
                alpha = 1,
                blue = 1,
                green = 0.6,
                red = 0.4,
            },
            normal = {
                alpha = 0.5,
                blue = 0.35,
                green = 0.3,
                red = 0.3,
            },
            selected = {
                alpha = 1,
                blue = 0.4,
                green = 0.8,
                red = 0.3,
            },
        },
        zoom = 1,
    },
    quakeTerminal = {
        animationDuration = 0.2,
        autoHide = false,
        backgroundBlurRadius = 0,
        backgroundEffect = "standardBlur",
        enabled = false,
        heightPercent = 50,
        monitorMode = "focusedWindow",
        opacity = 1,
        position = "center",
        provider = "ghostty",
        widthPercent = 50,
    },
    routing = {
        arrangements = {},
        mode = "macOS",
    },
    scratchpads = {
        labels = {},
    },
    shellPermissions = {
        programs = {},
        services = {
            lyrics = false,
            weather = false,
        },
        widgets = {},
    },
    statusBar = {
        enabled = true,
        showAppNames = false,
        showIcon = false,
        showLayout = false,
        showWorkspaceName = true,
        useWorkspaceId = false,
    },
    statusMenu = {
        hiddenControls = {},
        hiddenMenuItems = {},
        showControlHelp = true,
        showControls = true,
        showMenuItems = true,
    },
    windowSwitcher = {
        commandTab = "activeWorkspace",
        enabled = false,
        optionTab = "allWorkspaces",
        order = "omniLayout",
        scope = "allWorkspaces",
        showFooter = true,
    },
    workspaceBar = {
        autoHide = false,
        autoHideHideDelayMilliseconds = 0,
        autoHideRevealDelayMilliseconds = 0,
        backgroundOpacity = 0.1,
        deduplicateAppIcons = false,
        edgeReveal = true,
        enabled = false,
        excludedBundleIDs = {},
        fullWidth = false,
        fullWidthIgnoresDock = false,
        fullWidthNotchMode = "rightOfNotch",
        height = 24,
        hideEmptyWorkspaces = false,
        hideInNativeFullscreen = false,
        hoverPreviewsEnabled = true,
        iconOverrides = {},
        notchActiveZoneWidth = 180,
        notchMode = "moveBelowMenuBar",
        notificationBadgeRefreshIntervalSeconds = 5,
        notificationBadges = "off",
        position = "overlappingMenuBar",
        reserveLayoutSpace = false,
        revealHoldMilliseconds = 200,
        revealModifier = "off",
        showAccentHighlights = true,
        showFloatingWindows = false,
        showItemBackgrounds = true,
        showLabels = true,
        solidBlackBackground = false,
        systemStatsButton = false,
        transparentBackground = false,
        windowLevel = "popup",
        xOffset = 0,
        yOffset = 0,
    },
    workspaces = {
        {
            displayName = "􀫸",
            id = "AD36F001-C57E-41A5-AC1D-DF5249D007F0",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "1",
        },
        {
            displayName = "􀎬",
            id = "454CECD4-5E9D-4ED1-95D7-979D48817F5F",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "2",
        },
        {
            displayName = "􀒤",
            id = "BEB842B5-E894-4791-9FD1-397C3CDD3538",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "3",
        },
        {
            displayName = "􀙚",
            id = "248AA883-2261-4D45-943C-79C0E46A232B",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "4",
        },
        {
            displayName = "􀓕",
            id = "8B8C45D6-CE9E-41D9-BD50-BE4989D5E3DE",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "5",
        },
        {
            displayName = "􀩼",
            id = "5953F2BF-A378-4266-91B2-287174C4FA4D",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "6",
        },
        {
            displayName = "􁜾",
            id = "A7D5E104-6985-4516-8ED5-07F144F2A33D",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "7",
        },
        {
            displayName = "􀊙",
            id = "0E18F6B0-345A-4078-8B21-33641F07A861",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "8",
        },
        {
            displayName = "􀍡",
            id = "8D4D711C-2B2F-4FEC-86BF-FA952037738A",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "9",
        },
    },
}
return settings
