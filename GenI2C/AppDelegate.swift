//
//  AppDelegate.swift
//  GenI2C
//
//  Created by 梁怀宇 on 2019/5/26.
//  Copyright © 2019 梁怀宇. All rights reserved.
//

import Cocoa
import CryptoKit

var CPUInfo:String = "", NativeDeviceName:String = "", NativePin = "", isVooLoaded:Bool = false, isNameFound:Bool = false, isPinFound:Bool = false
var PCIRoot:String = "PCI0"
var TargetI2CBus:String = "I2C0", GPI0Path:String = "\\_SB.PCI0.GPI0"
var HasGNUMInINI:Bool = false, GPI0NeedsXSTA:Bool = false, GPI0VarsVerifiedFromDSDT:Bool = false, GPI0HasGPEN:Bool = true, GPI0HasGPHD:Bool = true, GPI0ExtraOneVars: [String] = []
var NeedsSkylakeI2CPowerFix:Bool = false, SkylakeSB1Var:String = "", SkylakeHelperScope:String = "\\_SB.PCI0" 
var AutoDetectedDevices: [DetectedI2CDevice] = []
var IsAutoFlowActive: Bool = false
var TPAD:String = "", Device:String = "", DSDTFile:String = "", Paranthesesopen:String = "", Paranthesesclose:String = "", DSDTLine:String = "", scope:String = "", Spacing:String = "", APICNAME:String = "", SLAVName:String = "", GPIONAME:String = "", APICPin:String = "", HexTPAD:String = "", BlockBus:String = "", HexBlockBus:String = "", FolderPath:String = "\(NSHomeDirectory())/Desktop/GenI2C-Interrupt", BlockSSDT = [String](repeating: "", count: 16), GPI0SSDT = [String](repeating: "", count: 16), ScopeSelect:String = "", RenameFile:String = "", HexI2C:String = "", HexI2X:String = ""
var ManualGPIO = [String](repeating: "", count: 9), ManualAPIC = [String](repeating: "", count: 7),  ManualSPED = [String](repeating: "", count: 2), CRSInfo = [String](), OrigCRSInfo = [String](), CNL_H_SPED = [String](repeating: "", count: 48), Code = [String](), lines = [String](), IfLLess = [String](repeating: "", count: 6), IfLEqual = [String](repeating: "", count: 6), If2Brackets = [String](repeating: "", count: 6), MultiScope = [String](repeating: "", count: 6)
var Matched:Bool = false, CRSPatched:Bool = false, ExUSTP:Bool = false, ExSSCN:Bool = false, ExFMCN:Bool = false, ExAPIC:Bool = false, ExSLAV:Bool = false, ExGPIO:Bool = false, CatchSpacing:Bool = false, APICNameLineFound:Bool = false, SLAVNameLineFound:Bool = false, GPIONameLineFound:Bool = false, InterruptEnabled:Bool = false, PollingEnabled:Bool = false, Hetero:Bool = false, BlockI2C:Bool = false, ExI2CM:Bool = false, ExBADR:Bool = false, ExADR0:Bool = false,ExHID2:Bool = false, ExTPID:Bool = false, ExTPLF:Bool = false, ExTPDF:Bool = false, LLess:Bool = false, LEqual:Bool = false, If2BracketsBool:Bool = false, MultiTPAD:Bool = false, MultiScopeBool:Bool = false
var line:Int = 0, i:Int = 0, n:Int = 0, total:Int = 0, APICPinLine:Int = 0, GPIOPinLine:Int = 0, APICPIN:Int = 0, GPIOPIN:Int = 0, GPIOPIN2:Int = 0, GPIOPIN3:Int = 0, APICNameLine:Int = 0, SLAVNameLine:Int = 0, GPIONAMELine:Int = 0, CheckConbLine:Int = 0, Choice:Int = -1, preChoice:Int = -1, ScopeLine:Int = 0, count:Int = 0, CRSLocation:Int = 0, CheckSLAVLocation:Int = 0, CPUChoice:Int = -1, MultiScopeCount:Int = 0, MultiTPADLineCount = [Int](repeating: 0, count: 6), MultiTPADLineCountIndex:Int = 0, MultiTPADUSRSelect:Int = 0, TargetTPAD:Int = 0

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate, NSTextFieldDelegate {

    private var generationErrors: [String] = []

    @IBOutlet weak var mainWindow: NSWindow!
    @IBOutlet weak var VerboseWindow: NSWindow!
    @IBOutlet weak var window: NSWindow!
    @IBOutlet weak var DSDTPath: NSTextField!
    @IBOutlet weak var TabView: NSTabView!
    @IBOutlet weak var Next1: NSButton!
    @IBOutlet weak var Next2: NSButton!
    @IBOutlet weak var Next3: NSButton!
    @IBOutlet weak var Next4: NSButton!
    @IBOutlet weak var DeviceName: NSTextField!
    @IBOutlet weak var Verbose: NSScrollView!
    @IBOutlet weak var InputAPICPin: NSView!
    @IBOutlet weak var APICPinText: NSTextField!
    @IBOutlet weak var Warning: NSTextField!
    @IBOutlet var VerboseTextView: NSTextView!
    @IBOutlet var RenameLabel: NSTextView!
    @IBOutlet weak var StateLabel: NSTextField!
    @IBOutlet weak var VersionLabel: NSTextField!
    @IBOutlet weak var IONameLabel: NSTextField!
    @IBOutlet weak var ModeLabel: NSTextField!
    @IBOutlet weak var PinLabel: NSTextField!
    @IBOutlet weak var DeviceNameLabel: NSTextField!
    @IBOutlet weak var CPUModelLabel: NSTextField!
    @IBOutlet weak var SatelliteLabel: NSTextField!
    @IBOutlet weak var SelectDeviceView: NSView!
    @IBOutlet weak var ScopeRadio0: NSButton!
    @IBOutlet weak var ScopeRadio1: NSButton!
    @IBOutlet weak var ScopeRadio2: NSButton!
    @IBOutlet weak var ScopeRadio3: NSButton!
    @IBOutlet weak var AMLPath: NSTextField!
    @IBOutlet weak var Decomplie: NSButton!
    @IBOutlet var DisassemblerVerbose: NSTextView!
    @IBOutlet weak var MainTab: NSTabView!
    @IBOutlet weak var Information: NSTabViewItem!
    @IBOutlet weak var GenSSDTTab: NSTabViewItem!
    @IBOutlet weak var Disassembler: NSTabViewItem!
    @IBOutlet weak var About: NSTabViewItem!
    @IBOutlet weak var Gen4ThisComputer: NSButton!
    @IBOutlet weak var IssueLabel: NSTextFieldCell!
    @IBOutlet weak var GenStep2: NSTabViewItem!
    @IBOutlet weak var GenStep4: NSTabViewItem!
    @IBOutlet weak var Diagnosis: NSTabViewItem!
    @IBOutlet weak var Indicator1: NSProgressIndicator!
    @IBOutlet weak var Indicator2: NSProgressIndicator!
    @IBOutlet weak var Indicator3: NSProgressIndicator!
    @IBOutlet weak var Indicator4: NSProgressIndicator!
    @IBOutlet weak var Indicator5: NSProgressIndicator!
    @IBOutlet weak var Indicator6: NSProgressIndicator!
    @IBOutlet weak var State1: NSImageView!
    @IBOutlet weak var State2: NSImageView!
    @IBOutlet weak var State3: NSImageView!
    @IBOutlet weak var State4: NSImageView!
    @IBOutlet weak var State5: NSImageView!
    @IBOutlet weak var State6: NSImageView!
    @IBOutlet var ErrorLabel: NSTextView!
    @IBOutlet weak var DiagnosisScrollView: NSScrollView!
    @IBOutlet weak var Version: NSTextField!
    
    let SelectDevice = NSAlert()
    var alert = NSAlert()
    var debugTabItem: NSTabViewItem?
    var debugTabTextView: NSTextView?
    let debugToolbarIdentifier = NSToolbarItem.Identifier("GenI2CDebugToolbarItem")
    
    @IBAction func InformationClick(_ sender: Any) {
        MainTab.selectTabViewItem(Information)
    }
    
    @IBAction func GenSSDTClick(_ sender: Any) {
        MainTab.selectTabViewItem(GenSSDTTab)
    }
    
    @IBAction func DiagnosisClick(_ sender: Any) {
        MainTab.selectTabViewItem(Diagnosis)
    }
    
    @IBAction func DisassemblerClick(_ sender: Any) {
        MainTab.selectTabViewItem(Disassembler)
    }
    
    @IBAction func SelectMode(_ sender: Any) {
        guard let btn = sender as? NSButton else { return }
        Choice = btn.tag
        Next4.isEnabled = true
    }
    
    @IBAction func AboutClick(_ sender: Any) {
        MainTab.selectTabViewItem(About)
    }
    
    @IBAction func SelectDevice(_ sender: Any) {
        guard let btn = sender as? NSButton else { return }
        MultiTPADUSRSelect = btn.tag
        guard MultiScope.indices.contains(MultiTPADUSRSelect) else { return }
        scope = MultiScope[MultiTPADUSRSelect]
        SelectDevice.buttons[0].isEnabled = true
        verbose(text: "Choice : \(btn.tag)")
    }
    
        @IBAction func SelectPresetDevice(_ sender: NSPopUpButton) {
        if let title = sender.selectedItem?.title {
            let cleanTitle = title.replacingOccurrences(of: "★ ", with: "")
            if cleanTitle.count >= 4 {
                let code = String(cleanTitle.prefix(4))
                DeviceName.stringValue = code
                TPAD = code
                Device = "Device (\(TPAD))"
                Next2.isEnabled = true
            }
        }
    }

    @IBAction func SelectCPU(_ sender: Any) {
        guard let btn = sender as? NSButton else { return }
        CPUChoice = btn.tag
        Next3.isEnabled = true
    }
    
    @IBAction func InputAPICPin(_ sender: Any) {
        if APICPinText.stringValue.count >= 2 {
            let index = APICPinText.stringValue.index(APICPinText.stringValue.startIndex, offsetBy: 2)
            if String(APICPinText.stringValue[..<index]) == "0x" && APICPinText.stringValue.count == 4  {
                if Int(strtoul(APICPinText.stringValue, nil, 16)) >= 24 && Int(strtoul(APICPinText.stringValue, nil, 16)) <= 119 {
                    alert.buttons[0].isEnabled = true
                    Warning.stringValue = ""
                    APICPin = APICPinText.stringValue
                    APICPIN = Int(strtoul(APICPin, nil, 16))
                    verbose(text: "APIC Pin you input is \(APICPin)\n")
                } else {
                    alert.buttons[0].isEnabled = false
                    Warning.stringValue = NSLocalizedString("APIC Pin should be between 0x18 and 0x77", comment: "")
                }
            } else {
                alert.buttons[0].isEnabled = false
            }
        } else {
            alert.buttons[0].isEnabled = false
        }
    }
    
    func isValidDecompiledDSDT(atPath path: String) -> Bool {
        let url = URL(fileURLWithPath: path)
        guard url.pathExtension.lowercased() == "dsl",
              let content = try? String(contentsOf: url, encoding: .utf8) else {
            return false
        }
        // Verifica che il DefinitionBlock dichiari una tabella DSDT e non SSDT o altre tabelle ACPI
        return content.range(of: #"DefinitionBlock\s*\([^)]*"DSDT""#, options: .regularExpression) != nil
    }

    @IBAction func SelectDSDTButtom(_ sender: Any) {
        let openPanel:NSOpenPanel = NSOpenPanel()
        openPanel.canChooseDirectories = false
        openPanel.canChooseFiles = true
        openPanel.allowedFileTypes = ["dsl"]
        openPanel.allowsMultipleSelection = false
        openPanel.orderFrontRegardless()
        openPanel.beginSheetModal(for: window, completionHandler: {result in
            if (result == NSApplication.ModalResponse.OK), let selectedURL = openPanel.urls.first {
                openPanel.close()
                let path = selectedURL.path
                guard self.isValidDecompiledDSDT(atPath: path) else {
                    self.Next1.isEnabled = false
                    self.Pop_up(
                        messageText: NSLocalizedString("Invalid DSDT File", comment: ""),
                        informativeText: NSLocalizedString("Only decompiled DSDT (.dsl) files are supported. Other ACPI tables (SSDT, FACP, APIC, etc.) are ignored. Use the Disassemble tab first to convert DSDT.aml into DSDT.dsl.", comment: "")
                    )
                    return
                }
                if let registered = ACPIRename.registerInputPaths(paths: [path]) {
                    DSDTFile = registered
                    self.DSDTPath.stringValue = path
                    self.verbose(text: "Loaded DSDT (.dsl): \(registered)\n")
                    self.Next1.isEnabled = true
                }
            }
        })
    }

    @IBAction func Gen4ThisComputerAction(_ sender: NSButton) {
        if sender.state == .on {
            if DSDTFile.isEmpty || DSDTPath.stringValue.hasPrefix("Live BIOS DSDT") {
                if let liveDSL = ACPIRename.extractLiveDSDT() {
                    DSDTFile = liveDSL
                    DSDTPath.stringValue = "Live BIOS DSDT (\(NativeDeviceName))"
                    Next1.isEnabled = true
                    verbose(text: "Extracted Live BIOS DSDT: \(liveDSL)\n")
                } else {
                    sender.state = .off
                    Pop_up(messageText: NSLocalizedString("Warning", comment: ""), informativeText: "Unable to extract Live BIOS DSDT. Please select a DSDT file manually.")
                }
            } else {
                Next1.isEnabled = true
            }
        } else {
            if DSDTPath.stringValue.hasPrefix("Live BIOS DSDT") {
                DSDTFile = ""
                DSDTPath.stringValue = ""
                ACPIRename.loadedAMLData = nil
                ACPIRename.originalDSDTPath = ""
                Next1.isEnabled = false
            }
        }
    }

    func detectCPUChoiceAutomatically(dsdtText: String) -> Int {
        let cleanCPU = CPUInfo.trimmingCharacters(in: .whitespacesAndNewlines)
        var CPUModel = ""
        if let range = cleanCPU.range(of: #"i[3579]-([0-9]{4,5}[A-Z0-9]*)"#, options: .regularExpression) {
            let token = String(cleanCPU[range])
            if let dash = token.firstIndex(of: "-") {
                CPUModel = String(token[token.index(after: dash)...])
            }
        }
        if Gen4ThisComputer.state.rawValue == 1 && !CPUModel.isEmpty {
            if CPUModel.hasPrefix("4") || CPUModel.hasPrefix("5") { return 3 }
            if CPUModel.hasPrefix("6") { return 0 }
            if CPUModel.hasPrefix("7") { return 1 }
            if CPUModel.hasPrefix("8") {
                if CPUModel.hasSuffix("H") { return 1 }
                if CPUModel.hasPrefix("8130") || CPUModel.hasPrefix("8250") || CPUModel.hasPrefix("8350") || CPUModel.hasPrefix("8550") || CPUModel.hasPrefix("8650") {
                    return 1
                }
                if CPUModel.hasSuffix("U") { return 2 }
            }
            if CPUModel.hasPrefix("9") { return 1 }
            if CPUModel.count >= 5, let gen = Int(CPUModel.prefix(2)), gen >= 10 && gen <= 15 {
                if CPUModel.hasSuffix("U") || CPUModel.hasSuffix("P") || CPUModel.contains("G") { return 2 }
                return 1
            }
        }
        let hasPC00 = dsdtText.range(of: #"Device\s*\(\s*PC00\b"#, options: .regularExpression) != nil
        if hasPC00 { return 2 }
        if dsdtText.contains("0x9D60") || dsdtText.contains("0xA160") { return 0 }
        if dsdtText.contains("0xA368") || dsdtText.contains("0x02E8") || dsdtText.contains("0x06E8") || dsdtText.contains("0x9DC5") { return 2 }
        return -1
    }

    func populateDetectedDevicesInDropdown(_ devices: [DetectedI2CDevice], hideGenericPresets: Bool) {
        guard let step2View = GenStep2.view else { return }
        func findPopUp(in view: NSView) -> NSPopUpButton? {
            if let pop = view as? NSPopUpButton { return pop }
            for sub in view.subviews {
                if let found = findPopUp(in: sub) { return found }
            }
            return nil
        }
        guard let popUp = findPopUp(in: step2View), let menu = popUp.menu else { return }
        for item in menu.items where item.tag == 999 {
            menu.removeItem(item)
        }
        for item in menu.items where item.tag != 999 && item != menu.items.first {
            item.isHidden = hideGenericPresets && !devices.isEmpty
        }
        guard !devices.isEmpty else {
            if let first = menu.items.first { popUp.select(first) }
            return
        }
        var firstItem: NSMenuItem? = nil
        for (idx, dev) in devices.enumerated() {
            let item = NSMenuItem(
                title: "★ \(dev.name) (\(dev.source == "IOACPIPlane" ? "Active" : "DSDT") on I2C\(dev.bus) - \(dev.kind))",
                action: #selector(SelectPresetDevice(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = 999
            item.toolTip = "Detected via \(dev.source) on bus I2C\(dev.bus)"
            menu.insertItem(item, at: 1 + idx)
            if idx == 0 { firstItem = item }
        }
        if let first = firstItem, let firstDev = devices.first {
            popUp.select(first)
            DeviceName.stringValue = firstDev.name
            TPAD = firstDev.name
            Device = "Device (\(firstDev.name))"
            Next2.isEnabled = true
        }
    }

    func updateAutoDetectSummaryInStep4() {
        let cpuNames = [
            0: "6th Gen Skylake",
            1: "7th Gen Kaby Lake & 8th Gen Kaby Lake-R (U/H/S/K)",
            2: "8th-14th Gen U/P/G/H (Whiskey/Comet/Tiger/Alder/Raptor Lake)",
            3: "Manual / Custom"
        ]
        let cpuDesc = cpuNames[CPUChoice] ?? "Unknown"
        let busDesc = scope.isEmpty ? (AutoDetectedDevices.first(where: { $0.name == TPAD })?.bus ?? "Auto") : scope
        let srcDesc = (Gen4ThisComputer.state.rawValue == 1) ? "Live BIOS + IOACPIPlane" : "DSDT.dsl"

        var summary = "======================================\n"
        summary += "  AUTO-DETECTED CONFIGURATION\n"
        summary += "======================================\n"
        summary += "  • Target Device:  \(TPAD) (Bus I2C\(busDesc))\n"
        summary += "  • PCI Root Bus:   \(PCIRoot)\n"
        summary += "  • CPU Profile:    \(cpuDesc)\n"
        summary += "  • Detection Mode: \(srcDesc)\n\n"
        summary += "Choose Interrupt or Polling above and click Generate.\n"
        summary += "(Click 'Back' to select a different device or CPU manually)"
        RenameLabel.string = summary
    }

    @IBAction func Next1(_ sender: Any) {
        IsAutoFlowActive = false
        AutoDetectedDevices.removeAll()

        if Gen4ThisComputer.state.rawValue == 1 && DSDTFile.isEmpty {
            if let liveDSL = ACPIRename.extractLiveDSDT() {
                DSDTFile = liveDSL
                DSDTPath.stringValue = "Live BIOS DSDT (\(NativeDeviceName))"
            }
        }

        let dsdtText = (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? ""
        var detected: [DetectedI2CDevice] = []
        if Gen4ThisComputer.state.rawValue == 1 {
            detected = ACPIRename.scanLiveIOACPIPlane()
            if detected.isEmpty && !dsdtText.isEmpty {
                detected = ACPIRename.scanDSDTDevices(dslText: dsdtText)
            }
        } else if !dsdtText.isEmpty {
            detected = ACPIRename.scanDSDTDevices(dslText: dsdtText)
        }
        detected.sort { a, b in
            if a.kind != b.kind { return a.kind == "Touchpad" }
            return a.name < b.name
        }
        AutoDetectedDevices = detected

        let autoCPU = detectCPUChoiceAutomatically(dsdtText: dsdtText)
        if autoCPU != -1 {
            CPUChoice = autoCPU
            Next3.isEnabled = true
            if TabView.tabViewItems.count > 2, let cpuView = TabView.tabViewItems[2].view {
                func syncCPURadios(in view: NSView) {
                    if let btn = view as? NSButton, btn.action == #selector(SelectCPU(_:)) {
                        btn.state = (btn.tag == autoCPU) ? .on : .off
                    }
                    for sub in view.subviews { syncCPURadios(in: sub) }
                }
                syncCPURadios(in: cpuView)
            }
        }

        if Gen4ThisComputer.state.rawValue == 1 {
            if detected.count == 1 {
                let onlyDev = detected[0]
                TPAD = onlyDev.name
                Device = "Device (\(TPAD))"
                HexTPAD = Data(TPAD.utf8).map { String(format: "%02x", $0) }.joined()
                IsAutoFlowActive = true
                if CPUChoice != -1 {
                    Countline()
                } else {
                    TabView.selectTabViewItem(GenStep2)
                }
            } else {
                IsAutoFlowActive = true
                populateDetectedDevicesInDropdown(detected, hideGenericPresets: true)
                TabView.selectTabViewItem(GenStep2)
            }
        } else {
            IsAutoFlowActive = false
            populateDetectedDevicesInDropdown(detected, hideGenericPresets: false)
            TabView.selectTabViewItem(GenStep2)
        }
    }

    @IBAction func Next3(_ sender: Any) {
        guard CPUChoice != -1 else { return }
        TabView.selectNextTabViewItem(Any?.self)
    }
    
    @IBAction func Next2(_ sender: Any) {
        guard !TPAD.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        verbose(text: "\nDevice: \(TPAD)\n")
        HexTPAD = Data(TPAD.utf8).map{String(format: "%02x", $0)}.joined()
        verbose(text: "\(HexTPAD)\n")
        Countline()
    }
    
    @IBAction func Next4(_ sender: Any) {
        guard Choice == 0 || Choice == 1 else { return }
        generationErrors.removeAll()
        TabView.selectNextTabViewItem(Any?.self)
        if Choice == 0 {
            FolderPath = "\(NSHomeDirectory())/Desktop/GenI2C-Interrupt"
            verbose(text: "Selection: Interrupt (APIC or GPIO)\n")
        } else {
            FolderPath = "\(NSHomeDirectory())/Desktop/GenI2C-Polling"
            verbose(text: "Selection: Polling\n")
        }
        preChoice = Choice
        CRSPatched = false
        Analysis2()
    }
    @IBAction func Back2(_ sender: Any) {
        TabView.selectPreviousTabViewItem(Any?.self)
    }
    @IBAction func Back3(_ sender: Any) {
        TabView.selectPreviousTabViewItem(Any?.self)
    }
    @IBAction func Back4(_ sender: Any) {
        if IsAutoFlowActive {
            IsAutoFlowActive = false
            populateDetectedDevicesInDropdown(AutoDetectedDevices, hideGenericPresets: false)
            TabView.selectTabViewItem(GenStep2)
        } else {
            TabView.selectPreviousTabViewItem(Any?.self)
        }
    }
    
    func Countline() {
        print("Countline()")
        verbose(text: "Start func : Countline()")
        let readHandler =  FileHandle(forReadingAtPath: DSDTFile)
        let data = readHandler?.readDataToEndOfFile()
        let readString = String(data: data!, encoding: String.Encoding.utf8)
        Matched = false
        MultiTPAD = false
        MultiScopeBool = false
        MultiScopeCount = 0
        MultiScope = [String](repeating: "", count: 6)
        MultiTPADLineCountIndex = 0
        MultiTPADLineCount = [Int](repeating: 0, count: 6)
        line = 0
        lines = (readString?.components(separatedBy: "\n"))!
        count = lines.count
        ExUSTP = false
        ExSSCN = false
        ExFMCN = false
        GPIOPIN = 0
        GPIOPIN2 = 0
        GPIOPIN3 = 0
        APICPIN = 0
        Paranthesesopen = ""
        Paranthesesclose = ""
        total = 0
        if ACPIRename.loadedAMLTables.isEmpty && !ACPIRename.originalDSDTPath.lowercased().hasSuffix(".aml") {
            ACPIRename.loadedAMLData = nil
        }
        PCIRoot = (readString!.range(of: #"Device\s*\(\s*PC00\s*\)"#, options: .regularExpression) != nil) ? "PC00" : "PCI0"
        if readString!.contains("Scope (_SB)\n    {\n        Device (GPI0)") || readString!.contains("Scope (\\_SB)\n    {\n        Device (GPI0)") || readString!.contains("Scope (_SB.GPI0)") || readString!.contains("Scope (\\_SB.GPI0)") {
            GPI0Path = "\\_SB.GPI0"
        } else {
            GPI0Path = "\\_SB.\(PCIRoot).GPI0"
        }
        ExAPIC = false
        ExSLAV = false
        ExGPIO = false
        ExI2CM = false
        CRSPatched = false
        Hetero = false
        APICNameLineFound = false
        SLAVNameLineFound = false
        GPIONameLineFound = false
        CatchSpacing = false
        scope = ""
        TargetTPAD = 0
        APICPIN = 0
        GPIOPIN = 0
        OrigCRSInfo = []
        HasGNUMInINI = false
        GPI0VarsVerifiedFromDSDT = false
        GPI0HasGPEN = true
        GPI0HasGPHD = true
        GPI0NeedsXSTA = false
        GPI0ExtraOneVars = []
        if let gpi0Range = readString!.range(of: #"Device\s*\(\s*GPI0\s*\)\s*\{[\s\S]{0,3000}"#, options: .regularExpression) {
            let gpi0Snippet = String(readString![gpi0Range])
            var staSnippet = gpi0Snippet
            if let staRange = gpi0Snippet.range(of: #"Method\s*\(\s*_STA[\s\S]{0,900}"#, options: .regularExpression) {
                staSnippet = String(gpi0Snippet[staRange])
            }
            GPI0VarsVerifiedFromDSDT = true
            GPI0HasGPEN = staSnippet.range(of: #"\bGPEN\b"#, options: .regularExpression) != nil
            GPI0HasGPHD = staSnippet.range(of: #"\bGPHD\b"#, options: .regularExpression) != nil
            for candidateVar in ["GPMN", "GPOE", "GP00"] {
                if staSnippet.range(of: "\\b\(candidateVar)\\b", options: .regularExpression) != nil && !GPI0ExtraOneVars.contains(candidateVar) {
                    GPI0ExtraOneVars.append(candidateVar)
                }
            }
        }
        var currentParentI2C:String = ""
        while line < count
        {
            DSDTLine = lines[line]
            line += 1
            for busIdx in ["0", "1", "2", "3", "4", "5"] {
                if DSDTLine.contains("I2C\(busIdx)") && (DSDTLine.contains("Scope (") || DSDTLine.contains("Device (")) {
                    currentParentI2C = busIdx
                }
            }
            if DSDTLine.contains("If (USTP)"){
                verbose(text: "Found for USTP in DSDT at line \(line)\n")
                ExUSTP = true
            }
            if DSDTLine.contains("SSCN"){
                verbose(text: "Found for SSCN in DSDT at line \(line)\n")
                ExSSCN = true
            }
            if DSDTLine.contains("FMCN"){
                verbose(text: "Found for FMCN in DSDT at line \(line)\n")
                ExFMCN = true
            }
            var spaceopen, spaceclose, startline:Int
            if DSDTLine.contains(Device){
                if Matched {
                    MultiTPAD = true
                    MultiScopeBool = false
                    total = 0
                }
                verbose(text: "Found for \(Device) in DSDT at line \(line)\n")
                startline = line
                Paranthesesopen = lines[line]
                line += 1
                spaceopen = Paranthesesopen.positionOf(sub: "{")
                repeat{
                    Paranthesesclose = lines[line]
                    line += 1
                    spaceclose = Paranthesesclose.positionOf(sub: "}")
                    let i2cTag = "_SB.\(PCIRoot).I2C"
                    if Paranthesesclose.contains(i2cTag) {
                        let detectedBus = String(Paranthesesclose[Paranthesesclose.index(Paranthesesclose.startIndex ,offsetBy: Paranthesesclose.positionOf(sub: i2cTag) + i2cTag.count)])
                        if MultiScopeBool {
                            if MultiScope[MultiScopeCount - 1] != detectedBus {
                                MultiScope[MultiScopeCount] = detectedBus
                                MultiScopeCount += 1
                            }
                        } else {
                            MultiScope[MultiScopeCount] = detectedBus
                            MultiScopeCount += 1
                            MultiScopeBool = true
                        }
                    }
                } while spaceclose != spaceopen
                if total == 0 {
                    total += (line - startline)
                }
                else{
                    total += (line - startline) + 1
                }
                if MultiScopeBool == false && currentParentI2C != "" {
                    MultiScope[MultiScopeCount] = currentParentI2C
                    MultiScopeCount += 1
                }
                Matched = true
                MultiTPADLineCount[MultiTPADLineCountIndex] = total
                MultiTPADLineCountIndex += 1
            }
        }
        if Matched == false{
            TabView.selectTabViewItem(GenStep2)
            verbose(text: "No Device Found\n")
            let noDevice = NSAlert()
            noDevice.messageText = NSLocalizedString("No Device Found", comment: "")
            noDevice.informativeText = NSLocalizedString("There is no ", comment: "") + TPAD + NSLocalizedString(" in your DSDT. Please input again or exit", comment: "")
            noDevice.alertStyle = .informational
            noDevice.addButton(withTitle: NSLocalizedString("Input again", comment: ""))
            noDevice.addButton(withTitle: NSLocalizedString("Exit", comment: ""))
            verbose(text: "Pop-up to ask if input again")
            noDevice.beginSheetModal(for: self.window, completionHandler: {response -> Void in
                if response.rawValue == 1001 {
                    self.verbose(text: "Exit")
                    exit(0)
                } else {
                    self.TabView.selectTabViewItem(self.GenStep2)
                }
            })
        } else {
            if Gen4ThisComputer.state.rawValue == 1 && CPUChoice != -1 {
                TabView.selectTabViewItem(GenStep4)
                updateAutoDetectSummaryInStep4()
            } else {
                TabView.selectTabViewItem(at: 2)
            }
            preAnalysis()
        }
    }
    
    func refreshBusTimingFlags(dslText: String) {
        guard !scope.isEmpty, !dslText.isEmpty else { return }
        let allLines = dslText.components(separatedBy: "\n")
        var busLines: [String] = []
        var capturing = false
        var sawOpen = false
        var depth = 0
        let pat = "(?:Device|Scope)\\s*\\(\\s*(?:_SB_?\\.(?:PCI0|PC00)\\.)?I2C" + NSRegularExpression.escapedPattern(for: scope) + "\\s*\\)"
        for l in allLines {
            if !capturing && l.range(of: pat, options: .regularExpression) != nil {
                capturing = true
                sawOpen = false
                depth = 0
            }
            if capturing {
                busLines.append(l)
                let opens = l.filter { $0 == "{" }.count
                let closes = l.filter { $0 == "}" }.count
                if opens > 0 { sawOpen = true }
                depth += opens - closes
                if sawOpen && depth <= 0 {
                    capturing = false
                }
            }
        }
        if !busLines.isEmpty {
            let busBlock = busLines.joined(separator: "\n")
            ExSSCN = busBlock.range(of: #"\bSSCN\b"#, options: .regularExpression) != nil
            ExFMCN = busBlock.range(of: #"\bFMCN\b"#, options: .regularExpression) != nil
            if busBlock.contains("If (USTP)") || busBlock.range(of: #"\bUSTP\b"#, options: .regularExpression) != nil {
                ExUSTP = true
            }
        }
    }

    func detectSkylakeEmptyI2CPowerBug(dslText: String) {
        NeedsSkylakeI2CPowerFix = false
        SkylakeSB1Var = ""
        SkylakeHelperScope = "\\_SB.\(PCIRoot)"
        guard !scope.isEmpty, !dslText.isEmpty else { return }

        let sb1Candidate = "SB1\(scope)"
        let smdCandidate = "SMD\(scope)"
        let hasGETD = dslText.range(of: #"Method\s*\(\s*GETD\b"#, options: .regularExpression) != nil
        let hasLPD0 = dslText.range(of: #"Method\s*\(\s*LPD0\b"#, options: .regularExpression) != nil
        let hasLPD3 = dslText.range(of: #"Method\s*\(\s*LPD3\b"#, options: .regularExpression) != nil
        let hasSB1 = dslText.range(of: "\\b" + NSRegularExpression.escapedPattern(for: sb1Candidate) + "\\b", options: .regularExpression) != nil
        guard hasGETD && hasLPD0 && hasLPD3 && hasSB1 else { return }

        // Caso 1 (Skylake OEM tipo Acer/ASUS): in PCI mode (SMD<scope> == 0x02) I2C<scope> ha solo _ADR/_DSM senza _PSC/_PS0/_PS3
        let pciModePattern = "LEqual\\s*\\(\\s*" + NSRegularExpression.escapedPattern(for: smdCandidate) + "\\s*,\\s*0x02\\s*\\)"
        let hasPciModeWithoutPM = dslText.range(of: pciModePattern, options: .regularExpression) != nil

        // Caso 2: Device (I2C<scope>) completamente privo di _PS0/_PS3/_PSC
        let allLines = dslText.components(separatedBy: "\n")
        var i2cLines: [String] = []
        var capturing = false
        var sawOpeningBrace = false
        var braceBalance = 0
        let i2cPattern = "Device\\s*\\(\\s*I2C" + NSRegularExpression.escapedPattern(for: scope) + "\\s*\\)"
        for l in allLines {
            if !capturing && l.range(of: i2cPattern, options: .regularExpression) != nil {
                capturing = true
            }
            if capturing {
                i2cLines.append(l)
                let opens = l.filter { $0 == "{" }.count
                let closes = l.filter { $0 == "}" }.count
                if opens > 0 { sawOpeningBrace = true }
                braceBalance += opens - closes
                if sawOpeningBrace && braceBalance <= 0 {
                    break
                }
            }
        }
        let i2cBlock = i2cLines.joined(separator: "\n")
        let hasPS0 = i2cBlock.range(of: #"Method\s*\(\s*_PS0\b"#, options: .regularExpression) != nil
        let hasPS3 = i2cBlock.range(of: #"Method\s*\(\s*_PS3\b"#, options: .regularExpression) != nil
        let hasPSC = i2cBlock.range(of: #"Method\s*\(\s*_PSC\b"#, options: .regularExpression) != nil

        if hasPciModeWithoutPM || (!i2cLines.isEmpty && !hasPS0 && !hasPS3 && !hasPSC) {
            NeedsSkylakeI2CPowerFix = true
            SkylakeSB1Var = sb1Candidate
            verbose(text: "Detected Skylake PCI-mode I2C\(scope) missing _PSC/_PS0/_PS3: injecting power methods with \(sb1Candidate)\n")
        }
    }

    func preAnalysis() {
        verbose(text: "Start func : preAnalysis()")
        if MultiTPAD {
            let radios: [NSButton] = [ScopeRadio0, ScopeRadio1, ScopeRadio2, ScopeRadio3]
            SelectDeviceView.setFrameSize(NSSize(width: 290, height: 22))
            for (idx, radio) in radios.enumerated() {
                radio.isHidden = true
                radio.state = .off
                radio.frame = NSRect(x: idx * 72, y: 0, width: 68, height: 20)
            }
            let validScopes = MultiScope.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            for (idx, busVal) in validScopes.prefix(4).enumerated() {
                radios[idx].isHidden = false
                radios[idx].title = "I2C" + busVal
                radios[idx].sizeToFit()
            }
            SelectDevice.accessoryView = SelectDeviceView
            SelectDevice.informativeText = NSLocalizedString("Multiple ", comment: "") + TPAD + NSLocalizedString(" found in the DSDT\nWhich Path is the Correct one?", comment: "")
            SelectDevice.alertStyle = .informational
            if SelectDevice.buttons.isEmpty {
                SelectDevice.addButton(withTitle: NSLocalizedString("OK", comment: ""))
            }
            SelectDevice.buttons[0].isEnabled = false
            verbose(text: "Pop-up to ask which is the correct device path")
            SelectDevice.beginSheetModal(for: self.window, completionHandler: {respose -> Void in self.Analysis()})
        } else {
            Analysis()
        }
    }
    
    func resolveCRSResourceOffsets(in line: String) -> String {
        var out = line
        if out.contains("._CRS._Y") {
            if out.contains("._ADR") {
                out = out.replacingOccurrences(of: #"\\_SB\.[A-Z0-9_]+\.I2C[0-9A-F]\.[A-Z0-9_]+\._CRS\._Y[0-9A-F]{2}\._ADR"#, with: "0x0010", options: .regularExpression)
            }
            if out.contains("._SPE") {
                out = out.replacingOccurrences(of: #"\\_SB\.[A-Z0-9_]+\.I2C[0-9A-F]\.[A-Z0-9_]+\._CRS\._Y[0-9A-F]{2}\._SPE"#, with: "0x000C", options: .regularExpression)
            }
            if out.contains("._INT") {
                out = out.replacingOccurrences(of: #"\\_SB\.[A-Z0-9_]+\.I2C[0-9A-F]\.[A-Z0-9_]+\._CRS\._Y[0-9A-F]{2}\._INT"#, with: "0x0005", options: .regularExpression)
            }
            out = out.replacingOccurrences(of: #"\\_SB\.[A-Z0-9_]+\.I2C[0-9A-F]\.[A-Z0-9_]+\._CRS\.(_Y[0-9A-F]{2}\._[A-Z0-9_]+)"#, with: "$1", options: .regularExpression)
        }
        return out
    }

    func acpiSymbolObjType(_ sym: String, in dsl: String) -> String {
        let esc = NSRegularExpression.escapedPattern(for: sym)
        if dsl.range(of: "\\bMethod\\s*\\(\\s*" + esc + "\\b", options: .regularExpression) != nil {
            return "MethodObj"
        }
        if dsl.range(of: "\\bName\\s*\\(\\s*" + esc + "\\b", options: .regularExpression) != nil {
            return "IntObj"
        }
        return "FieldUnitObj"
    }

    func Analysis() {
        print("Analysis()")
        verbose(text: "Start func : Analysis()")
        if MultiTPAD {
            Code = [String](repeating: "", count: MultiTPADLineCount[MultiTPADUSRSelect] + 1)
        } else {
            Code = [String](repeating: "", count: total + 1)
        }
        line = 0
        DSDTLine = ""
        Paranthesesopen = ""
        Paranthesesclose = ""
        i = 0
        TargetTPAD = 0
        var activeParentBus = ""
        var selectedParentBus = ""
        while line < count - 1 {
            DSDTLine = lines[line]
            line += 1
            for busIdx in ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D", "E", "F"] {
                if DSDTLine.contains("I2C\(busIdx)") && (DSDTLine.contains("Scope (") || DSDTLine.contains("Device (")) {
                    activeParentBus = busIdx
                }
            }
            if DSDTLine.contains(Device) {
                if (MultiTPAD && TargetTPAD == MultiTPADUSRSelect) || MultiTPAD == false {
                    selectedParentBus = activeParentBus
                    var spaceopen, spaceclose:Int
                    while i >= Code.count { Code.append("") }
                    Code[i] = DSDTLine
                    i += 1
                    Paranthesesopen = lines[line]
                    line += 1
                    while i >= Code.count { Code.append("") }
                    Code[i] = Paranthesesopen
                    i += 1
                    spaceopen = Paranthesesopen.positionOf(sub: "{")
                    repeat {
                        Paranthesesclose = lines[line]
                        line += 1
                        spaceclose = Paranthesesclose.positionOf(sub: "}")
                        while i >= Code.count { Code.append("") }
                        Code[i] = Paranthesesclose
                        i += 1
                    } while spaceopen != spaceclose
                }
                TargetTPAD = TargetTPAD + 1
            }
        }
        if !selectedParentBus.isEmpty {
            scope = selectedParentBus
        }
        for i in 0...total {
            if Code[i].contains("Method (_CRS,") {
                var CRSStart, CRSEnd, CRSRangeScan:Int
                CRSRangeScan = i + 1
                CRSStart = Code[CRSRangeScan].positionOf(sub: "{") - 1
                repeat {
                    CRSEnd = Code[CRSRangeScan].positionOf(sub: "}") - 1
                    CRSRangeScan += 1
                } while CRSStart != CRSEnd
                n = CRSRangeScan - i
                CRSLocation = i
                CRSInfo = [String](repeating: "", count: n + 1)
                n = 0
                for CRSInfoLine in i...(CRSRangeScan - 1) {
                    CRSInfo[n] = Code[CRSInfoLine]
                    n += 1
                }
                OrigCRSInfo = CRSInfo
            } else if Code[i].contains("Method (XCRS,") {
                verbose(text: "\nRenamed _CRS detected!\nPlease use an error-corrected vanilla DSDT instead!\n")
                Pop_up(messageText: NSLocalizedString("Renamed _CRS detected!", comment: ""), informativeText: NSLocalizedString("Please use an error-corrected vanilla DSDT instead!", comment: ""))
                TabView.selectTabViewItem(GenStep2)
                return
            }
            if Code[i].contains("GNUM (") || Code[i].contains("GNUM(") {
                HasGNUMInINI = true
                verbose(text: "Dynamic GNUM() GPIO pin assignment detected in \(TPAD)\n")
            }
            if Code[i].contains("GpioInt") {
                if ExGPIO == true {
                    GPIONameLineFound = false
                }
                verbose(text: "Native GpioInt Found in \(TPAD) at line \(i)\n")
                ExGPIO = true
                GPIONAMELine = i
                for GPIONAMELine in (1...GPIONAMELine).reversed() {
                    if Code[GPIONAMELine].contains("Name (SBF") && GPIONameLineFound == false {
                        let str = Code[GPIONAMELine]
                        let index1 = str.index(str.startIndex, offsetBy: (Code[GPIONAMELine].positionOf(sub: "SBF")))
                        let index2 = str.index(str.startIndex, offsetBy: (Code[GPIONAMELine].positionOf(sub: "SBF") + 4))
                        GPIONAME = String(str[index1..<index2])
                        GPIONameLineFound = true
                    }
                }
                GPIOPinLine = i + 4
                if GPIOPinLine < Code.count, Code[GPIOPinLine].positionOf(sub: "0x") >= 0 {
                    let index1 = Code[GPIOPinLine].index(Code[GPIOPinLine].startIndex, offsetBy: Code[GPIOPinLine].positionOf(sub: "0x"))
                    let HEXPIN = String(Code[GPIOPinLine][index1..<Code[GPIOPinLine].endIndex])
                    GPIOPIN = Int(strtoul(HEXPIN, nil, 16))
                    verbose(text: "GPIO Pin \(GPIOPIN)\n")
                }
            }
            if Code[i].contains("Interrupt (ResourceConsumer") {
                if ExAPIC == true {
                    APICNameLineFound = false
                }
                verbose(text: "Native APIC Found in \(TPAD) at line \(i + 1)\n")
                ExAPIC = true
                APICNameLine = i
                for APICNameLine1 in (1...APICNameLine).reversed() {
                    if Code[APICNameLine1].contains("Name (SBF") && APICNameLineFound == false {
                        let index1 = Code[APICNameLine1].index(Code[APICNameLine1].startIndex, offsetBy: Code[APICNameLine1].positionOf(sub: "SBF"))
                        let index2 = Code[APICNameLine1].index(Code[APICNameLine1].startIndex, offsetBy: Code[APICNameLine1].positionOf(sub: "SBF") + 4)
                        APICNAME = String(Code[APICNameLine1][index1..<index2])
                        APICNameLineFound = true
                    }
                }
                APICPinLine = i + 2
                if APICPinLine < Code.count,
                   let hexRange = Code[APICPinLine].range(of: #"0x[0-9A-Fa-f]+"#, options: .regularExpression) {
                    APICPIN = Int(strtoul(String(Code[APICPinLine][hexRange]), nil, 16))
                }
                verbose(text: "APIC Pin \(APICPIN)\n")
            }
            if Code[i].contains("I2cSerialBusV2 (0x") || Code[i].contains("I2cSerialBus (0x") {
                if ExSLAV == true {
                    SLAVNameLineFound = false
                    verbose(text: "Warning! Multiple I2C Bus Addresses exist in " + TPAD + " _CRS patching may be wrong!")
                }
                verbose(text: "Slave Address Found in \(TPAD) at line \(i + 1)\n")
                ExSLAV = true
                SLAVNameLine = i
                for SLAVNameLine1 in (1...SLAVNameLine).reversed() {
                    if Code[SLAVNameLine1].contains("Name (SBF") && SLAVNameLineFound == false {
                        let index1 = Code[SLAVNameLine1].index(Code[SLAVNameLine1].startIndex, offsetBy: Code[SLAVNameLine1].positionOf(sub: "SBF"))
                        let index2 = Code[SLAVNameLine1].index(Code[SLAVNameLine1].startIndex, offsetBy: Code[SLAVNameLine1].positionOf(sub: "SBF") + 4)
                        SLAVName = String(Code[SLAVNameLine1][index1..<index2])
                        SLAVNameLineFound = true
                        CheckConbLine = SLAVNameLine1
                        CheckSLAVLocation = SLAVNameLine1
                    }
                }
                if !SLAVNameLineFound {
                    SLAVName = "SBFB"
                    SLAVNameLineFound = true
                }
                ScopeLine = i + 1
                if scope == "" && ScopeLine < Code.count {
                    if Code[ScopeLine].contains("NULL") && MultiTPAD == false {
                        scope = MultiScope[0]
                    } else if Code[ScopeLine].positionOf(sub: "\",") > 0 {
                        scope = String(Code[ScopeLine][Code[ScopeLine].index(Code[ScopeLine].startIndex, offsetBy: Code[ScopeLine].positionOf(sub: "\",") - 1)])
                    }
                }
                if ScopeLine < Code.count {
                    verbose(text: Code[ScopeLine] + "\n")
                }
            }
            if Code[i].contains("Name (") && CatchSpacing == false {
                let index1 = Code[i].index(Code[i].startIndex, offsetBy: 0)
                let index2 = Code[i].index(Code[i].startIndex, offsetBy: max(0, Code[i].positionOf(sub: "Name (") - 4))
                Spacing = String(Code[i][index1..<index2])
                CatchSpacing = true
            }
        }
        if SLAVNameLineFound == true && APICNameLineFound == true && SLAVName == APICNAME && Hetero == false {
            Hetero = true
            if CheckSLAVLocation > CRSLocation {
                BreakCombine()
            }
        }
        var IfString:String = ""
        var LLessCount:Int = 0
        var LEqualCount:Int = 0
        var If2BracketsCount:Int = 0
        for CRSLine in 0..<CRSInfo.count {
            if CRSInfo[CRSLine].contains("If (LLess (") {
                let index1 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LLess (") + 11)
                let index2 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LLess (") + 15)
                let vName = String(CRSInfo[CRSLine][index1..<index2])
                if !(IfString.contains(vName)) || LLess == false {
                    IfLLess[LLessCount] = vName
                    IfString += IfLLess[LLessCount] + " "
                    LLessCount += 1
                    LLess = true
                }
            }
            if CRSInfo[CRSLine].contains("If (LEqual (") {
                let index1 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LEqual (") + 12)
                let index2 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LEqual (") + 16)
                let vName = String(CRSInfo[CRSLine][index1..<index2])
                if !(IfString.contains(vName)) || LEqual == false {
                    IfLEqual[LEqualCount] = vName
                    IfString += IfLEqual[LEqualCount] + " "
                    LEqualCount += 1
                    LEqual = true
                }
            }
            if CRSInfo[CRSLine].contains("If ((") && (CRSInfo[CRSLine].contains("<") || CRSInfo[CRSLine].contains("==")) {
                let index1 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If ((") + 5)
                let index2 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If ((") + 9)
                let vName = String(CRSInfo[CRSLine][index1..<index2])
                if !(IfString.contains(vName)) || If2BracketsBool == false {
                    If2Brackets[If2BracketsCount] = vName
                    IfString += If2Brackets[If2BracketsCount] + " "
                    If2BracketsCount += 1
                    If2BracketsBool = true
                }
            }
            if CRSInfo[CRSLine].contains("I2CM (I2CX, BADR, SPED)") { ExI2CM = true }
            if CRSInfo[CRSLine].contains("BADR") { ExBADR = true }
            if CRSInfo[CRSLine].contains("ADR0") { ExADR0 = true }
            if CRSInfo[CRSLine].contains("HID2") { ExHID2 = true }
            if CRSInfo[CRSLine].contains("TPID") { ExTPID = true }
            if CRSInfo[CRSLine].contains("TPDF") { ExTPDF = true }
            if CRSInfo[CRSLine].contains("TPLF") { ExTPLF = true }
        }
        if SLAVNameLineFound == false {
            verbose(text: "\nThis is not a I2C Device!\n")
            Pop_up(messageText: NSLocalizedString("Warning", comment: ""), informativeText: NSLocalizedString("This is not a I2C Device!", comment: ""))
            TabView.selectTabViewItem(GenStep2)
            return
        }
        TabView.selectNextTabViewItem(Any?.self)
    }

    func Analysis2() {
        print("Analysis2()")
        verbose(text: "Start func : Analysis2()")
        if !OrigCRSInfo.isEmpty {
            CRSInfo = OrigCRSInfo
        }
        if Choice == 0 {
            InterruptEnabled = true
            PollingEnabled = false
        } else if Choice == 1 {
            PollingEnabled = true
            InterruptEnabled = false
        }
        if PollingEnabled == true {
            PatchCRS2Polling()
            analysis3()
        } else if ExAPIC && APICPIN >= 24 && APICPIN <= 47 {
            verbose(text: "APIC Pin value < 2F, Native APIC Supported, using instead\n")
            if Hetero == true {
                APICNAME = "SBFX"
            }
            PatchCRS2APIC()
            analysis3()
        } else if ExAPIC == false && ExGPIO == true {
            if InterruptEnabled == true {
                PatchCRS2GPIO()
            }
            analysis3()
        } else if (ExAPIC && (APICPIN > 47 || APICPIN == 0) && InterruptEnabled && ExGPIO == false && APICPIN == 0) || (ExAPIC == false && ExGPIO == false && ExSLAV && InterruptEnabled) {
            alert.beginSheetModal(for: self.window, completionHandler: { response -> Void in
                self.analysis3()
            })
        } else {
            analysis3()
        }
    }

    func analysis3() {
        print("analysis3()")
        verbose(text: "Start func : Analysis3()")
        if ExAPIC == true && (APICPIN > 47 || APICPIN == 0) {
            if InterruptEnabled == true {
                if ExGPIO == false {
                    if APICPIN == 0 {
                        if APICPIN >= 24 && APICPIN <= 47 {
                            verbose(text: "APIC Pin value < 2F, Native APIC Supported, using instead\n")
                            if Hetero {
                                APICNAME = "SBFX"
                                PatchCRS2APIC()
                            }
                        } else {
                            GPIONAME = "SBFZ"
                            APIC2GPIO()
                            PatchCRS2GPIO()
                        }
                    } else if APICPIN > 47 {
                        verbose(text: "No native GpioInt found, Generating instead")
                        GPIONAME = "SBFZ"
                        APIC2GPIO()
                        PatchCRS2GPIO()
                    }
                } else if ExGPIO {
                    PatchCRS2GPIO()
                }
            } else if PollingEnabled == true {
                if Hetero {
                    APICNAME = "SBFX"
                    APICPIN = 63
                }
                if APICPIN == 0 {
                    verbose(text: "APIC Pin size uncertain, could be either APIC or polling")
                }
                PatchCRS2APIC()
            }
        } else if ExAPIC == false && ExGPIO == false && ExSLAV {
            if InterruptEnabled {
                if APICPIN >= 24 && APICPIN <= 47 {
                    verbose(text: "APIC Pin value < 2F, Native APIC Supported, No _CRS Patch required\n")
                } else {
                    GPIONAME = "SBFZ"
                    APIC2GPIO()
                    PatchCRS2GPIO()
                }
            } else if PollingEnabled {
                APICNAME = "SBFX"
                APICPIN = 63
                PatchCRS2APIC()
            }
        } else if !(ExAPIC && APICPIN >= 24 && APICPIN <= 47) {
            verbose(text: "Undefined Situation")
        }
        if let fullDSL = try? String(contentsOfFile: DSDTFile, encoding: .utf8) {
            refreshBusTimingFlags(dslText: fullDSL)
            detectSkylakeEmptyI2CPowerBug(dslText: fullDSL)
        }
        if generationErrors.isEmpty {
            GenSSDT()
        }
        if generationErrors.isEmpty {
            selectInFinderIfInteractive(nil, inFileViewerRootedAtPath: FolderPath)
        } else {
            Pop_up(messageText: NSLocalizedString("Generation failed", comment: ""),
                   informativeText: generationErrors.joined(separator: "\n") + "\n\nPreviously generated files may not be current. Do not install them without checking.")
        }
    }

    func findMethodFullPath(_ methodName: String, in dsl: String, fallback: String) -> String {
        let lines = dsl.components(separatedBy: "\n")
        var scopeStack: [String] = []
        var braceDepth = 0
        var stackDepths: [Int] = []
        for l in lines {
            let trimmed = l.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("Scope (") || trimmed.hasPrefix("Device (") {
                if let openP = trimmed.firstIndex(of: "("), let closeP = trimmed.firstIndex(of: ")"), closeP > openP {
                    let target = String(trimmed[trimmed.index(after: openP)..<closeP]).trimmingCharacters(in: .whitespaces)
                    scopeStack.append(target)
                    stackDepths.append(braceDepth)
                }
            }
            if trimmed.hasPrefix("Method (\(methodName),") || trimmed.hasPrefix("Method (\(methodName) ") || trimmed.hasPrefix("Method (\(methodName)(") {
                var fullParts: [String] = []
                for sc in scopeStack {
                    if sc.hasPrefix("\\") {
                        fullParts = [sc.replacingOccurrences(of: "_", with: "")]
                    } else {
                        fullParts.append(sc.replacingOccurrences(of: "_", with: ""))
                    }
                }
                let prefix = fullParts.joined(separator: ".")
                if prefix.isEmpty { return "\\\(methodName)" }
                return (prefix.hasPrefix("\\") ? prefix : "\\\(prefix)") + ".\(methodName)"
            }
            for ch in l {
                if ch == "{" { braceDepth += 1 }
                else if ch == "}" {
                    braceDepth -= 1
                    while let lastD = stackDepths.last, braceDepth <= lastD {
                        stackDepths.removeLast()
                        scopeStack.removeLast()
                    }
                }
            }
        }
        return fallback
    }

    func simplifyRedundantReturnIfs(_ bodyLines: [String]) -> [String] {
        var lines = bodyLines
        while !lines.isEmpty && lines.last!.trimmingCharacters(in: .whitespaces).isEmpty {
            lines.removeLast()
        }
        guard let lastLine = lines.last else { return bodyLines }
        let finalRet = lastLine.components(separatedBy: "//").first?.trimmingCharacters(in: .whitespaces) ?? ""
        guard finalRet.hasPrefix("Return (") else { return bodyLines }
        let retIndent = String(lastLine.prefix(while: { $0 == " " || $0 == "\t" }))

        var idx = lines.count - 2
        var cutFrom = lines.count - 1
        while idx >= 0 {
            let trimmed = lines[idx].components(separatedBy: "//").first?.trimmingCharacters(in: .whitespaces) ?? ""
            if trimmed.isEmpty {
                idx -= 1
                continue
            }
            if trimmed == "}" && idx >= 3 {
                var depth = 0
                var openIdx = -1
                var scan = idx
                while scan >= 0 {
                    let t = lines[scan].components(separatedBy: "//").first?.trimmingCharacters(in: .whitespaces) ?? ""
                    for ch in t {
                        if ch == "}" { depth += 1 }
                        else if ch == "{" { depth -= 1 }
                    }
                    if depth == 0 && scan < idx {
                        openIdx = scan
                        break
                    }
                    scan -= 1
                }
                if openIdx >= 0 {
                    let headerIdx = (openIdx > 0 && lines[openIdx].trimmingCharacters(in: .whitespaces) == "{") ? openIdx - 1 : openIdx
                    let headerTrim = lines[headerIdx].components(separatedBy: "//").first?.trimmingCharacters(in: .whitespaces) ?? ""
                    let innerLines = lines[(openIdx + 1)..<idx]
                        .map { $0.components(separatedBy: "//").first?.trimmingCharacters(in: .whitespaces) ?? "" }
                        .filter { !$0.isEmpty && $0 != "{" && $0 != "}" }
                    if headerTrim.hasPrefix("If (") && !headerTrim.contains("Else") && innerLines.count == 1 && innerLines[0] == finalRet {
                        cutFrom = headerIdx
                        idx = headerIdx - 1
                        continue
                    }
                }
            }
            break
        }
        if cutFrom < lines.count - 1 {
            let kept = Array(lines[0..<cutFrom])
            return kept + [retIndent + finalRet]
        }
        return bodyLines
    }

    func PatchCRS2GPIO() {
        if CPUChoice != 3 {
            print("PatchCRS2GPIO()")
            verbose(text: "Start func : PatchCRS2GPIO")
            for CRSLine in 0..<CRSInfo.count {
                if CRSInfo[CRSLine].contains("Return (ConcatenateResTemplate") {
                    if ExI2CM && CRSInfo[CRSLine].contains("I2CM (") {
                        let indentEnd = CRSInfo[CRSLine].positionOf(sub: "Return")
                        let indent = indentEnd > 0 ? String(CRSInfo[CRSLine].prefix(indentEnd)) : "                "
                        let i2cmPath = findMethodFullPath("I2CM", in: (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? "", fallback: "\\_SB.\(PCIRoot).I2CM")
                        CRSInfo[CRSLine] = indent + "Return (ConcatenateResTemplate (\(i2cmPath) (\\_SB.\(PCIRoot).I2C\(scope).I2CX, \\_SB.\(PCIRoot).I2C\(scope).\(TPAD).BADR, \\_SB.\(PCIRoot).I2C\(scope).\(TPAD).SPED), \(GPIONAME)))"
                    } else if CRSInfo[CRSLine].positionOf(sub: ", SBF") >= 0 {
                        let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: ", SBF"))
                        CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + ", " + GPIONAME + "))"
                    }
                    CRSPatched = true
                } else if CRSInfo[CRSLine].contains("Return (SBF") {
                    let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "("))
                    CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + "(ConcatenateResTemplate (" + SLAVName + ", " + GPIONAME + ")) // Usually this return won't function, please check your Windows Patch"
                    CRSPatched = true
                }
            }
            if CRSPatched == false {
                verbose(text: "Error! No _CRS Patch Applied!")
            }
            let fullDSL = (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? ""
            let foundGPEN = fullDSL.range(of: "\\bGPEN\\b", options: .regularExpression) != nil
            let foundGPHD = fullDSL.range(of: "\\bGPHD\\b", options: .regularExpression) != nil
            let useGPEN = foundGPEN || !foundGPHD
            let useGPHD = foundGPHD || !foundGPEN
            let gpenType = acpiSymbolObjType("GPEN", in: fullDSL)
            let gphdType = acpiSymbolObjType("GPHD", in: fullDSL)
            var gpiLines: [String] = [
                "/*",
                " * OpenCore: add SSDT-GPI0.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add",
                " * Clover:   add SSDT-GPI0.aml into EFI/CLOVER/ACPI/patched",
                " */",
                #"DefinitionBlock("", "SSDT", 2, "hack", "GPI0", 0)"#,
                "{"
            ]
            if useGPEN {
                gpiLines.append("    External (GPEN, \(gpenType))")
            }
            if useGPHD {
                gpiLines.append("    External (GPHD, \(gphdType))")
            }
            gpiLines.append(#"    Scope (\)"#)
            gpiLines.append("    {")
            gpiLines.append(#"        If (_OSI ("Darwin"))"#)
            gpiLines.append("        {")
            if useGPEN {
                gpiLines.append("            GPEN = One")
            }
            if useGPHD {
                gpiLines.append("            GPHD = Zero")
            }
            gpiLines.append("        }")
            gpiLines.append("    }")
            gpiLines.append("}")
            let SSDT: String = gpiLines.joined(separator: "\n") + "\n"
            let path:String = FolderPath + "/SSDT-GPI0.dsl"
            do {
                try FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
                try SSDT.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
                iasl(path: path)
            } catch {
                recordGenerationError("Failed to write SSDT-GPI0: \(error.localizedDescription)")
            }
        }
    }

    func PatchCRS2APIC() {
        print("PatchCRS2APIC()")
        verbose(text: "Start func : PatchCRS2APIC()")
        for CRSLine in 0..<CRSInfo.count {
            if CRSInfo[CRSLine].contains("Return (ConcatenateResTemplate") {
                if ExI2CM && CRSInfo[CRSLine].contains("I2CM (") {
                    let indentEnd = CRSInfo[CRSLine].positionOf(sub: "Return")
                    let indent = indentEnd > 0 ? String(CRSInfo[CRSLine].prefix(indentEnd)) : "                "
                    let i2cmPath = findMethodFullPath("I2CM", in: (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? "", fallback: "\\_SB.\(PCIRoot).I2CM")
                    CRSInfo[CRSLine] = indent + "Return (ConcatenateResTemplate (\(i2cmPath) (\\_SB.\(PCIRoot).I2C\(scope).I2CX, \\_SB.\(PCIRoot).I2C\(scope).\(TPAD).BADR, \\_SB.\(PCIRoot).I2C\(scope).\(TPAD).SPED), \(APICNAME)))"
                } else if CRSInfo[CRSLine].positionOf(sub: ", SBF") >= 0 {
                    let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: ", SBF"))
                    CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + ", " + APICNAME + "))"
                }
                CRSPatched = true
            } else if CRSInfo[CRSLine].contains("Return (SBF") {
                let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "("))
                CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + "(ConcatenateResTemplate (" + SLAVName + ", " + APICNAME + ")) // Usually this return won't function, please check your Windows Patch"
                CRSPatched = true
            }
        }
        if CRSPatched == false {
            verbose(text: "Error! No _CRS Patch Applied!")
        }
    }

    func PatchCRS2Polling() {
        print("PatchCRS2Polling()")
        verbose(text: "Start func : PatchCRS2Polling()")
        let targetI2CBuf = SLAVName.isEmpty ? "SBFB" : SLAVName
        let i2cmPath = findMethodFullPath("I2CM", in: (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? "", fallback: "\\_SB.\(PCIRoot).I2CM")
        for CRSLine in 0..<CRSInfo.count {
            if CRSInfo[CRSLine].contains("Return (ConcatenateResTemplate") {
                let indentEnd = CRSInfo[CRSLine].positionOf(sub: "Return")
                let indent = indentEnd > 0 ? String(CRSInfo[CRSLine].prefix(indentEnd)) : "                "
                if ExI2CM && CRSInfo[CRSLine].positionOf(sub: "BADR, ") >= 0 {
                    CRSInfo[CRSLine] = indent + "Return (\(i2cmPath) (\\_SB.\(PCIRoot).I2C\(scope).I2CX, \\_SB.\(PCIRoot).I2C\(scope).\(TPAD).BADR, \\_SB.\(PCIRoot).I2C\(scope).\(TPAD).SPED))"
                } else {
                    CRSInfo[CRSLine] = indent + "Return (\(targetI2CBuf))"
                }
                CRSPatched = true
            } else if CRSInfo[CRSLine].contains("Return (SBF") {
                let indentEnd = CRSInfo[CRSLine].positionOf(sub: "Return")
                let indent = indentEnd > 0 ? String(CRSInfo[CRSLine].prefix(indentEnd)) : "                "
                CRSInfo[CRSLine] = indent + "Return (\(targetI2CBuf))"
                CRSPatched = true
            }
        }
        if CRSPatched == false {
            verbose(text: "Error! No _CRS Polling Patch Applied!")
        }
    }

    func APIC2GPIO() {
        print("APIC2GPIO()")
        verbose(text: "Start func : APIC2GPIO()")
        if APICPIN >= 24 && APICPIN <= 47 {
            verbose(text: "APIC Pin value < 2F, Native APIC Supported, Generation Cancelled")
        } else {
            switch CPUChoice {
            case 0, 3 :
                if APICPIN > 47 && APICPIN <= 79 {
                    GPIOPIN = APICPIN - 24
                    GPIOPIN2 = APICPIN + 72
                } else if APICPIN > 79 && APICPIN <= 119 {
                    GPIOPIN = APICPIN - 24
                }
            case 1 :
                if APICPIN > 47 && APICPIN <= 71 {
                    GPIOPIN = APICPIN - 16
                    GPIOPIN2 = APICPIN + 240
                    if APICPIN > 47 && APICPIN <= 59 {
                        GPIOPIN3 = APICPIN + 304
                    }
                } else if APICPIN > 71 && APICPIN <= 95 {
                    GPIOPIN = APICPIN - 8
                    GPIOPIN3 = APICPIN + 152
                    GPIOPIN2 = APICPIN + 120
                } else if APICPIN > 95 && APICPIN <= 119 {
                    GPIOPIN = APICPIN
                    if APICPIN > 108 && APICPIN <= 115 {
                        GPIOPIN2 = APICPIN + 20
                    }
                }
            case 2 :
                if APICPIN > 47 && APICPIN <= 71 {
                    GPIOPIN = APICPIN - 16
                    GPIOPIN2 = APICPIN + 80
                } else if APICPIN > 71 && APICPIN <= 95 {
                    GPIOPIN2 = APICPIN + 184
                    GPIOPIN = APICPIN + 88
                } else if APICPIN > 95 && APICPIN <= 119 {
                    GPIOPIN = APICPIN
                    if APICPIN > 108 && APICPIN <= 115 {
                        GPIOPIN2 = APICPIN - 44
                    }
                }
            default:
                if APICPIN > 47 && APICPIN <= 79 {
                    GPIOPIN = APICPIN - 24
                    GPIOPIN2 = APICPIN + 72
                } else if APICPIN > 79 && APICPIN <= 119 {
                    GPIOPIN = APICPIN - 24
                }
            }
        }
    }

    func GenGPIO() {
        print("GenGPIO()")
        verbose(text: "Start func : GenGPIO()")
        if GPIOPIN == 0 && APICPIN > 47 {
            APIC2GPIO()
        }
        ManualGPIO[0] = Spacing + "Name (SBFZ, ResourceTemplate ()"
        ManualGPIO[1] = Spacing + "{"
        ManualGPIO[2] = Spacing + "    GpioInt (Level, ActiveLow, Exclusive, PullUp, 0x0000,"
        ManualGPIO[3] = Spacing + "       \"\\\(GPI0Path)\", 0x00, ResourceConsumer, ,"
        ManualGPIO[4] = Spacing + "        )"
        ManualGPIO[5] = Spacing + "        {   // Pin list"
        if GPIOPIN2 == 0 {
            ManualGPIO[6] = Spacing + "            0x" + String(format: "%04X", GPIOPIN)
        } else if GPIOPIN2 != 0 && GPIOPIN3 == 0 {
            ManualGPIO[6] = Spacing + "            0x" + String(format: "%04X", GPIOPIN) + " // Try this if the first one doesn't work: 0x" + String(format: "%04X", GPIOPIN2)
        } else {
            ManualGPIO[6] = Spacing + "            0x" + String(format: "%04X", GPIOPIN) + " // Try the following ones if the first one doesn't work: 0x" + String(format: "%04X", GPIOPIN2) + " 0x" + String(format: "%04X", GPIOPIN3)
        }
        ManualGPIO[7] = Spacing + "        }"
        ManualGPIO[8] = Spacing + "})"
    }

    func GenAPIC() {
        print("GenAPIC()")
        verbose(text: "Start func : GenAPIC()")
        ManualAPIC[0] = Spacing + "Name (SBFX, ResourceTemplate ()"
        ManualAPIC[1] = Spacing + "{"
        ManualAPIC[2] = Spacing + "    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,,)"
        ManualAPIC[3] = Spacing + "    {"
        ManualAPIC[4] = Spacing + "        " + String(format: "0x%08X", APICPIN) + ","
        ManualAPIC[5] = Spacing + "    }"
        ManualAPIC[6] = Spacing + "})"
    }

    func GenSSDT() {
        print("GenSSDT()")
        verbose(text: "Start func : GenSSDT")
        let fullDSL = (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? ""
        let devBlock = Code.joined(separator: "\n")
        if InterruptEnabled || PollingEnabled {
            if ExAPIC == false && ExGPIO == false && APICPIN > 0 && APICPIN < 47 {
                verbose(text: "Native APIC < 0x2F and no GPIO/APIC override required.\n")
            } else {
                do {
                    try FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
                } catch {
                    recordGenerationError("File system error: \(error.localizedDescription)")
                    return
                }
                let path:String = FolderPath + "/SSDT-" + TPAD + ".dsl"

                var RenameCRS = [String](repeating: "", count: 8)
                RenameCRS[0] = "/*"
                RenameCRS[1] = " * Add Rename EFI/Clover/config.plist\n"
                RenameCRS[2] = " * Find _CRS:          5F 43 52 53"
                RenameCRS[3] = " * Replace XCRS:       58 43 52 53"
                RenameCRS[4] = " * Target Bridge " + TPAD + ": " + HexTPAD
                RenameCRS[5] = " * Add Rename EFI/OC/config.plist (ACPI -> Patch)"
                if let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD),
                   let pCRS = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "_CRS", replacement: "XCRS", deviceHint: TPAD, acpiBasePath: "\\_SB.\(PCIRoot).I2C\(scope).\(TPAD)") {
                    RenameCRS[6] = " * Comment: \(pCRS.comment)" + (pCRS.base.isEmpty ? "" : "\n * Base: \(pCRS.base)")
                    RenameCRS[7] = " * Find: \(pCRS.findHex) | Replace: \(pCRS.replaceHex)"
                }

                var RenameUSTP = [String](repeating: "", count: 3)
                RenameUSTP[0] = " * "
                RenameUSTP[1] = " * Find USTP:          55 53 54 50 08"
                RenameUSTP[2] = " * Replace XSTP:       58 53 54 50 08"

                let resolvedCRSLines = CRSInfo.map { resolveCRSResourceOffsets(in: $0) }
                let i2cmPath = findMethodFullPath("I2CM", in: fullDSL, fallback: "\\_SB.\(PCIRoot).I2CM")

                var validCRSLines: [String] = []
                for Genindex in 0..<resolvedCRSLines.count {
                    var lineOut = resolvedCRSLines[Genindex]
                    if (lineOut != "" && lineOut != "\n") || Hetero == false {
                        if lineOut.contains("I2CM (") && !lineOut.contains(i2cmPath) {
                            lineOut = lineOut.replacingOccurrences(of: "\\_SB.I2CM", with: i2cmPath)
                            lineOut = lineOut.replacingOccurrences(of: "(I2CM (", with: "(\(i2cmPath) (")
                        }
                        validCRSLines.append(lineOut)
                    }
                }

                if validCRSLines.count >= 3,
                   let openIdx = validCRSLines.firstIndex(where: { $0.contains("{") }),
                   let closeIdx = validCRSLines.lastIndex(where: { $0.contains("}") }),
                   closeIdx > openIdx {
                    let sig = Array(validCRSLines[0...openIdx])
                    let body = Array(validCRSLines[(openIdx + 1)..<closeIdx])
                    let endB = [validCRSLines[closeIdx]]
                    validCRSLines = sig + simplifyRedundantReturnIfs(body) + endB
                }

                let crsJoinedNoComments = validCRSLines.map { $0.components(separatedBy: "//").first ?? $0 }.joined(separator: "\n")
                let needsBusScope = (ExUSTP == false && (ExFMCN == false || ExSSCN == false) && (CPUChoice == 0 || CPUChoice == 3)) || (NeedsSkylakeI2CPowerFix && !SkylakeSB1Var.isEmpty)

                var extLines: [String] = []
                extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD), DeviceObj)")
                extLines.append("    External(\\_SB.\(PCIRoot).I2C\(scope).\(TPAD).XCRS, MethodObj)")
                if needsBusScope {
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope), DeviceObj)")
                }
                if CheckSLAVLocation < CRSLocation && !SLAVName.isEmpty && !crsJoinedNoComments.contains("Name (\(SLAVName),") {
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).\(SLAVName), IntObj)")
                }
                if ((PollingEnabled && ExAPIC && Hetero == false) || (APICPIN < 47 && APICPIN != 0 && ExAPIC && Hetero == false)) && !APICNAME.isEmpty && APICNAME != SLAVName {
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).\(APICNAME), IntObj)")
                }
                if InterruptEnabled && ExGPIO && (APICPIN > 47 || APICPIN == 0 || ExAPIC == false) && !GPIONAME.isEmpty && GPIONAME != SLAVName {
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).\(GPIONAME), IntObj)")
                }

                for Genindex in 0...5 {
                    let v1 = IfLLess[Genindex]
                    if v1 != "" && v1 != "Zero" && v1 != "One)" && crsJoinedNoComments.range(of: "\\b" + NSRegularExpression.escapedPattern(for: v1) + "\\b", options: .regularExpression) != nil {
                        let t = acpiSymbolObjType(v1, in: fullDSL)
                        extLines.append("    External(\(v1), \(t))")
                    }
                    let v2 = IfLEqual[Genindex]
                    if v2 != "" && v2 != "Zero" && v2 != "One)" && crsJoinedNoComments.range(of: "\\b" + NSRegularExpression.escapedPattern(for: v2) + "\\b", options: .regularExpression) != nil {
                        let t = acpiSymbolObjType(v2, in: fullDSL)
                        extLines.append("    External(\(v2), \(t))")
                    }
                    let v3 = If2Brackets[Genindex]
                    if v3 != "" && v3 != "Zero" && v3 != "One)" && crsJoinedNoComments.range(of: "\\b" + NSRegularExpression.escapedPattern(for: v3) + "\\b", options: .regularExpression) != nil {
                        let t = acpiSymbolObjType(v3, in: fullDSL)
                        extLines.append("    External(\(v3), \(t))")
                    }
                }
                if crsJoinedNoComments.contains("I2CM (") {
                    let i2cxType = acpiSymbolObjType("I2CX", in: fullDSL)
                    let badrType = acpiSymbolObjType("BADR", in: devBlock)
                    let spedType = acpiSymbolObjType("SPED", in: devBlock)
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).I2CX, \(i2cxType))")
                    extLines.append("    External(\(i2cmPath), MethodObj)")
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).BADR, \(badrType))")
                    extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).SPED, \(spedType))")
                }
                if NeedsSkylakeI2CPowerFix && !SkylakeSB1Var.isEmpty {
                    extLines.append("    External(\(SkylakeHelperScope).GETD, MethodObj)")
                    extLines.append("    External(\(SkylakeHelperScope).LPD0, MethodObj)")
                    extLines.append("    External(\(SkylakeHelperScope).LPD3, MethodObj)")
                    extLines.append("    External(\\SB1\(scope), FieldUnitObj)")
                }
                for bufName in ["SBFB", "SBFG", "SBFI", "SBFS", "SBFE", "SBFH", "SBFX", "SBFZ"] {
                    let used = crsJoinedNoComments.range(of: "\\b" + bufName + "\\b", options: .regularExpression) != nil
                    let localDef = crsJoinedNoComments.contains("Name (\(bufName),") ||
                        (bufName == "SBFZ" && InterruptEnabled && ExGPIO == false && APICPIN > 47) ||
                        (bufName == "SBFX" && ((PollingEnabled && ExAPIC == false) || Hetero))
                    if used && !localDef {
                        extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).\(bufName), IntObj)")
                    }
                }
                for helperM in ["GNUM", "INUM", "SHPO", "SRXO"] {
                    if crsJoinedNoComments.range(of: "\\b" + helperM + "\\b", options: .regularExpression) != nil {
                        let mPath = findMethodFullPath(helperM, in: fullDSL, fallback: "\\\(helperM)")
                        extLines.append("    External(\(mPath), MethodObj)")
                        if mPath != "\\\(helperM)" {
                            for idx in 0..<validCRSLines.count {
                                validCRSLines[idx] = validCRSLines[idx].replacingOccurrences(
                                    of: "(?<![\\.A-Z0-9_])" + helperM + "(?=\\s*\\()",
                                    with: mPath.replacingOccurrences(of: "\\", with: "\\\\"),
                                    options: .regularExpression
                                )
                            }
                        }
                    }
                }
                for sym in ["SPED", "BADR", "ADR0", "HID2", "TPID", "TPDF", "TPLF"] {
                    if crsJoinedNoComments.range(of: "(?<![\\.A-Z0-9_])" + sym + "(?![A-Z0-9_])", options: .regularExpression) != nil && !crsJoinedNoComments.contains("Name (\(sym)") {
                        let t = acpiSymbolObjType(sym, in: devBlock)
                        extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).\(sym), \(t))")
                    }
                }
                let acpiReserved: Set<String> = [
                    "If", "Else", "ElseIf", "Return", "Zero", "One", "Ones", "True", "False",
                    "ConcatenateResTemplate", "ResourceTemplate", "I2cSerialBusV2", "I2cSerialBus",
                    "Interrupt", "GpioInt", "CreateWordField", "CreateDWordField", "CreateByteField",
                    "CreateBitField", "CreateField", "Store", "Add", "Subtract", "Multiply", "Divide",
                    "And", "Or", "Xor", "Not", "LEqual", "LNotEqual", "LLess", "LLessEqual",
                    "LGreater", "LGreaterEqual", "LAnd", "LOr", "LNot", "Name", "Method",
                    "NotSerialized", "Serialized", "ControllerInitiated", "AddressingMode7Bit",
                    "AddressingMode10Bit", "ResourceConsumer", "Exclusive", "ExclusiveAndWake",
                    "Shared", "SharedAndWake", "Level", "Edge", "ActiveLow", "ActiveHigh",
                    "PullDefault", "PullUp", "PullDown", "PullNone", "XCRS", "GNUM", "INUM",
                    "I2CM", "I2CX", "PCI0", "PC00", "GPI0", "SBFB", "SBFG", "SBFI", "SBFS",
                    "SBFE", "SBFH", "SBFX", "SBFZ", "BADR", "SPED", "ADR0", "HID2", "TPID",
                    "TPDF", "TPLF", "OSYS"
                ]
                if let tokRegex = try? NSRegularExpression(pattern: "(?<![\\.A-Z0-9_])([A-Z][A-Z0-9_]{1,3})(?![A-Z0-9_])") {
                    let ns = crsJoinedNoComments as NSString
                    for m in tokRegex.matches(in: crsJoinedNoComments, range: NSRange(location: 0, length: ns.length)) {
                        let tok = ns.substring(with: m.range(at: 1))
                        if acpiReserved.contains(tok) || tok == TPAD || tok.hasPrefix("I2C") || tok.hasPrefix("_Y") { continue }
                        if crsJoinedNoComments.range(of: "Name\\s*\\(\\s*" + tok + "\\b", options: .regularExpression) != nil { continue }
                        if devBlock.range(of: "\\b(Name|Field|OperationRegion)\\s*\\(\\s*" + tok + "\\b", options: .regularExpression) != nil {
                            let t = acpiSymbolObjType(tok, in: devBlock)
                            extLines.append("    External(_SB.\(PCIRoot).I2C\(scope).\(TPAD).\(tok), \(t))")
                        } else if fullDSL.range(of: "\\b" + tok + "\\b", options: .regularExpression) != nil {
                            let t = acpiSymbolObjType(tok, in: fullDSL)
                            extLines.append("    External(\(tok), \(t))")
                        }
                    }
                }

                var fileContent:String = ""
                for Genindex in 0..<RenameCRS.count {
                    if RenameCRS[Genindex] != "" && RenameCRS[Genindex] != "\n" {
                        fileContent += RenameCRS[Genindex] + "\n"
                    }
                }
                if ExUSTP {
                    for Genindex in 0..<RenameUSTP.count {
                        fileContent += RenameUSTP[Genindex] + "\n"
                    }
                }
                fileContent += " */\n"
                fileContent += #"DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)"# + "\n{\n"

                var seenExt = Set<String>()
                for ext in extLines {
                    let inner = ext.replacingOccurrences(of: "External(", with: "").components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces) ?? ""
                    if inner.contains("(") || inner.contains(")") || inner.contains(" ") || inner.isEmpty || inner == "OSYS" { continue }
                    let key = inner.replacingOccurrences(of: "\\", with: "")
                    if !seenExt.contains(key) {
                        seenExt.insert(key)
                        fileContent += ext + "\n"
                    }
                }
                if ExUSTP {
                    fileContent += "    Name (USTP, One)\n"
                }

                if needsBusScope {
                    fileContent += "    Scope(_SB.\(PCIRoot).I2C\(scope))\n    {\n"
                } else {
                    fileContent += "    Scope(_SB.\(PCIRoot).I2C\(scope).\(TPAD))\n    {\n"
                }

                if ExUSTP == false && (ExFMCN == false || ExSSCN == false) {
                    GenSPED()
                    if CPUChoice == 0 || CPUChoice == 3 {
                        if ExSSCN == false && ExFMCN {
                            fileContent += ManualSPED[0] + "\n"
                        } else if ExFMCN == false && ExSSCN {
                            fileContent += ManualSPED[1] + "\n"
                        } else {
                            fileContent += ManualSPED[0] + "\n" + ManualSPED[1] + "\n"
                        }
                    }
                }
                if NeedsSkylakeI2CPowerFix && !SkylakeSB1Var.isEmpty {
                    fileContent += """
        Method (_PSC, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                GETD (\(SkylakeSB1Var))
            }
            Return (Zero)
        }

        Method (_PS0, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                LPD0 (\(SkylakeSB1Var))
            }
        }

        Method (_PS3, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                LPD3 (\(SkylakeSB1Var))
            }
        }

"""
                }
                if needsBusScope {
                    fileContent += "        Scope(" + TPAD + ")\n        {\n"
                }
                let innerIndent = needsBusScope ? "    " : ""
                fileContent += innerIndent + "        Name (OSYS, 0x07DC)\n"
                if InterruptEnabled && ExGPIO == false && APICPIN > 47 {
                    GenGPIO()
                    for Genindex in 0..<ManualGPIO.count {
                        fileContent += innerIndent + ManualGPIO[Genindex] + "\n"
                    }
                }
                if (PollingEnabled && ExAPIC == false) || Hetero {
                    GenAPIC()
                    for Genindex in 0..<ManualAPIC.count {
                        fileContent += innerIndent + ManualAPIC[Genindex] + "\n"
                    }
                }

                if validCRSLines.count >= 3,
                   let openIdx = validCRSLines.firstIndex(where: { $0.contains("{") }),
                   let closeIdx = validCRSLines.lastIndex(where: { $0.contains("}") }),
                   closeIdx > openIdx {
                    let sigLine = validCRSLines[0..<openIdx].joined(separator: "\n")
                    let openBrace = validCRSLines[openIdx]
                    let bodyLines = validCRSLines[(openIdx + 1)..<closeIdx]
                    let closeBrace = validCRSLines[closeIdx]
                    let baseInd = String(openBrace.prefix(while: { $0 == " " || $0 == "\t" }))
                    if !sigLine.isEmpty {
                        fileContent += innerIndent + sigLine + "\n"
                    }
                    fileContent += innerIndent + openBrace + "\n"
                    fileContent += innerIndent + baseInd + "    If (_OSI (\"Darwin\"))\n"
                    fileContent += innerIndent + baseInd + "    {\n"
                    for bLine in bodyLines {
                        fileContent += innerIndent + "    " + bLine + "\n"
                    }
                    fileContent += innerIndent + baseInd + "    }\n"
                    fileContent += innerIndent + baseInd + "    Else\n"
                    fileContent += innerIndent + baseInd + "    {\n"
                    fileContent += innerIndent + baseInd + "        Return (\\_SB.\(PCIRoot).I2C\(scope).\(TPAD).XCRS ())\n"
                    fileContent += innerIndent + baseInd + "    }\n"
                    fileContent += innerIndent + closeBrace + "\n"
                } else {
                    for lineOut in validCRSLines {
                        fileContent += innerIndent + lineOut + "\n"
                    }
                }

                if needsBusScope {
                    fileContent += "        }\n    }\n}"
                } else {
                    fileContent += "    }\n}"
                }
                do {
                    try fileContent.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
                    iasl(path: path)
                } catch {
                    recordGenerationError("Failed to write SSDT file: \(error.localizedDescription)")
                }
            }
        }
        RenameLabel.string = "++++++++++++++++++++++++++++++++++++++\n\n"
        let needsCRSRename = !(ExAPIC == false && ExGPIO == false && APICPIN > 0 && APICPIN < 47)
        if InterruptEnabled || PollingEnabled {
            if needsCRSRename {
                RenameLabel.string += "    Add Rename EFI/Clover/config.plist\n"
                RenameLabel.string += "    Find _CRS:          5F 43 52 53\n"
                RenameLabel.string += "    Replace XCRS:       58 43 52 53\n"
                RenameLabel.string += "    Target Bridge \(TPAD): \(HexTPAD)\n\n"
            }
            if InterruptEnabled && (APICPIN > 47 || (APICPIN == 0 && ExGPIO && ExAPIC)) {
                RenameLabel.string += "    Add Rename EFI/Clover/config.plist\n"
                RenameLabel.string += "    Find _STA:          5F 53 54 41\n"
                RenameLabel.string += "    Replace XSTA:       58 53 54 41\n"
                RenameLabel.string += "    Target Bridge GPI0: 47 50 49 30\n\n"
            }
            if ExUSTP && BlockI2C == false {
                RenameLabel.string += "    Find USTP:          55 53 54 50 08\n"
                RenameLabel.string += "    Replace XSTP:       58 53 54 50 08\n\n"
            } else if ExUSTP == false && ExSSCN && ExFMCN == false && CPUChoice == 1 && BlockI2C == false {
                RenameLabel.string += "    Find SSCN:          53 53 43 4E\n"
                RenameLabel.string += "    Replace XSCN:       58 53 43 4E\n\n"
            }
            RenameLabel.string += "    Add Rename EFI/OC/config.plist (ACPI -> Patch)\n"
            var ocPatches: [ACPIRenamePatch] = []
            if needsCRSRename,
               let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD),
               let pCRS = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "_CRS", replacement: "XCRS", deviceHint: TPAD, acpiBasePath: "\\_SB.\(PCIRoot).I2C\(scope).\(TPAD)") {
                ocPatches.append(pCRS)
            }
            if InterruptEnabled && ExGPIO && (APICPIN > 47 || (APICPIN == 0 && ExAPIC)),
               let gpi0Bin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: "GPI0"),
               let pSTA = ACPIRename.generateUniqueRename(dsdtData: gpi0Bin, target: "_STA", replacement: "XSTA", deviceHint: "GPI0", acpiBasePath: GPI0Path) {
                ocPatches.append(pSTA)
            }
            if let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD) {
                if ExUSTP && BlockI2C == false,
                   let pUSTP = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "USTP", replacement: "XSTP", isNameOp: true) {
                    ocPatches.append(pUSTP)
                } else if ExUSTP == false && ExSSCN && ExFMCN == false && CPUChoice == 1 && BlockI2C == false,
                          let pSSCN = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "SSCN", replacement: "XSCN", isNameOp: true) {
                    ocPatches.append(pSSCN)
                }
            }
            for p in ocPatches {
                RenameLabel.string += "    - Comment:  \(p.comment)\n"
                if !p.base.isEmpty {
                    RenameLabel.string += "      Base:     \(p.base)\n"
                }
                RenameLabel.string += "      Find:     \(p.findHex)  [Base64: \(p.findBase64)]\n"
                RenameLabel.string += "      Replace:  \(p.replaceHex)  [Base64: \(p.replaceBase64)]\n\n"
            }
            if PollingEnabled {
                RenameLabel.string += "    VoodooI2C Polling Mode Options\n"
                RenameLabel.string += "    - Boot-arg (NVRAM -> boot-args): -vi2c-force-polling\n"
                RenameLabel.string += "    - Or DeviceProperties (I2C\(scope) PCI path): force-polling = <01000000> (Data)\n\n"
            }
        } else if BlockI2C {
            RenameLabel.string += "    Add Rename EFI/Clover/config.plist\n"
            RenameLabel.string += "    Find _STA:          5F 53 54 41\n"
            RenameLabel.string += "    Replace XSTA:       58 53 54 41\n"
            RenameLabel.string += "    Target Bridge \(BlockBus): \(HexBlockBus)\n\n"
        }
        RenameLabel.string += "Please use the Rename(s) above in the given order\n\n"
        RenameLabel.string += "++++++++++++++++++++++++++++++++++++++"
        do {
            try GenReadme(Rename: RenameLabel.string)
        } catch {
            recordGenerationError("Failed to write Readme.txt: \(error.localizedDescription)")
        }
        exportOpenCorePatchPlist()
    }

    func exportOpenCorePatchPlist() {
        var patchesToExport: [ACPIRenamePatch] = []
        let needsCRSRename = !(ExAPIC == false && ExGPIO == false && APICPIN > 0 && APICPIN < 47)
        if InterruptEnabled || PollingEnabled {
            if needsCRSRename,
               let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD),
               let pCRS = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "_CRS", replacement: "XCRS", deviceHint: TPAD, acpiBasePath: "\\_SB.\(PCIRoot).I2C\(scope).\(TPAD)") {
                patchesToExport.append(pCRS)
            }
            if InterruptEnabled && ExGPIO && (APICPIN > 47 || (APICPIN == 0 && ExAPIC)),
               let gpi0Bin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: "GPI0"),
               let pSTA = ACPIRename.generateUniqueRename(dsdtData: gpi0Bin, target: "_STA", replacement: "XSTA", deviceHint: "GPI0", acpiBasePath: GPI0Path) {
                patchesToExport.append(pSTA)
            }
            if let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD) {
                if ExUSTP && BlockI2C == false,
                   let pUSTP = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "USTP", replacement: "XSTP", isNameOp: true) {
                    patchesToExport.append(pUSTP)
                } else if ExUSTP == false && ExSSCN && ExFMCN == false && CPUChoice == 1 && BlockI2C == false,
                          let pSSCN = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "SSCN", replacement: "XSCN", isNameOp: true) {
                    patchesToExport.append(pSSCN)
                }
            }
        }
        guard !patchesToExport.isEmpty else { return }
        let plistItems: [[String: Any]] = patchesToExport.map { p in
            [
                "Base": p.base,
                "BaseSkip": 0,
                "Comment": p.comment,
                "Count": 0,
                "Enabled": true,
                "Find": Data(base64Encoded: p.findBase64) ?? Data(),
                "Limit": 0,
                "Mask": Data(),
                "OemTableId": Data(),
                "Replace": Data(base64Encoded: p.replaceBase64) ?? Data(),
                "ReplaceMask": Data(),
                "Skip": 0,
                "TableLength": 0,
                "TableSignature": Data()
            ]
        }
        let root: [String: Any] = ["ACPI": ["Patch": plistItems]]
        do {
            let plistData = try PropertyListSerialization.data(fromPropertyList: root, format: .xml, options: 0)
            try FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
            let plistURL = URL(fileURLWithPath: FolderPath).appendingPathComponent("OC-ACPI-Patch.plist")
            try plistData.write(to: plistURL, options: .atomic)
        } catch {
            recordGenerationError("Failed to write OC-ACPI-Patch.plist: \(error.localizedDescription)")
        }
    }

    func BreakCombine() {
        print("BreakCombine()")
        verbose(text: "Start func : BreakCombine()")
        for BreakIndex in 0...3 {
            let idx = CRSInfo.count - 1 - (total + 1 - (CheckConbLine + 7)) + BreakIndex
            if idx >= 0 && idx < CRSInfo.count {
                CRSInfo[idx] = ""
            }
        }
    }
    
    func GenSPED() {
        if !scope.isEmpty { TargetI2CBus = "I2C" + scope }
        print("GenSPED()")
        verbose(text: "Start func : GenSPED()")
        if CPUChoice == 0 || CPUChoice == 3 {
            if scope == "0" || scope == "2" || scope == "3" {
                ManualSPED[0] = Spacing + "Name (SSCN, Package () { 432, 507, 30 })"
                ManualSPED[1] = Spacing + "Name (FMCN, Package () { 72, 160, 30 })"
            } else {
                ManualSPED[0] = Spacing + "Name (SSCN, Package () { 528, 640, 30 })"
                ManualSPED[1] = Spacing + "Name (FMCN, Package () { 128, 160, 30 })"
            }
        } else if CPUChoice == 1 || CPUChoice == 2 {
            let fullDSL = (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? ""
            let hasOEMTimingVars = !scope.isEmpty &&
                fullDSL.range(of: "\\bSSD" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil &&
                fullDSL.range(of: "\\bSSH" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil &&
                fullDSL.range(of: "\\bSSL" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil

            var spedLines: [String] = []
            spedLines.append("/*")
            spedLines.append(" * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages for controller I2C\(scope) under macOS.")
            spedLines.append(" * OpenCore: Place SSDT-I2C\(scope)-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add")
            spedLines.append(" * Clover:   Place SSDT-I2C\(scope)-SPED.aml into EFI/CLOVER/ACPI/patched")
            if ExSSCN && CPUChoice == 1 {
                spedLines.append(" * Find SSCN:          53 53 43 4E")
                spedLines.append(" * Replace XSCN:       58 53 43 4E")
            }
            spedLines.append(" */")
            spedLines.append("DefinitionBlock(\"\", \"SSDT\", 2, \"HACK\", \"I2C\(scope)SPED\", 0)")
            spedLines.append("{")
            spedLines.append("    External (_SB.\(PCIRoot).I2C\(scope), DeviceObj)")
            let hasOEMFastTimingVars = !scope.isEmpty &&
                fullDSL.range(of: "\\bFMD" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil &&
                fullDSL.range(of: "\\bFMH" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil &&
                fullDSL.range(of: "\\bFML" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil
            let timingObjType = (fullDSL.range(of: "\\bName\\s*\\(\\s*SSD" + NSRegularExpression.escapedPattern(for: scope) + "\\b", options: .regularExpression) != nil) ? "IntObj" : "FieldUnitObj"

            if hasOEMTimingVars {
                spedLines.append("    External (\\SSD\(scope), \(timingObjType))")
                spedLines.append("    External (\\SSH\(scope), \(timingObjType))")
                spedLines.append("    External (\\SSL\(scope), \(timingObjType))")
            }
            if hasOEMFastTimingVars && !ExFMCN {
                spedLines.append("    External (\\FMD\(scope), \(timingObjType))")
                spedLines.append("    External (\\FMH\(scope), \(timingObjType))")
                spedLines.append("    External (\\FML\(scope), \(timingObjType))")
            }
            spedLines.append("    Scope (\\_SB.\(PCIRoot).I2C\(scope))")
            spedLines.append("    {")
            if !ExSSCN {
                spedLines.append("        Method (SSCN, 0, NotSerialized)")
                spedLines.append("        {")
                if hasOEMTimingVars {
                    spedLines.append("            Name (PKG, Package (0x03) { Zero, Zero, Zero })")
                    spedLines.append("            Store (\\SSH\(scope), Index (PKG, Zero))")
                    spedLines.append("            Store (\\SSL\(scope), Index (PKG, One))")
                    spedLines.append("            Store (\\SSD\(scope), Index (PKG, 0x02))")
                    spedLines.append("            Return (PKG)")
                } else {
                    spedLines.append("            Return (Package (0x03) { 0x01B0, 0x01FB, 0x1E })")
                }
                spedLines.append("        }")
            }
            if !ExFMCN {
                spedLines.append("        Method (FMCN, 0, NotSerialized)")
                spedLines.append("        {")
                if hasOEMFastTimingVars {
                    spedLines.append("            Name (PKG, Package (0x03) { Zero, Zero, Zero })")
                    spedLines.append("            Store (\\FMH\(scope), Index (PKG, Zero))")
                    spedLines.append("            Store (\\FML\(scope), Index (PKG, One))")
                    spedLines.append("            Store (\\FMD\(scope), Index (PKG, 0x02))")
                    spedLines.append("            Return (PKG)")
                } else {
                    spedLines.append("            Return (Package (0x03) { 0x0101, 0x012C, 0x62 })")
                }
                spedLines.append("        }")
            }
            spedLines.append("    }")
            spedLines.append("}")

            let path:String = FolderPath + "/SSDT-\(TargetI2CBus)-SPED.dsl"
            let fileContent = spedLines.joined(separator: "\n") + "\n"
            do {
                try FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
                try fileContent.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
                iasl(path: path)
            } catch {
                recordGenerationError("Failed to write SSDT-SPED file: \(error.localizedDescription)")
            }
        }
    }
    
    func GenSKL() {

    }
    
    func GenBlockI2C() {
        
    }
    
    var BatchLogBuffer: String = ""
    func verbose(text:String) {
        BatchLogBuffer += text
        VerboseTextView?.string += text
    }

    private func recordGenerationError(_ message: String) {
        generationErrors.append(message)
        verbose(text: message + "\n")
    }
    
    @IBAction func OpenVerbose(_ sender: Any) {
        VerboseWindow.setIsVisible(true)
    }

    @objc func runDeepKextDebug() {
        let guide = debugInstructionsText()
        debugTabTextView?.string = guide + "\n----------------------------------------------------------\n⏳ " + NSLocalizedString("Running Deep Kext Debug, Hardware/DSDT & IOReg export...", comment: "")
        DispatchQueue.global(qos: .userInitiated).async {
            let report = GenerateDeepKextDebugReport()
            let hwDsdtReport = GenerateHardwareAndDSDTInfoReport()

            let tsFormatter = DateFormatter()
            tsFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
            let stamp = tsFormatter.string(from: Date())

            let baseFolder = self.getDebugLogFolderPath()
            let bundleName = "GenI2C_DeepDebug_\(stamp)"
            let sessionFolder = baseFolder + "/" + bundleName
            try? FileManager.default.createDirectory(atPath: sessionFolder, withIntermediateDirectories: true, attributes: nil)

            let deepPath = sessionFolder + "/GenI2C_Deep_Kext_Debug.txt"
            let hwDsdtPath = sessionFolder + "/GenI2C_Hardware_DSDT_Info.txt"
            let zipPath = baseFolder + "/" + bundleName + ".zip"

            try? report.write(toFile: deepPath, atomically: true, encoding: String.Encoding.utf8)
            try? hwDsdtReport.write(toFile: hwDsdtPath, atomically: true, encoding: String.Encoding.utf8)

            let zipTask = Process()
            zipTask.launchPath = "/usr/bin/ditto"
            zipTask.arguments = ["-c", "-k", "--sequesterRsrc", "--keepParent", sessionFolder, zipPath]
            try? zipTask.run()
            zipTask.waitUntilExit()
            let zipOk = FileManager.default.fileExists(atPath: zipPath)

            var statusLines = [
                "✅ Deep Kext Debug Bundle exported:",
                "   • Folder: GenI2C-Debug/\(bundleName)/",
            ]
            if zipOk {
                statusLines.append("   • ZIP:    GenI2C-Debug/\(bundleName).zip (ready to upload)")
            }

            DispatchQueue.main.async {
                self.debugTabTextView?.string = guide + "\n----------------------------------------------------------\n" + statusLines.joined(separator: "\n")
                self.VerboseTextView.string = report
            }
        }
    }

    @IBAction func DebugTabClick(_ sender: Any) {
        if let item = debugTabItem {
            MainTab.selectTabViewItem(item)
        }
        runDebugScan()
    }

    func debugInstructionsText() -> String {
        return NSLocalizedString("DEBUG_GUIDE_TEXT", comment: "")
    }

    @objc func runDebugScan() {
        let guide = debugInstructionsText()
        let scanningStatus = guide + "\n----------------------------------------------------------\n⏳ " + NSLocalizedString("Scanning I2C kexts, satellites & IORegistry...", comment: "")
        debugTabTextView?.string = scanningStatus
        DispatchQueue.global(qos: .userInitiated).async {
            let report = GenerateI2CDebugReport()
            let debugFolder = self.getDebugLogFolderPath()
            let autoPath = debugFolder + "/GenI2C_Kext_Debug.txt"
            try? report.write(toFile: autoPath, atomically: true, encoding: String.Encoding.utf8)

            let loadedSats = InspectAllI2CKexts().filter { $0.isLoaded && ($0.category == "Satellite" || $0.category == "Extra Satellite") }
            let satLine = loadedSats.isEmpty ? "None" : loadedSats.map { "\($0.name) v\($0.version)" }.joined(separator: ", ")
            let summary = guide + "\n----------------------------------------------------------\n✅ " + NSLocalizedString("Standard Scan auto-saved in Debug Log — Satellites: ", comment: "") + satLine
            DispatchQueue.main.async {
                self.debugTabTextView?.string = summary
                self.VerboseTextView.string = report
            }
        }
    }

    @objc func openKextDownloadFromPopup(_ sender: NSPopUpButton) {
        if let urlStr = sender.selectedItem?.representedObject as? String, !urlStr.isEmpty, let url = URL(string: urlStr) {
            self.openInFinderIfInteractive(url)
        }
        sender.selectItem(at: 0)
    }

    @IBAction func DebugI2CKexts(_ sender: Any) {
        DebugTabClick(sender)
    }
    
    @IBAction func OpenMacLog(_ sender: Any) {
        let t = Process()
        t.launchPath = Bundle.main.path(forResource: "maclog", ofType: nil)
        t.arguments = ["-b", "-F", "voodoo"]
        t.launch()
    }
    
    func controlTextDidChange(_ notification: Notification) {
        let senderField = notification.object as? NSTextField
        if senderField == nil || senderField === DeviceName {
            let upper = DeviceName.stringValue.uppercased()
            if upper != DeviceName.stringValue {
                DeviceName.stringValue = upper
            }
            if DeviceName.stringValue.count > 4 {
                DeviceName.stringValue = String(DeviceName.stringValue.prefix(4))
            }
            if DeviceName.stringValue.count < 4 {
                Next2.isEnabled = false
            } else {
                TPAD = DeviceName.stringValue
                Device = "Device (\(TPAD))"
                Next2.isEnabled = true
            }
        }
        if senderField == nil || senderField === APICPinText {
            if APICPinText.stringValue.count >= 2 {
                if !APICPinText.stringValue.hasPrefix("0x") {
                    APICPinText.stringValue = "0x"
                }
            } else {
                APICPinText.stringValue = "0x"
            }
            if APICPinText.stringValue.count > 4 {
                APICPinText.stringValue = String(APICPinText.stringValue.prefix(4))
            }
            if APICPinText.stringValue.count < 4 {
                alert.buttons[0].isEnabled = false
                Warning.stringValue = ""
            } else {
                let val = Int(strtoul(APICPinText.stringValue, nil, 16))
                if val >= 24 && val <= 119 {
                    alert.buttons[0].isEnabled = true
                    Warning.stringValue = ""
                    APICPin = APICPinText.stringValue
                    APICPIN = val
                    verbose(text: "APIC Pin you input is \(APICPin)\n")
                } else {
                    alert.buttons[0].isEnabled = false
                    Warning.stringValue = NSLocalizedString("APIC Pin should be between 0x18 and 0x77", comment: "")
                }
            }
        }
    }
    
    func Pop_up(messageText:String, informativeText:String) {
        let Pop_up = NSAlert()
        Pop_up.messageText = messageText
        Pop_up.informativeText = informativeText
        Pop_up.alertStyle = .informational
        Pop_up.addButton(withTitle: NSLocalizedString("OK", comment: ""))
        if ProcessInfo.processInfo.environment["GENI2C_BATCH_IN"] == nil { _ = Pop_up.runModal() }
    }
    
    func iasl(path:String) {
        guard let iaslBin = Bundle.main.path(forResource: "iasl", ofType: nil) else {
            recordGenerationError("The bundled iasl compiler was not found.")
            return
        }
        let t = Process()
        let combinedPipe = Pipe()
        t.standardOutput = combinedPipe
        t.standardError = combinedPipe
        t.launchPath = iaslBin
        t.arguments = ["-ve", path]
        do {
            try t.run()
            let outData = combinedPipe.fileHandleForReading.readDataToEndOfFile()
            t.waitUntilExit()
            let logStr = String(data: outData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let amlPath = URL(fileURLWithPath: path).deletingPathExtension().appendingPathExtension("aml").path
            let dslName = URL(fileURLWithPath: path).lastPathComponent
            if t.terminationStatus == 0 && FileManager.default.fileExists(atPath: amlPath) {
                verbose(text: "Compiled \(URL(fileURLWithPath: amlPath).lastPathComponent) successfully.\n")
            } else {
                recordGenerationError("iasl error on \(dslName) (exit \(t.terminationStatus)):\n\(logStr)")
            }
        } catch {
            recordGenerationError("Failed to run iasl: \(error.localizedDescription)")
        }
    }
    
    func getDebugLogFolderPath() -> String {
        let debugFolder = NSHomeDirectory() + "/Desktop/GenI2C-Debug"
        try? FileManager.default.createDirectory(atPath: debugFolder, withIntermediateDirectories: true, attributes: nil)
        return debugFolder
    }

    @IBAction func SaveLog(_ sender: Any) {
        let b = Process()
        let pipe1 = Pipe()
        b.standardOutput = pipe1
        b.launchPath = "/usr/bin/log"
        var logArgs = ["show", "--info"]
        if HasAnyI2CDebugBootArg(bootArgs: GetCurrentBootArgs()) {
            logArgs.append("--debug")
        }
        logArgs.append(contentsOf: ["--predicate", BuildI2CLogPredicate(), "--last", "boot"])
        b.arguments = logArgs
        b.launch()
        b.waitUntilExit()
        let data = pipe1.fileHandleForReading.readDataToEndOfFile()
        let Log = String(data: data, encoding: String.Encoding.utf8) ?? ""
        
        let debugFolder = getDebugLogFolderPath()
        let path = debugFolder + "/GenI2C.log"
        let debugPath = debugFolder + "/GenI2C_Kext_Debug.txt"
        try? Log.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
        let debugReport = GenerateI2CDebugReport()
        try? debugReport.write(toFile: debugPath, atomically: true, encoding: String.Encoding.utf8)
        self.debugTabTextView?.string = self.debugInstructionsText() + "\n----------------------------------------------------------\n✅ " + NSLocalizedString("Saved GenI2C.log & GenI2C_Kext_Debug.txt in GenI2C-Debug!", comment: "")
        selectInFinderIfInteractive(debugPath, inFileViewerRootedAtPath: debugFolder)
    }
    
    var selectedAMLFilesForDisasm: [String] = []

    @IBAction func SelectAMLPath(_ sender: Any) {
        let openPanel:NSOpenPanel = NSOpenPanel()
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = true
        openPanel.allowedFileTypes = ["aml"]
        openPanel.allowsMultipleSelection = true
        openPanel.beginSheetModal(for: window, completionHandler: {result in
            if (result == NSApplication.ModalResponse.OK), !openPanel.urls.isEmpty {
                let urls = openPanel.urls
                openPanel.close()
                let fm = FileManager.default
                var collected: [String] = []
                for u in urls {
                    var isDir: ObjCBool = false
                    if fm.fileExists(atPath: u.path, isDirectory: &isDir), isDir.boolValue {
                        if let items = try? fm.contentsOfDirectory(at: u, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
                            collected.append(contentsOf: items.filter { $0.pathExtension.lowercased() == "aml" }.map { $0.path })
                        }
                    } else if u.pathExtension.lowercased() == "aml" {
                        collected.append(u.path)
                    }
                }
                self.selectedAMLFilesForDisasm = Array(Set(collected)).sorted()
                self.AMLPath.stringValue = urls.count == 1 ? urls[0].path : "\(urls.count) items selected (\(self.selectedAMLFilesForDisasm.count) .aml tables)"
                self.Decomplie.isEnabled = true
            }
        })
    }
    
    @IBAction func Disassemble(_ sender: Any) {
        guard let iaslBin = Bundle.main.path(forResource: "iasl", ofType: nil) else {
            Pop_up(messageText: "Failed!", informativeText: "The bundled iasl compiler was not found.")
            return
        }
        let fm = FileManager.default
        var amlFiles = selectedAMLFilesForDisasm
        let targetURL = URL(fileURLWithPath: AMLPath.stringValue)
        var isDir: ObjCBool = false
        if amlFiles.isEmpty, fm.fileExists(atPath: targetURL.path, isDirectory: &isDir) {
            if isDir.boolValue {
                if let items = try? fm.contentsOfDirectory(at: targetURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
                    amlFiles = items.filter { $0.pathExtension.lowercased() == "aml" }.map { $0.path }.sorted()
                }
            } else if targetURL.pathExtension.lowercased() == "aml" {
                amlFiles = [targetURL.path]
            }
        }
        guard !amlFiles.isEmpty else {
            Pop_up(messageText: "Failed!", informativeText: "No .aml ACPI tables found in the selection.")
            return
        }
        let dirURL = isDir.boolValue ? targetURL : URL(fileURLWithPath: amlFiles[0]).deletingLastPathComponent()
        let workDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("GenI2C-disasm-\(UUID().uuidString)")
        defer {
            do {
                if fm.fileExists(atPath: workDir.path) { try fm.removeItem(at: workDir) }
            } catch {
                NSLog("Failed to remove disassembly workspace: %@", error.localizedDescription)
            }
        }
        var temporaryAMLs: [String] = []
        do {
            for (index, path) in amlFiles.enumerated() {
                let directory = workDir.appendingPathComponent(String(index))
                try fm.createDirectory(at: directory, withIntermediateDirectories: true)
                let destination = directory.appendingPathComponent(URL(fileURLWithPath: path).lastPathComponent)
                try fm.copyItem(at: URL(fileURLWithPath: path), to: destination)
                temporaryAMLs.append(destination.path)
            }
        } catch {
            Pop_up(messageText: "Failed!", informativeText: "Could not prepare ACPI tables: \(error.localizedDescription)")
            return
        }

        func runIaslDisasm(extraFlags: [String]) -> (status: Int32, log: String) {
            let task = Process()
            let pipe = Pipe()
            task.standardOutput = pipe
            task.standardError = pipe
            task.launchPath = iaslBin
            task.arguments = extraFlags + temporaryAMLs
            do {
                try task.run()
                let outData = pipe.fileHandleForReading.readDataToEndOfFile()
                task.waitUntilExit()
                return (task.terminationStatus, String(data: outData, encoding: .utf8) ?? "")
            } catch {
                return (-1, error.localizedDescription)
            }
        }

        var result = runIaslDisasm(extraFlags: ["-d"])
        let generatedDSLs = temporaryAMLs.map { URL(fileURLWithPath: $0).deletingPathExtension().appendingPathExtension("dsl").path }
        let anyCreated = generatedDSLs.contains { fm.fileExists(atPath: $0) }
        if !anyCreated {
            result = runIaslDisasm(extraFlags: ["-d", "-da"])
        }

        DisassemblerVerbose.string = result.log
        guard result.status == 0, generatedDSLs.allSatisfy({ fm.fileExists(atPath: $0) }) else {
            Pop_up(messageText: "Failed!", informativeText: "Could not decompile all ACPI tables. Existing DSL files were not changed. See the disassembler log.")
            return
        }
        do {
            for (source, original) in zip(generatedDSLs, amlFiles) {
                let destination = URL(fileURLWithPath: original).deletingPathExtension().appendingPathExtension("dsl")
                try Data(contentsOf: URL(fileURLWithPath: source)).write(to: destination, options: .atomic)
            }
        } catch {
            Pop_up(messageText: "Failed!", informativeText: "Could not save all disassembled tables: \(error.localizedDescription)")
            return
        }
        let firstDSL = URL(fileURLWithPath: amlFiles[0]).deletingPathExtension().appendingPathExtension("dsl").path
        Pop_up(messageText: "Success!", informativeText: "Decompiled \(generatedDSLs.count) ACPI table(s).")
        selectInFinderIfInteractive(firstDSL, inFileViewerRootedAtPath: dirURL.path)
    }
    
    @IBAction func Diagnosis(_ sender: Any) {
        State1.isHidden = true
        State2.isHidden = true
        State3.isHidden = true
        State4.isHidden = true
        State5.isHidden = true
        State6.isHidden = true
        Indicator1.startAnimation(self)
        Indicator2.startAnimation(self)
        Indicator3.startAnimation(self)
        Indicator4.startAnimation(self)
        Indicator5.startAnimation(self)
        Indicator6.startAnimation(self)
        
        if DiagnosisCPU() {
            Indicator1.stopAnimation(self)
            State1.isHidden = false
        } else {
            Indicator1.stopAnimation(self)
            State1.isHidden = false
            State1.image = NSImage.init(named: "NSStatusUnavailable")
        }
        if DiagnosisAppleIntel().0 {
            Indicator2.stopAnimation(self)
            State2.isHidden = false
            State2.image = NSImage.init(named: "NSStatusUnavailable")
        } else {
            Indicator2.stopAnimation(self)
            State2.isHidden = false
        }
        if DiagnosisAppleIntel().1 {
            Indicator3.stopAnimation(self)
            State3.isHidden = false
            State3.image = NSImage.init(named: "NSStatusUnavailable")
        } else {
            Indicator3.stopAnimation(self)
            State3.isHidden = false
        }
        if DiagnosisVoodooI2C() {
            Indicator4.stopAnimation(self)
            State4.isHidden = false
        } else {
            Indicator4.stopAnimation(self)
            State4.isHidden = false
            State4.image = NSImage.init(named: "NSStatusUnavailable")
        }
        if DiagnosisMT2() {
            Indicator5.stopAnimation(self)
            State5.isHidden = false
        } else {
            Indicator5.stopAnimation(self)
            State5.isHidden = false
            State5.image = NSImage.init(named: "NSStatusUnavailable")
        }
        var haveError:Bool = false, haveWarning:Bool = false
        var Errors = [String]()
        let queue = DispatchQueue.init(label: "queue")
        queue.async {
            (haveError, haveWarning, Errors) = DiagnosisLog()
            if haveError {
                DispatchQueue.main.async {
                    self.Indicator6.stopAnimation(self)
                    self.State6.isHidden = false
                    self.State6.image = NSImage.init(named: "NSStatusUnavailable")
                    for error in Errors {
                        self.ErrorLabel.string += error + "\n"
                    }
                }
            } else if haveWarning && !haveError {
                DispatchQueue.main.async {
                    self.DiagnosisScrollView.isHidden = false
                    self.Indicator6.stopAnimation(self)
                    self.State6.isHidden = false
                    for error in Errors {
                        self.ErrorLabel.string += error + "\n"
                    }
                    self.State6.image = NSImage.init(named: "NSStatusPartiallyAvailable")
                }
            } else {
                DispatchQueue.main.async {
                    self.Indicator6.stopAnimation(self)
                    self.State6.isHidden = false
                }
            }
        }
    }
    
    @IBAction func Feedback(_ sender: Any) {
        Pop_up(messageText: NSLocalizedString("Report your bug", comment: ""), informativeText: NSLocalizedString("Please open a new issue on Github", comment: ""))
        self.openInFinderIfInteractive(URL(string: "https://github.com/Baio1977/ReGenI2C/issues")!)
    }
    
    func updateDockIconWithVersionBadge() {
        let ver = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0.1"
        let labelText = "V\(ver)"
        let baseIcon = NSApplication.shared.applicationIconImage ?? NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)
        let size = NSSize(width: 512, height: 512)
        let badged = NSImage(size: size, flipped: false) { rect in
            baseIcon.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1.0)

            let font = NSFont.systemFont(ofSize: 108, weight: .heavy)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.white
            ]
            let attrStr = NSAttributedString(string: labelText, attributes: attrs)
            let textSize = attrStr.size()
            let padX: CGFloat = 34
            let padY: CGFloat = 14
            let badgeW = textSize.width + padX * 2
            let badgeH = textSize.height + padY * 2
            let margin: CGFloat = 20
            let badgeRect = NSRect(x: rect.width - badgeW - margin, y: margin, width: badgeW, height: badgeH)

            let path = NSBezierPath(roundedRect: badgeRect, xRadius: badgeH / 2.2, yRadius: badgeH / 2.2)
            NSColor.systemPurple.setFill()
            path.fill()
            NSColor.white.setStroke()
            path.lineWidth = 7
            path.stroke()

            let textRect = NSRect(
                x: badgeRect.origin.x + (badgeRect.width - textSize.width) / 2,
                y: badgeRect.origin.y + (badgeRect.height - textSize.height) / 2,
                width: textSize.width,
                height: textSize.height
            )
            attrStr.draw(in: textRect)
            return true
        }
        NSApplication.shared.applicationIconImage = badged
        NSApp.dockTile.display()
    }

    private func configureMainWindow(_ win: NSWindow) {
        win.standardWindowButton(.zoomButton)?.isHidden = true
        win.titleVisibility = .hidden
        if let tb = win.toolbar {
            win.toolbarStyle = .unifiedCompact
            for idx in stride(from: tb.items.count - 1, through: 0, by: -1) {
                if tb.items[idx].itemIdentifier == .flexibleSpace {
                    tb.removeItem(at: idx)
                }
            }
        }
        let fixedSize = NSSize(width: 740, height: 360)
        win.isRestorable = false
        win.setFrameAutosaveName("")
        win.contentMinSize = fixedSize
        win.contentMaxSize = fixedSize
        win.setContentSize(fixedSize)
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        if let win = self.mainWindow ?? self.window {
            self.mainWindow = win
            configureMainWindow(win)
        }
    }

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        updateDockIconWithVersionBadge()
        if let firstWin = self.mainWindow ?? self.window ?? NSApplication.shared.windows.first {
            mainWindow = firstWin
            configureMainWindow(firstWin)
            firstWin.center()
        }
        let minorVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.1"
        Version.stringValue = "Version \(minorVersion)"
        
        let attention = NSAlert()
        attention.messageText = NSLocalizedString("Terms of Use", comment: "")
        attention.informativeText = NSLocalizedString("TERMS_OF_USE_BODY", comment: "")
        attention.addButton(withTitle: NSLocalizedString("Agree", comment: ""))
        attention.addButton(withTitle: NSLocalizedString("Disagree", comment: ""))
        attention.beginSheetModal(for: self.mainWindow, completionHandler: {response -> Void in
            print(response.rawValue)
            if response.rawValue == 1001 {
                exit(0)
            } else {
                self.checkGitHubUpdates(userInitiated: false)
            }
        })
        setupDebugSectionAndMenu()
        
        let CPUModel = Process()
        let pipeCPU = Pipe()
        CPUModel.standardOutput = pipeCPU
        CPUModel.launchPath = "/usr/sbin/sysctl"
        CPUModel.arguments = ["-n", "machdep.cpu.brand_string"]
        try? CPUModel.run()
        let CPUdata = pipeCPU.fileHandleForReading.readDataToEndOfFile()
        CPUModel.waitUntilExit()
        CPUInfo = (String(data: CPUdata, encoding: .utf8) ?? "Unknown").trimmingCharacters(in: .whitespacesAndNewlines)
        CPUModelLabel.stringValue += CPUInfo
        let kextstat = Process()
        let pipe1 = Pipe()
        kextstat.standardOutput = pipe1
        kextstat.launchPath = "/usr/sbin/kextstat"
        kextstat.arguments = ["-b", "com.alexandred.VoodooI2C"]
        kextstat.launch()
        let kextdata = pipe1.fileHandleForReading.readDataToEndOfFile()
        let kextStrings = String(data: kextdata, encoding: String.Encoding.utf8)!.components(separatedBy: "\n")
        if kextStrings.count <= 2 {
            Gen4ThisComputer.isEnabled = false
            IssueLabel.stringValue += "VoodooI2C is not loaded\n"
            isVooLoaded = false
            StateLabel.stringValue += NSLocalizedString("Not Loaded", comment: "")
            VersionLabel.stringValue += NSLocalizedString("nil", comment: "")
            DeviceNameLabel.stringValue += NSLocalizedString("nil", comment: "")
            IONameLabel.stringValue +=  NSLocalizedString("nil", comment: "")
            ModeLabel.stringValue += NSLocalizedString("nil", comment: "")
            PinLabel.stringValue +=  "Pin : " + NSLocalizedString("nil", comment: "")
            SatelliteLabel.stringValue += NSLocalizedString("nil", comment: "")
        } else {
            isVooLoaded = true
            StateLabel.stringValue += NSLocalizedString("Loaded", comment: "")
            let detectedKexts = InspectAllI2CKexts().filter { $0.isLoaded && ($0.category == "Satellite" || $0.category == "Extra Satellite") }
            if detectedKexts.isEmpty {
                SatelliteLabel.stringValue += NSLocalizedString("nil", comment: "")
            } else {
                let satSummary = detectedKexts.map { "\($0.name) (\($0.version))" }.joined(separator: ", ")
                SatelliteLabel.stringValue += satSummary
            }
            let ioregPCI = Process()
            let pipePCI = Pipe()
            ioregPCI.standardOutput = pipePCI
            ioregPCI.launchPath = "/usr/sbin/ioreg"
            ioregPCI.arguments = ["-x", "-n", "PCI0", "-r", "-d", "3"]
            ioregPCI.launch()
            var PCIdata = pipePCI.fileHandleForReading.readDataToEndOfFile()
            var PCIOutput = String(data: PCIdata, encoding: String.Encoding.utf8)!
            if !PCIOutput.contains("I2C") {
                let ioregPC00 = Process()
                let pipePC00 = Pipe()
                ioregPC00.standardOutput = pipePC00
                ioregPC00.launchPath = "/usr/sbin/ioreg"
                ioregPC00.arguments = ["-x", "-n", "PC00", "-r", "-d", "3"]
                ioregPC00.launch()
                PCIdata = pipePC00.fileHandleForReading.readDataToEndOfFile()
                PCIOutput = String(data: PCIdata, encoding: String.Encoding.utf8)!
            }
            let PCIStrings = PCIOutput.components(separatedBy: "\n")
            var I2CCount:Int = 0
            for line in 0..<PCIStrings.count {
                if PCIStrings[line].contains("I2C") {
                    I2CCount += 1
                }
            }
            var index:Int = 0
            var I2CName = [String](repeating: "", count: I2CCount)
            for line in 0..<PCIStrings.count {
                if PCIStrings[line].contains("I2C") {
                    I2CName[index] = String(PCIStrings[line][PCIStrings[line].index(PCIStrings[line].startIndex, offsetBy: 8)..<PCIStrings[line].index(PCIStrings[line].startIndex, offsetBy: 12)])
                    index += 1
                }
            }
            
            for i in 0..<I2CCount {
                let ioregI2C = Process()
                let pipeI2C = Pipe()
                ioregI2C.standardOutput = pipeI2C
                ioregI2C.launchPath = "/usr/sbin/ioreg"
                ioregI2C.arguments = ["-x", "-n", I2CName[i], "-r", "-d", "5"]
                ioregI2C.launch()
                let I2Cdata = pipeI2C.fileHandleForReading.readDataToEndOfFile()
                let I2CStrings = String(data: I2Cdata, encoding: String.Encoding.utf8)!
                if I2CStrings.contains("<class VoodooI2CDeviceNub") {
                    isNameFound = true
                    Gen4ThisComputer.isEnabled = true
                    NativeDeviceName = String(I2CStrings[I2CStrings.index(I2CStrings.startIndex, offsetBy: I2CStrings.positionOf(sub: "<class VoodooI2CDeviceNub")-6)..<I2CStrings.index(I2CStrings.startIndex, offsetBy: I2CStrings.positionOf(sub: "<class VoodooI2CDeviceNub")-2)])
                }
            }
            if isNameFound {
                DeviceNameLabel.stringValue += NativeDeviceName
            } else {
                Gen4ThisComputer.isEnabled = false
                IssueLabel.stringValue += "Native device name not found\n"
            }
            
            let VoodooI2CInfo = kextStrings[1][kextStrings[1].index(kextStrings[1].startIndex, offsetBy: 52)..<kextStrings[1].endIndex].components(separatedBy: " ")
            let VoodooI2CVersion = VoodooI2CInfo[1].replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            VersionLabel.stringValue += VoodooI2CVersion
            let ioreg = Process()
            let pipe = Pipe()
            ioreg.standardOutput = pipe
            ioreg.launchPath = "/usr/sbin/ioreg"
            ioreg.arguments = ["-x", "-n", NativeDeviceName, "-r"]
            ioreg.launch()
            let ioregdata = pipe.fileHandleForReading.readDataToEndOfFile()
            let ioregStrings = String(data: ioregdata, encoding: String.Encoding.utf8)!.components(separatedBy: "\n")
            var openline:Int = 0
            var closeline:Int = 0
            for line in 0..<ioregStrings.count {
                if ioregStrings[line].contains("<class VoodooI2CDeviceNub") {
                    openline = line + 2
                    for i in 1..<ioregStrings.count - line {
                        if ioregStrings[line + i].contains("}") && !ioregStrings[line + i].contains("=") {
                            closeline = line + i - 1
                            break
                        }
                    }
                    break
                }
            }
            var ioregVoodooI2C = [String](repeating: "", count: closeline - openline + 1)
            for line in openline...closeline {
                ioregVoodooI2C[line - openline] = ioregStrings[line]
            }
            for line in 0..<ioregVoodooI2C.count {
                if ioregVoodooI2C[line].contains("IOName") {
                    IONameLabel.stringValue += ioregVoodooI2C[line][ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 18)..<ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: ioregVoodooI2C[line].count - 1)]
                }
                if ioregVoodooI2C[line].contains("IOInterruptControllers") {
                    
                }
                if ioregVoodooI2C[line].contains("IOInterruptSpecifiers") {
                    NativePin = String(ioregVoodooI2C[line][ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 34)..<ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 36)])
                    PinLabel.stringValue += "Pin : 0x" + NativePin
                }
                if ioregVoodooI2C[line].contains("IOInterruptControllers") {
                    if ioregVoodooI2C[line].contains("io-apic") {
                        PinLabel.stringValue = "APIC " + PinLabel.stringValue
                        if NativePin == "" || Int(strtoul(NativePin, nil, 16)) > 47 {
                            ModeLabel.stringValue += NSLocalizedString("Polling", comment: "")
                        } else {
                            ModeLabel.stringValue += NSLocalizedString("Interrupt(APIC)", comment: "")
                        }
                    } else {
                        ModeLabel.stringValue += NSLocalizedString("Interrupt(GPIO)", comment: "")
                        PinLabel.stringValue = "GPIO " + PinLabel.stringValue
                    }
                }
                if ioregVoodooI2C[line].contains("gpioPin") {
                    NativePin = String(ioregVoodooI2C[line][ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 18)..<ioregVoodooI2C[line].endIndex])
                    PinLabel.stringValue = "GPIO Pin : " + NativePin
                    ModeLabel.stringValue += NSLocalizedString("Interrupt(GPIO)", comment: "")
                }
            }
        }
        /*
         let accessory = NSTextField(frame: NSRect(x: 0, y: 0, width: 50, height: 20))
         let font = NSFont.systemFont(ofSize: NSFont.systemFontSize)
         accessory.stringValue = "0x"
         accessory.isEditable = true
         accessory.drawsBackground = true
         */
        alert.accessoryView = InputAPICPin
        alert.messageText = NSLocalizedString("No native APIC found", comment: "")
        alert.informativeText = NSLocalizedString("Failed to extract APIC Pin. Please input your APIC Pin in Hex, and start with \"0x\"", comment: "")
        alert.helpAnchor = "NSAlert"
        alert.showsHelp = true
        //alert.showsSuppressionButton = true
        alert.alertStyle = .informational
        alert.addButton(withTitle: NSLocalizedString("OK", comment: "")).isEnabled = false
        //alert.window.contentView?.addSubview(AlertView)
    }
    
    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        DSDTFile = ACPIRename.registerInputFile(path: filename)
        DSDTPath.stringValue = DSDTFile
        verbose(text: "\(DSDTFile)\n")
        MainTab.selectTabViewItem(GenSSDTTab)
        Next1.isEnabled = true
        return true
    }
    
    
    //Handle for the dock icon click
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if flag {
            return false
        } else {
            window.makeKeyAndOrderFront(self)
            return true
        }
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }
    

    func setupDebugSectionAndMenu() {
        // Crea la Tab dedicata "Debug" in MainTab (collegata all'icona Debug nella Toolbar)
        let tabItem = NSTabViewItem(identifier: "DebugTab")
        tabItem.label = NSLocalizedString("Debug", comment: "")
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 710, height: 360))
        container.autoresizingMask = [.width, .height]

        // Barra superiore: Titolo + Menu Download Kexts (GitHub Releases & Debug)
        let titleLabel = NSTextField(labelWithString: NSLocalizedString("I2C Kexts & Satellites Debug", comment: ""))
        titleLabel.frame = NSRect(x: 18, y: 326, width: 280, height: 20)
        titleLabel.font = NSFont.boldSystemFont(ofSize: 13)
        titleLabel.autoresizingMask = [.maxXMargin, .minYMargin]
        container.addSubview(titleLabel)

        let downloadPopup = NSPopUpButton(frame: NSRect(x: 348, y: 322, width: 330, height: 26), pullsDown: true)
        downloadPopup.toolTip = NSLocalizedString("Download native kext releases/debug builds or active forks (e.g. AlpsHID) from GitHub.", comment: "")
        downloadPopup.autoresizingMask = [.minXMargin, .minYMargin]
        downloadPopup.target = self
        downloadPopup.action = #selector(openKextDownloadFromPopup(_:))

        let headerItem = NSMenuItem(title: NSLocalizedString("Download Kexts (GitHub Releases / Debug)...", comment: ""), action: nil, keyEquivalent: "")
        headerItem.representedObject = ""
        downloadPopup.menu?.addItem(headerItem)

        let kextRepos: [(title: String, url: String)] = [
            ("VoodooI2C — Official (Releases & Debug)", ["https://github.com", "VoodooI2C", "VoodooI2C", "releases"].joined(separator: "/")),
            ("AlpsHID — Active Fork by Baio1977 (Releases)", ["https://github.com", "Baio1977", "AlpsHID", "releases"].joined(separator: "/")),
            ("AlpsHID — Legacy Original by blankmac (Archived)", ["https://github.com", "blankmac", "AlpsHID", "releases"].joined(separator: "/")),
            ("Lilu — Acidanthera (Required for DEBUG logs)", ["https://github.com", "acidanthera", "Lilu", "releases"].joined(separator: "/")),
            ("VoodooInput — Acidanthera (Releases & Debug)", ["https://github.com", "acidanthera", "VoodooInput", "releases"].joined(separator: "/")),
            ("VoodooGPIO — Official (Releases)", ["https://github.com", "VoodooI2C", "VoodooGPIO", "releases"].joined(separator: "/")),
            ("VoodooI2CAtmelMXT — Official (Releases)", ["https://github.com", "VoodooI2C", "VoodooI2CAtmelMXT", "releases"].joined(separator: "/")),
            ("VoodooI2CUPDDEngine — blankmac (Releases)", ["https://github.com", "blankmac", "VoodooI2CUPDDEngine", "releases"].joined(separator: "/")),
            ("VoodooI2CGoodix — zhen-zen (Releases)", ["https://github.com", "zhen-zen", "VoodooI2CGoodix", "releases"].joined(separator: "/"))
        ]

        for repo in kextRepos {
            let item = NSMenuItem(title: repo.title, action: nil, keyEquivalent: "")
            item.representedObject = repo.url
            downloadPopup.menu?.addItem(item)
        }
        container.addSubview(downloadPopup)

        // Area centrale: Report Debug scorrevole
        let scrollView = NSScrollView(frame: NSRect(x: 18, y: 52, width: 660, height: 264))
        scrollView.borderType = .bezelBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autoresizingMask = [.width, .height]

        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 638, height: 264))
        textView.isEditable = false
        textView.isSelectable = true
        textView.font = NSFont.userFixedPitchFont(ofSize: 11) ?? NSFont(name: "Menlo", size: 11)
        textView.autoresizingMask = [.width]
        scrollView.documentView = textView
        container.addSubview(scrollView)

        // Barra inferiore: 4 pulsanti in NSStackView (auto-sizing per qualsiasi lingua)
        let refreshBtn = NSButton(title: NSLocalizedString("Refresh Scan", comment: ""), target: self, action: #selector(runDebugScan))
        refreshBtn.bezelStyle = .rounded
        refreshBtn.toolTip = NSLocalizedString("Rescan loaded I2C kexts, satellites, IORegistry nodes and recent boot logs.", comment: "")

        let deepDebugBtn = NSButton(title: NSLocalizedString("Deep Kext Debug", comment: ""), target: self, action: #selector(runDeepKextDebug))
        deepDebugBtn.bezelStyle = .rounded
        deepDebugBtn.toolTip = NSLocalizedString("Deep debug requires DEBUG builds of Lilu, VoodooI2C, VoodooInput, and your satellite kext (e.g. AlpsHID Debug) plus boot-args (-v -liludbgall).", comment: "")

        let openFolderBtn = NSButton(title: NSLocalizedString("Open Debug Log Folder", comment: ""), target: self, action: #selector(openDebugLogFolder))
        openFolderBtn.bezelStyle = .rounded
        openFolderBtn.toolTip = NSLocalizedString("Open the 'GenI2C-Debug' folder on your Desktop.", comment: "")

        let spacerView = NSView()
        spacerView.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let bottomStack = NSStackView(views: [refreshBtn, deepDebugBtn, spacerView, openFolderBtn])
        bottomStack.orientation = .horizontal
        bottomStack.alignment = .centerY
        for btn in [refreshBtn, deepDebugBtn, openFolderBtn] { btn.font = NSFont.systemFont(ofSize: 12) }
        bottomStack.spacing = 6
        bottomStack.frame = NSRect(x: 18, y: 13, width: 660, height: 32)
        bottomStack.autoresizingMask = [.width, .maxYMargin]
        container.addSubview(bottomStack)

        tabItem.view = container
        let insertIdx = max(0, MainTab.numberOfTabViewItems - 1)
        MainTab.insertTabViewItem(tabItem, at: insertIdx)
        self.debugTabItem = tabItem
        textView.string = debugInstructionsText()
        self.debugTabTextView = textView
        addTrackpadArtworkToAboutTab()
        UserDefaults.standard.set(150, forKey: "NSInitialToolTipDelay")
        MainTab.delegate = self
        setupGenSSDTTooltips()
        populateExtraInfoI2CTab()
        if let toolbar = mainWindow?.toolbar,
           let dbgItem = toolbar.items.first(where: { $0.itemIdentifier.rawValue == "9A1B2C3D-4E5F-6789-ABCD-EF0123456789" }) {
            if #available(macOS 11.0, *),
               let symImg = NSImage(systemSymbolName: "ant.circle.fill", accessibilityDescription: "Debug") {
                dbgItem.image = symImg
            } else if let tpl = NSImage(named: NSImage.revealFreestandingTemplateName) {
                dbgItem.image = tpl
            }
        }
    }


    func createTrackpadArtworkImage(size: NSSize) -> NSImage {
        let img = NSImage(size: size)
        img.lockFocus()

        let w = size.width
        let h = size.height

        // Corpo esterno del Trackpad
        let outerRect = NSRect(x: 12, y: 10, width: w - 24, height: h - 20)
        let outerPath = NSBezierPath(roundedRect: outerRect, xRadius: 16, yRadius: 16)

        NSColor.controlBackgroundColor.withAlphaComponent(0.85).setFill()
        outerPath.fill()

        NSColor.gridColor.withAlphaComponent(0.75).setStroke()
        outerPath.lineWidth = 2.0
        outerPath.stroke()

        // Bordo interno sottile (effetto vetro Force Touch)
        let innerRect = outerRect.insetBy(dx: 5, dy: 5)
        let innerPath = NSBezierPath(roundedRect: innerRect, xRadius: 12, yRadius: 12)
        NSColor.labelColor.withAlphaComponent(0.10).setStroke()
        innerPath.lineWidth = 1.0
        innerPath.stroke()

        // Griglia capacitiva I2C delicata sullo sfondo del trackpad
        NSColor.systemBlue.withAlphaComponent(0.12).setStroke()
        let gridPath = NSBezierPath()
        gridPath.lineWidth = 1.0
        let cols = 6
        let rows = 4
        for c in 1..<cols {
            let x = innerRect.minX + (innerRect.width / CGFloat(cols)) * CGFloat(c)
            gridPath.move(to: NSPoint(x: x, y: innerRect.minY + 8))
            gridPath.line(to: NSPoint(x: x, y: innerRect.maxY - 8))
        }
        for r in 1..<rows {
            let y = innerRect.minY + (innerRect.height / CGFloat(rows)) * CGFloat(r)
            gridPath.move(to: NSPoint(x: innerRect.minX + 8, y: y))
            gridPath.line(to: NSPoint(x: innerRect.maxX - 8, y: y))
        }
        gridPath.stroke()

        // Due cerchi concentrici per il gesto multi-touch (due dita)
        let fingers: [(x: CGFloat, y: CGFloat, r: CGFloat)] = [
            (w * 0.43, h * 0.54, 15),
            (w * 0.57, h * 0.48, 15)
        ]
        for f in fingers {
            let haloRect = NSRect(x: f.x - f.r * 1.45, y: f.y - f.r * 1.45, width: f.r * 2.9, height: f.r * 2.9)
            let haloPath = NSBezierPath(ovalIn: haloRect)
            NSColor.systemBlue.withAlphaComponent(0.14).setFill()
            haloPath.fill()

            let touchRect = NSRect(x: f.x - f.r, y: f.y - f.r, width: f.r * 2, height: f.r * 2)
            let touchPath = NSBezierPath(ovalIn: touchRect)
            NSColor.systemBlue.withAlphaComponent(0.32).setFill()
            touchPath.fill()
            NSColor.systemBlue.withAlphaComponent(0.65).setStroke()
            touchPath.lineWidth = 1.5
            touchPath.stroke()
        }

        // Etichetta discreta "I2C Precision Multi-Touch" in basso nel trackpad
        let badgeText = "I2C Precision Multi-Touch" as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: NSColor.secondaryLabelColor.withAlphaComponent(0.75)
        ]
        let textSize = badgeText.size(withAttributes: attrs)
        badgeText.draw(at: NSPoint(x: (w - textSize.width) / 2.0, y: innerRect.minY + 8), withAttributes: attrs)

        img.unlockFocus()
        return img
    }

    @objc func openAboutLink(_ sender: NSButton) {
        if let urlStr = sender.identifier?.rawValue, let url = URL(string: urlStr) {
            self.openInFinderIfInteractive(url)
        }
    }

    func addTrackpadArtworkToAboutTab() {
        let lastIdx = MainTab.numberOfTabViewItems - 1
        guard lastIdx >= 0, let aboutView = MainTab.tabViewItem(at: lastIdx).view else { return }

        var ocatBtn: NSButton?
        var oclittleBtn: NSButton?
        var titleTF: NSTextField?
        var versionTF: NSTextField?
        var copyTF: NSTextField?

        for sub in aboutView.subviews {
            if let tf = sub as? NSTextField {
                let s = tf.stringValue
                if s.contains("2019") {
                    copyTF = tf
                } else if s == "GenI2C" {
                    titleTF = tf
                } else if s.lowercased().contains("version") {
                    versionTF = tf
                }
            } else if let btn = sub as? NSButton {
                let t = btn.title
                if t.contains("OCAT") {
                    ocatBtn = btn
                } else if t.contains("OCLittle") {
                    oclittleBtn = btn
                }
                btn.isHidden = true
            }
        }

        let centerOffset: CGFloat = -38

        // 1. Titolo "GenI2C Version" ben staccato sopra al trackpad
        if let t = titleTF, let v = versionTF {
            let headerStack = NSStackView(views: [t, v])
            headerStack.orientation = .horizontal
            headerStack.alignment = .firstBaseline
            headerStack.spacing = 12
            headerStack.translatesAutoresizingMaskIntoConstraints = false
            aboutView.addSubview(headerStack)
            NSLayoutConstraint.activate([
                headerStack.centerXAnchor.constraint(equalTo: aboutView.centerXAnchor, constant: centerOffset),
                headerStack.topAnchor.constraint(equalTo: aboutView.topAnchor, constant: 6)
            ])
        }

        // 2. Illustrazione Trackpad centrata con respiro sotto il titolo
        let artworkSize = NSSize(width: 315, height: 188)
        let imgView = NSImageView(frame: NSRect(origin: .zero, size: artworkSize))
        imgView.translatesAutoresizingMaskIntoConstraints = false
        imgView.imageScaling = .scaleProportionallyUpOrDown
        imgView.image = createTrackpadArtworkImage(size: artworkSize)
        aboutView.addSubview(imgView)
        NSLayoutConstraint.activate([
            imgView.centerXAnchor.constraint(equalTo: aboutView.centerXAnchor, constant: centerOffset),
            imgView.topAnchor.constraint(equalTo: aboutView.topAnchor, constant: 50),
            imgView.widthAnchor.constraint(equalToConstant: artworkSize.width),
            imgView.heightAnchor.constraint(equalToConstant: artworkSize.height)
        ])

        // 3. Copyright centrato sotto al trackpad
        if let c = copyTF {
            c.alignment = .center
            c.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                c.centerXAnchor.constraint(equalTo: aboutView.centerXAnchor, constant: centerOffset),
                c.topAnchor.constraint(equalTo: imgView.bottomAnchor, constant: 5)
            ])
        }

        // 4. Due righe di pulsanti centrate con Auto Layout
        func makeLinkButton(title: String, url: String, tip: String) -> NSButton {
            let b = NSButton(title: title, target: self, action: #selector(openAboutLink(_:)))
            b.identifier = NSUserInterfaceItemIdentifier(url)
            b.bezelStyle = .rounded
            b.font = NSFont.systemFont(ofSize: 11.5)
            b.toolTip = tip
            return b
        }

        let bGenI2C = makeLinkButton(
            title: "GenI2C (Baio1977)",
            url: ["https://github.com", "Baio1977", "ReGenI2C"].joined(separator: "/"),
            tip: "GitHub — Baio1977/ReGenI2C"
        )
        let bVoodooPS2 = makeLinkButton(
            title: "VoodooPS2",
            url: ["https://github.com", "acidanthera", "VoodooPS2"].joined(separator: "/"),
            tip: "GitHub — Acidanthera VoodooPS2"
        )
        let bVoodooInput = makeLinkButton(
            title: "VoodooInput",
            url: ["https://github.com", "acidanthera", "VoodooInput"].joined(separator: "/"),
            tip: "GitHub — Acidanthera VoodooInput"
        )
        let bVoodooI2C = makeLinkButton(
            title: "VoodooI2C",
            url: ["https://github.com", "VoodooI2C", "VoodooI2C"].joined(separator: "/"),
            tip: "GitHub — VoodooI2C Official"
        )

        let bAlps = makeLinkButton(
            title: "AlpsHID (Baio1977)",
            url: ["https://github.com", "Baio1977", "AlpsHID"].joined(separator: "/"),
            tip: "GitHub — Baio1977/AlpsHID (Satellite)"
        )
        let bIOReg = makeLinkButton(
            title: "IORegistryExplorer",
            url: ["https://github.com", "khronokernel", "IORegistryClone"].joined(separator: "/"),
            tip: "IORegistryExplorer (khronokernel)"
        )

        let topRow = NSStackView(views: [bGenI2C, bVoodooPS2, bVoodooInput, bVoodooI2C])
        topRow.orientation = .horizontal
        topRow.distribution = .fillEqually
        topRow.alignment = .centerY
        topRow.spacing = 10
        topRow.translatesAutoresizingMaskIntoConstraints = false
        aboutView.addSubview(topRow)

        var bottomViews: [NSView] = [bAlps, bIOReg]
        if let ocat = ocatBtn {
            ocat.isHidden = false
            ocat.bezelStyle = .rounded
            ocat.font = NSFont.systemFont(ofSize: 11.5)
            ocat.toolTip = "OCAuxiliaryTools (OCAT)"
            bottomViews.append(ocat)
        }
        if let ocl = oclittleBtn {
            ocl.isHidden = false
            ocl.bezelStyle = .rounded
            ocl.font = NSFont.systemFont(ofSize: 11.5)
            ocl.toolTip = "OCLittleTranslated ACPI Guide"
            bottomViews.append(ocl)
        }

        let bottomRow = NSStackView(views: bottomViews)
        bottomRow.orientation = .horizontal
        bottomRow.distribution = .fillEqually
        bottomRow.alignment = .centerY
        bottomRow.spacing = 10
        bottomRow.translatesAutoresizingMaskIntoConstraints = false
        aboutView.addSubview(bottomRow)

        NSLayoutConstraint.activate([
            topRow.centerXAnchor.constraint(equalTo: aboutView.centerXAnchor, constant: centerOffset),
            topRow.widthAnchor.constraint(equalToConstant: 560),
            topRow.bottomAnchor.constraint(equalTo: bottomRow.topAnchor, constant: -8),

            bottomRow.centerXAnchor.constraint(equalTo: aboutView.centerXAnchor, constant: centerOffset),
            bottomRow.widthAnchor.constraint(equalToConstant: 560),
            bottomRow.bottomAnchor.constraint(equalTo: aboutView.bottomAnchor, constant: -14)
        ])
    }

    private func localizeMenuTooltips(_ menu: NSMenu?) {
        guard let menu = menu else { return }
        for item in menu.items {
            if let existingTip = item.toolTip, !existingTip.isEmpty {
                item.toolTip = NSLocalizedString(existingTip, comment: "")
            } else if let actionName = item.action.map({ NSStringFromSelector($0) }) {
                switch actionName {
                case "orderFrontStandardAboutPanel:":
                    item.toolTip = NSLocalizedString("About: Version info, credits & quick links to GenI2C, Acidanthera, VoodooI2C, AlpsHID, OCAT & guides.", comment: "")
                case "checkForUpdates:":
                    item.toolTip = NSLocalizedString("Check GitHub for newer GenI2C releases.", comment: "")
                case "Github:":
                    item.toolTip = NSLocalizedString("Open the official GenI2C repository on GitHub.", comment: "")
                case "performClose:":
                    item.toolTip = NSLocalizedString("Close the active window.", comment: "")
                case "terminate:":
                    item.toolTip = NSLocalizedString("Quit GenI2C.", comment: "")
                default:
                    break
                }
            }
            if let subMenu = item.submenu {
                localizeMenuTooltips(subMenu)
            }
        }
    }

    private func applyTooltipRecursively(in view: NSView, tip: String) {
        for sub in view.subviews {
            if let popup = sub as? NSPopUpButton {
                let titlesJoined = popup.itemTitles.joined(separator: " ").lowercased()
                if titlesJoined.contains("tpd0") || titlesJoined.contains("tpad") || titlesJoined.contains("elan") {
                    popup.toolTip = NSLocalizedString("Select the target I2C trackpad or touchscreen device detected in ACPI.", comment: "")
                } else if titlesJoined.contains("gpio") || titlesJoined.contains("apic") || titlesJoined.contains("polling") {
                    popup.toolTip = NSLocalizedString("Choose Interrupt (GPIO/APIC) or Polling mode for the generated SSDT.", comment: "")
                } else if titlesJoined.contains("skylake") || titlesJoined.contains("ice lake") || titlesJoined.contains("alder lake") || titlesJoined.contains("kaby") {
                    popup.toolTip = NSLocalizedString("Select or verify your Intel CPU generation profile.", comment: "")
                }
                localizeMenuTooltips(popup.menu)
            } else if let btn = sub as? NSButton {
                let t = btn.title.lowercased()
                if btn === Gen4ThisComputer || t.contains("this computer") || t.contains("this pc") || t.contains("questo pc") || t.contains("este equipo") || t.contains("этого пк") || btn.title.contains("本机") {
                    btn.toolTip = tip
                } else if t.contains("dsdt") {
                    btn.toolTip = NSLocalizedString("Select a decompiled DSDT (.dsl) file. Non-DSDT ACPI tables are rejected.", comment: "")
                } else if t.contains("acpi") || t.contains("aml") || t.contains("folder") || t.contains("cartella") || t.contains("carpeta") || t.contains("папк") {
                    btn.toolTip = NSLocalizedString("Select an ACPI folder or one/multiple .aml files to decompile into .dsl.", comment: "")
                } else if t.contains("diagnos") || t.contains("start") || t.contains("avvia") || t.contains("iniciar") || t.contains("запуст") {
                    btn.toolTip = NSLocalizedString("Run automated 5-point I2C diagnostics and scan kernel boot logs.", comment: "")
                }
            }
            if !sub.subviews.isEmpty {
                applyTooltipRecursively(in: sub, tip: tip)
            }
        }
    }

    func setupGenSSDTTooltips() {
        // 1. Tooltip su tutte le icone della Toolbar superiore mappati per itemIdentifier (ignora spazi/separatori)
        let toolbarTipsByID: [String: String] = [
            "2CB7577B-2B5D-4268-B4D4-AA262CE2FDDD": NSLocalizedString("I2C Info: Live CPU, VoodooI2C, satellite kexts, ACPI path, HID VID/PID & bus speed telemetry.", comment: ""),
            "E4AB3BD4-48FC-453F-BFD8-D62761A4A6C7": NSLocalizedString("GenSSDT: Generate custom SSDT hotpatches and OpenCore ACPI binary renames (DSDT.dsl or Live mode).", comment: ""),
            "D4EEABC0-A2AE-467B-B09C-E3814C2FA903": NSLocalizedString("Disassemble: Batch decompile .aml ACPI tables (folders or multiple files) into .dsl source files.", comment: ""),
            "DD4E9017-1230-4E79-B766-60C4F208148F": NSLocalizedString("Diagnosis: Automated 5-point health check for CPU, LPSS blocks, VoodooI2C, VoodooInput & boot logs.", comment: ""),
            "9A1B2C3D-4E5F-6789-ABCD-EF0123456789": NSLocalizedString("Debug: Run kernel debug scans, auto-export reports to Desktop/GenI2C-Debug/ & download DEBUG kexts.", comment: ""),
            "67E981F2-4AE0-4EEF-919C-C445E7DBBFB5": NSLocalizedString("About: Version info, credits & quick links to GenI2C, Acidanthera, VoodooI2C, AlpsHID, OCAT & guides.", comment: "")
        ]
        if let tb = mainWindow?.toolbar {
            for item in tb.items {
                if let tip = toolbarTipsByID[item.itemIdentifier.rawValue] {
                    item.toolTip = tip
                    item.view?.toolTip = tip
                }
            }
        }

        // 2. Tooltip globali sulla barra dei menu principale (NSApp.mainMenu)
        localizeMenuTooltips(NSApp.mainMenu)

        // 3. Tooltip sui controlli principali delle schede GenSSDT, Disassemble e Diagnosis
        let liveTip = NSLocalizedString("Automatically detects this PC's I2C controller, bus and GPIO/interrupt settings from the local system to generate a tailored SSDT patch (requires VoodooI2C loaded).", comment: "")
        Gen4ThisComputer?.toolTip = liveTip
        Next1?.toolTip = NSLocalizedString("Proceed to device & mode selection.", comment: "")
        Next2?.toolTip = NSLocalizedString("Generate compiled SSDT-*.aml files and OC-ACPI-Patch.plist on Desktop.", comment: "")
        Next3?.toolTip = NSLocalizedString("Proceed to SSDT generation.", comment: "")
        Next4?.toolTip = NSLocalizedString("Finish and return to start.", comment: "")
        Decomplie?.toolTip = NSLocalizedString("Decompile all selected .aml ACPI tables into .dsl files using iasl.", comment: "")
        DSDTPath?.toolTip = NSLocalizedString("Path of the selected decompiled DSDT (.dsl) file.", comment: "")
        AMLPath?.toolTip = NSLocalizedString("Path of the selected .aml ACPI files or folder.", comment: "")
        DeviceName?.toolTip = NSLocalizedString("Target ACPI I2C device name (e.g. TPD0, TPAD, ELAN, SYNA).", comment: "")

        // 4. Applicazione ricorsiva su pulsanti, menu a tendina (NSPopUpButton) e voci di menu in tutte le tab
        for i in 0..<MainTab.numberOfTabViewItems {
            if let view = MainTab.tabViewItem(at: i).view {
                applyTooltipRecursively(in: view, tip: liveTip)
            }
        }
        for i in 0..<TabView.numberOfTabViewItems {
            if let view = TabView.tabViewItem(at: i).view {
                applyTooltipRecursively(in: view, tip: liveTip)
            }
        }
    }

    func populateExtraInfoI2CTab() {
        guard MainTab.numberOfTabViewItems > 0, let infoView = MainTab.tabViewItem(at: 0).view else { return }
        let extra = InspectExtraI2CInfo()

        // Prima voce: Dipendenze su 2 righe senza troncamento
        let depsText = NSLocalizedString("Dependencies : ", comment: "") + extra.deps
        let depsField = NSTextField(wrappingLabelWithString: depsText)
        depsField.frame = NSRect(x: 340, y: 178, width: 245, height: 42)
        depsField.preferredMaxLayoutWidth = 245
        depsField.usesSingleLineMode = false
        depsField.cell?.wraps = true
        depsField.cell?.isScrollable = false
        depsField.font = NSFont.systemFont(ofSize: 13)
        depsField.maximumNumberOfLines = 2
        depsField.lineBreakMode = .byWordWrapping
        depsField.toolTip = depsText
        depsField.autoresizingMask = [.minXMargin, .minYMargin]
        infoView.addSubview(depsField)

        // Altre 4 voci ben distanziate sotto Dipendenze
        let otherRows: [(label: String, value: String)] = [
            (NSLocalizedString("ACPI Path : ", comment: ""), extra.acpiPath),
            (NSLocalizedString("HID VID/PID : ", comment: ""), extra.hidIds),
            (NSLocalizedString("Bus Speed : ", comment: ""), extra.busSpeed),
            (NSLocalizedString("AppleI2C : ", comment: ""), extra.appleConflict)
        ]

        let startY: CGFloat = 152
        let stepY: CGFloat = 25.5
        for (idx, row) in otherRows.enumerated() {
            let yPos = startY - CGFloat(idx) * stepY
            let field = NSTextField(labelWithString: row.label + row.value)
            field.frame = NSRect(x: 345, y: yPos, width: 325, height: 20)
            field.font = NSFont.systemFont(ofSize: 13)
            field.lineBreakMode = .byTruncatingTail
            field.toolTip = row.label + row.value
            field.autoresizingMask = [.minXMargin, .minYMargin]
            infoView.addSubview(field)
        }
    }

    @objc func openDebugLogFolder() {
        let dir = getDebugLogFolderPath()
        self.openInFinderIfInteractive(URL(fileURLWithPath: dir))
    }

    @IBAction func Github(_ sender: Any) {
        self.openInFinderIfInteractive(URL(string: "https://github.com/Baio1977/ReGenI2C")!)
    }
    @IBAction func VoodooI2C(_ sender: Any) {
        self.openInFinderIfInteractive(URL(string: "https://github.com/VoodooI2C/VoodooI2C")!)
    }
    @IBAction func OCLittleTraslated(_ sender: Any) {
        self.openInFinderIfInteractive(URL(string: "https://github.com/5T33Z0/OC-Little-Translated")!)
    }
    @IBAction func OCAT(_ sender: Any) {
        self.openInFinderIfInteractive(URL(string: "https://github.com/ic005k/OCAuxiliaryTools")!)
    }

    @IBAction func checkForUpdates(_ sender: Any) {
        checkGitHubUpdates(userInitiated: true)
    }

    func checkGitHubUpdates(userInitiated: Bool) {
        let host = "api." + "github.com"
        let apiEndpoint = ["https:/", host, "repos", "Baio1977", "ReGenI2C", "releases", "latest"].joined(separator: "/")
        guard let url = URL(string: apiEndpoint) else { return }
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 10

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                if userInitiated {
                    DispatchQueue.main.async {
                        self.Pop_up(
                            messageText: NSLocalizedString("Update Check Failed", comment: ""),
                            informativeText: error.localizedDescription
                        )
                    }
                }
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tagName = json["tag_name"] as? String else {
                if userInitiated {
                    DispatchQueue.main.async {
                        self.Pop_up(
                            messageText: NSLocalizedString("Update Check Failed", comment: ""),
                            informativeText: "Invalid response from GitHub API."
                        )
                    }
                }
                return
            }

            let remoteVersion = tagName.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
            let currentVersion = (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0")
                .trimmingCharacters(in: CharacterSet(charactersIn: "vV "))

            let fallbackPage = ["https:/", "github.com", "Baio1977", "ReGenI2C", "releases", "latest"].joined(separator: "/")
            let htmlUrl = (json["html_url"] as? String) ?? fallbackPage

            var zipAssetURL: URL? = nil
            var zipDigest: String? = nil
            if let assets = json["assets"] as? [[String: Any]] {
                for asset in assets {
                    if let name = asset["name"] as? String,
                       name.lowercased().hasSuffix(".zip"),
                       let dlStr = asset["browser_download_url"] as? String,
                       let dlURL = URL(string: dlStr),
                       dlURL.scheme == "https",
                       let digest = asset["digest"] as? String,
                       digest.hasPrefix("sha256:") {
                        zipAssetURL = dlURL
                        zipDigest = String(digest.dropFirst("sha256:".count))
                        break
                    }
                }
            }

            DispatchQueue.main.async {
                if self.isVersion(remoteVersion, newerThan: currentVersion) {
                    let alert = NSAlert()
                    alert.messageText = String(format: NSLocalizedString("New Version Available: %@", comment: ""), tagName)
                    alert.informativeText = String(
                        format: NSLocalizedString("Current version: %@\nDo you want to update GenI2C now?", comment: ""),
                        currentVersion
                    )
                    alert.addButton(withTitle: NSLocalizedString("Update Now", comment: ""))
                    alert.addButton(withTitle: NSLocalizedString("Later", comment: ""))
                    if alert.runModal() == .alertFirstButtonReturn {
                        if let assetURL = zipAssetURL, let digest = zipDigest {
                            self.downloadAndInstallUpdate(from: assetURL, expectedDigest: digest, expectedVersion: remoteVersion, fallbackPage: htmlUrl)
                        } else if let releaseURL = URL(string: htmlUrl) {
                            self.openInFinderIfInteractive(releaseURL)
                        }
                    }
                } else if userInitiated {
                    self.Pop_up(
                        messageText: NSLocalizedString("You're up to date!", comment: ""),
                        informativeText: String(format: NSLocalizedString("GenI2C %@ is currently the latest version.", comment: ""), currentVersion)
                    )
                }
            }
        }.resume()
    }

    private func downloadAndInstallUpdate(from zipURL: URL, expectedDigest: String, expectedVersion: String, fallbackPage: String) {
        let progressAlert = NSAlert()
        progressAlert.messageText = NSLocalizedString("Updating GenI2C...", comment: "")
        progressAlert.informativeText = NSLocalizedString("Downloading and installing the latest version. The app will restart automatically.", comment: "")
        progressAlert.addButton(withTitle: NSLocalizedString("Please wait...", comment: ""))
        progressAlert.buttons.first?.isEnabled = false
        if let win = self.mainWindow ?? self.window {
            progressAlert.beginSheetModal(for: win, completionHandler: nil)
        }

        URLSession.shared.downloadTask(with: zipURL) { tempURL, _, error in
            let finishWithFallback: (String) -> Void = { reason in
                DispatchQueue.main.async {
                    if let win = self.mainWindow ?? self.window, let sheet = win.attachedSheet {
                        win.endSheet(sheet)
                    }
                    self.Pop_up(
                        messageText: NSLocalizedString("Update Failed", comment: ""),
                        informativeText: reason
                    )
                    if let url = URL(string: fallbackPage) {
                        self.openInFinderIfInteractive(url)
                    }
                }
            }

            guard error == nil, let tempURL = tempURL else {
                finishWithFallback(error?.localizedDescription ?? "Download error.")
                return
            }

            let fm = FileManager.default
            let workDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("GenI2C_Update_\(UUID().uuidString)")
            defer {
                do {
                    if fm.fileExists(atPath: workDir.path) { try fm.removeItem(at: workDir) }
                } catch {
                    NSLog("Failed to remove update workspace: %@", error.localizedDescription)
                }
            }
            do {
                try fm.createDirectory(at: workDir, withIntermediateDirectories: true, attributes: nil)
                let downloadedZip = workDir.appendingPathComponent("GenI2C.zip")
                try fm.moveItem(at: tempURL, to: downloadedZip)
                let digest = SHA256.hash(data: try Data(contentsOf: downloadedZip, options: .mappedIfSafe))
                    .map { String(format: "%02x", $0) }.joined()
                guard digest == expectedDigest.lowercased() else {
                    finishWithFallback("Update archive checksum does not match GitHub's release metadata.")
                    return
                }

                let extractDir = workDir.appendingPathComponent("Extracted")
                try fm.createDirectory(at: extractDir, withIntermediateDirectories: true, attributes: nil)

                let unzip = Process()
                unzip.launchPath = "/usr/bin/ditto"
                unzip.arguments = ["-xk", downloadedZip.path, extractDir.path]
                try unzip.run()
                unzip.waitUntilExit()

                guard unzip.terminationStatus == 0 else {
                    finishWithFallback("Failed to extract update archive.")
                    return
                }

                let newAppURL = extractDir.appendingPathComponent("GenI2C.app")
                guard let newBundle = Bundle(url: newAppURL),
                      newBundle.bundleIdentifier == Bundle.main.bundleIdentifier,
                      let newVersion = newBundle.infoDictionary?["CFBundleShortVersionString"] as? String,
                      !self.isVersion(newVersion, newerThan: expectedVersion),
                      !self.isVersion(expectedVersion, newerThan: newVersion) else {
                    finishWithFallback("The update bundle has an unexpected identifier or version.")
                    return
                }

                let currentAppURL = Bundle.main.bundleURL
                let pid = ProcessInfo.processInfo.processIdentifier
                let stagedURL = currentAppURL.deletingLastPathComponent().appendingPathComponent(".GenI2C-update-\(UUID().uuidString).app")
                let backupURL = currentAppURL.deletingLastPathComponent().appendingPathComponent("GenI2C-backup-\(UUID().uuidString).app")
                let verify = Process()
                verify.launchPath = "/usr/bin/codesign"
                verify.arguments = ["--verify", "--deep", "--strict", newAppURL.path]
                try verify.run()
                verify.waitUntilExit()
                guard verify.terminationStatus == 0 else {
                    finishWithFallback("The update bundle failed code signature verification.")
                    return
                }
                try fm.copyItem(at: newAppURL, to: stagedURL)

                let script = """
                while kill -0 "$1" 2>/dev/null; do sleep 0.2; done
                if ! mv "$3" "$4"; then
                    /usr/bin/osascript -e 'display alert "GenI2C update failed" message "The original application could not be moved. It has not been removed."'
                    open "$3"
                    exit 1
                fi
                if ! mv "$2" "$3"; then
                    if mv "$4" "$3"; then
                        /usr/bin/osascript -e 'display alert "GenI2C update failed" message "The original application was restored."'
                        open "$3"
                    else
                        /usr/bin/osascript -e 'display alert "GenI2C update failed" message "Restore the GenI2C-backup application in the installation folder manually."'
                    fi
                    exit 1
                fi
                open "$3" || /usr/bin/osascript -e 'display alert "GenI2C update installed" message "The application could not be reopened. The previous version is in the installation folder."'
                """

                let helper = Process()
                helper.launchPath = "/bin/sh"
                helper.arguments = ["-c", script, "geni2c-updater", "\(pid)", stagedURL.path, currentAppURL.path, backupURL.path]
                do {
                    try helper.run()
                } catch {
                    do {
                        try fm.removeItem(at: stagedURL)
                    } catch {
                        NSLog("Failed to remove staged update: %@", error.localizedDescription)
                    }
                    throw error
                }

                DispatchQueue.main.async {
                    NSApp.terminate(nil)
                }
            } catch {
                finishWithFallback(error.localizedDescription)
            }
        }.resume()
    }

    private func isVersion(_ remote: String, newerThan local: String) -> Bool {
        let rParts = remote.split(separator: ".").compactMap { Int($0) }
        let lParts = local.split(separator: ".").compactMap { Int($0) }
        let maxCount = max(rParts.count, lParts.count)
        for i in 0..<maxCount {
            let r = i < rParts.count ? rParts[i] : 0
            let l = i < lParts.count ? lParts[i] : 0
            if r > l { return true }
            if r < l { return false }
        }
        return false
    }
}

extension String {
    //返回第一次出现的指定子字符串在此字符串中的索引
    //（如果backwards参数设置为true，则返回最后出现的位置）
    func positionOf(sub:String, backwards:Bool = false)->Int {
        var pos = -1
        if let range = range(of:sub, options: backwards ? .backwards : .literal ) {
            if !range.isEmpty {
                pos = self.distance(from:startIndex, to:range.lowerBound)
            }
        }
        return pos
    }
}


extension AppDelegate: NSTabViewDelegate {
    func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        setupGenSSDTTooltips()
    }


    @discardableResult
    func selectInFinderIfInteractive(_ fullPath: String?, inFileViewerRootedAtPath rootFullPath: String) -> Bool {
        if ProcessInfo.processInfo.environment["GENI2C_BATCH_IN"] != nil { return true }
        return NSWorkspace.shared.selectFile(fullPath, inFileViewerRootedAtPath: rootFullPath)
    }

    @discardableResult
    func openInFinderIfInteractive(_ url: URL) -> Bool {
        if ProcessInfo.processInfo.environment["GENI2C_BATCH_IN"] != nil { return true }
        return NSWorkspace.shared.open(url)
    }

    @discardableResult
    func openFileIfInteractive(_ fullPath: String) -> Bool {
        if ProcessInfo.processInfo.environment["GENI2C_BATCH_IN"] != nil { return true }
        return NSWorkspace.shared.openFile(fullPath)
    }

    func inferCPUChoiceFromFileName(_ name: String) -> Int {
        let u = name.uppercased()
        if u.contains("SKYLAKE") { return 0 }
        if u.contains("KABY") || u.contains("COFFE") { return 1 }
        return 2
    }

}
