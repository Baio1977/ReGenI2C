//
//  Problem diagnosis.swift
//  GenI2C
//
//  Created by 梁怀宇 on 2019/6/28.
//  Copyright © 2019 梁怀宇. All rights reserved.
//

import Foundation
import IOKit

struct I2CKextStatus {
    let name: String
    let bundleID: String
    let category: String
    let isLoaded: Bool
    let version: String
    let address: String
}

private func runCommand(_ launchPath: String, arguments: [String], timeoutSeconds: TimeInterval = 12.0) -> String {
    let task = Process()
    let pipe = Pipe()
    task.standardOutput = pipe
    task.standardError = FileHandle.nullDevice
    task.launchPath = launchPath
    task.arguments = arguments

    var collected = Data()
    let lock = NSLock()
    let handle = pipe.fileHandleForReading
    handle.readabilityHandler = { fh in
        let chunk = fh.availableData
        if !chunk.isEmpty {
            lock.lock()
            // Limita a 2 MB per evitare saturazione memoria con -liludbgall
            if collected.count < 16_777_216 {
                collected.append(chunk)
            }
            lock.unlock()
        }
    }

    do {
        try task.run()
    } catch {
        handle.readabilityHandler = nil
        return ""
    }

    let deadline = Date().addingTimeInterval(timeoutSeconds)
    while task.isRunning && Date() < deadline {
        Thread.sleep(forTimeInterval: 0.05)
    }
    if task.isRunning {
        task.terminate()
    }
    task.waitUntilExit()
    handle.readabilityHandler = nil
    let remaining = handle.readDataToEndOfFile()
    if !remaining.isEmpty {
        lock.lock()
        if collected.count < 16_777_216 {
            collected.append(remaining)
        }
        lock.unlock()
    }
    return String(data: collected, encoding: .utf8) ?? ""
}

// kextstat is deprecated; prefer kmutil and fall back when it is unavailable or returns nothing.
func LoadedKextListing(bundleID: String? = nil) -> String {
    var kmArgs = ["showloaded", "--variant-suffix", "release"]
    var ksArgs: [String] = []
    if let id = bundleID {
        kmArgs += ["-b", id]
        ksArgs = ["-b", id]
    }
    if FileManager.default.isExecutableFile(atPath: "/usr/bin/kmutil") {
        let out = runCommand("/usr/bin/kmutil", arguments: kmArgs)
        if out.contains("Name (Version)") { return out }
    }
    return runCommand("/usr/sbin/kextstat", arguments: ksArgs)
}

func ParseLoadedKexts() -> [(bundleID: String, version: String, address: String)] {
    let raw = LoadedKextListing()
    var results: [(bundleID: String, version: String, address: String)] = []
    for line in raw.components(separatedBy: "\n") {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty || trimmed.hasPrefix("Index") { continue }
        // Format: Index Refs Address Size Wired Name (Version) UUID <Linked Against>
        let parts = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
        guard parts.count >= 7 else { continue }
        let address = parts[2]
        let bundleID = parts[5]
        let version = parts[6].replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
        results.append((bundleID: bundleID, version: version, address: address))
    }
    return results
}

func InspectAllI2CKexts() -> [I2CKextStatus] {
    let loaded = ParseLoadedKexts()
    let knownKexts: [(name: String, matchTokens: [String], defaultID: String, category: String)] = [
        ("VoodooI2C", ["com.alexandred.VoodooI2C"], "com.alexandred.VoodooI2C", "Core"),
        ("VoodooI2CServices", ["VoodooI2CServices"], "com.alexandred.VoodooI2CServices", "Core"),
        ("VoodooGPIO", ["VoodooGPIO"], "org.coolstar.VoodooGPIO", "Dependency"),
        ("VoodooInput", ["VoodooInput"], "me.kishorprins.VoodooInput", "Dependency"),
        ("VoodooI2CHID", ["VoodooI2CHID"], "com.alexandred.VoodooI2CHID", "Satellite"),
        ("AlpsHID", ["AlpsHID"], "com.baio1977.AlpsHID", "Satellite"),
        ("VoodooI2CELAN", ["VoodooI2CELAN"], "me.kishorprins.VoodooI2CELAN", "Satellite"),
        ("VoodooI2CSynaptics", ["VoodooI2CSynaptics"], "com.alexandred.VoodooI2CSynaptics", "Satellite"),
        ("VoodooI2CFTE", ["VoodooI2CFTE"], "me.kishorprins.VoodooI2CFTE", "Satellite"),
        ("VoodooI2CAtmelMXT", ["VoodooI2CAtmelMXT"], "org.coolstar.VoodooI2CAtmelMXT", "Satellite"),
        ("VoodooI2CUPDDEngine", ["VoodooI2CUPDDEngine"], "com.blankmac.VoodooI2CUPDDEngine", "Satellite"),
        ("VoodooI2CGoodix", ["VoodooI2CGoodix"], "com.alexandred.VoodooI2CGoodix", "Satellite"),
        ("VoodooRMI", ["VoodooRMI"], "com.1revenger1.VoodooRMI", "Companion"),
        ("VoodooSMBus", ["VoodooSMBus"], "org.coolstar.VoodooSMBus", "Companion"),
        ("VoodooPS2Trackpad", ["VoodooPS2Trackpad"], "as.acidanthera.voodoo.driver.PS2Trackpad", "Companion"),
        ("AppleIntelLpssI2C", ["com.apple.driver.AppleIntelLpssI2C"], "com.apple.driver.AppleIntelLpssI2C", "Apple Conflict"),
        ("AppleIntelLpssI2CController", ["com.apple.driver.AppleIntelLpssI2CController"], "com.apple.driver.AppleIntelLpssI2CController", "Apple Conflict")
    ]

    var statuses: [I2CKextStatus] = []
    var matchedBundles = Set<String>()

    for item in knownKexts {
        if let found = loaded.first(where: { entry in
            if item.name == "VoodooI2C" {
                return entry.bundleID == "com.alexandred.VoodooI2C"
            }
            if item.name == "AppleIntelLpssI2C" {
                return entry.bundleID == "com.apple.driver.AppleIntelLpssI2C"
            }
            return item.matchTokens.contains { entry.bundleID.localizedCaseInsensitiveContains($0) }
        }) {
            matchedBundles.insert(found.bundleID)
            statuses.append(I2CKextStatus(
                name: item.name,
                bundleID: found.bundleID,
                category: item.category,
                isLoaded: true,
                version: found.version,
                address: found.address
            ))
        } else {
            statuses.append(I2CKextStatus(
                name: item.name,
                bundleID: item.defaultID,
                category: item.category,
                isLoaded: false,
                version: "-",
                address: "-"
            ))
        }
    }

    // Eventuali satelliti extra non in lista (es. fork personalizzati VoodooI2C* / *HID)
    for entry in loaded where !matchedBundles.contains(entry.bundleID) {
        let extraTokens = ["VoodooI2C", "AlpsHID", "VoodooELAN", "VoodooRMI", "VoodooSMBus", "VoodooGPIO", "VoodooInput", "Goodix", "Synaptics"]
        if extraTokens.contains(where: { entry.bundleID.localizedCaseInsensitiveContains($0) }) {
            let shortName = entry.bundleID.components(separatedBy: ".").last ?? entry.bundleID
            statuses.append(I2CKextStatus(
                name: shortName,
                bundleID: entry.bundleID,
                category: "Extra Satellite",
                isLoaded: true,
                version: entry.version,
                address: entry.address
            ))
        }
    }

    return statuses
}

func GenerateI2CDebugReport() -> String {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    let timestamp = dateFormatter.string(from: Date())
    let cpu = runCommand("/usr/sbin/sysctl", arguments: ["-n", "machdep.cpu.brand_string"]).trimmingCharacters(in: .whitespacesAndNewlines)
    let macosVer = runCommand("/usr/bin/sw_vers", arguments: ["-productVersion"]).trimmingCharacters(in: .whitespacesAndNewlines)

    var lines: [String] = []
    lines.append("==========================================================")
    lines.append(" GenI2C - I2C Kexts & Satellites Debug Session")
    lines.append(" Timestamp: \(timestamp)")
    lines.append(" macOS:     \(macosVer) | CPU: \(cpu)")
    lines.append("==========================================================\n")

    let statuses = InspectAllI2CKexts()
    lines.append("[1] KEXT STATUS (Core, Dependencies, Satellites, Conflicts)")
    lines.append("----------------------------------------------------------")
    for s in statuses {
        let stateStr = s.isLoaded ? "[LOADED]    " : "[NOT LOADED]"
        let verStr = s.isLoaded ? "v\(s.version) @ \(s.address)" : ""
        lines.append("\(stateStr) [\(s.category)] \(s.name) (\(s.bundleID)) \(verStr)")
    }

    lines.append("\n[2] IOREGISTRY I2C & HID NODES")
    lines.append("----------------------------------------------------------")
    let ioTree = FetchAllIOServiceTree()
    let universalSummary = BuildUniversalI2CTelemetrySummary(preloadedTree: ioTree)
    if !universalSummary.isEmpty {
        lines.append("--- Universal I2C & Touchpad Telemetry Summary ---")
        lines.append(universalSummary)
    }

    let reportClasses = [
        "VoodooI2CControllerDriver",
        "VoodooGPIO",
        "VoodooI2CDeviceNub",
        "VoodooI2CHIDDevice",
        "AlpsHIDEventDriver",
        "VoodooI2CELANTouchpadDriver",
        "VoodooI2CSynapticsDevice",
        "VoodooI2CFTETouchpadDriver",
        "VoodooI2CAtmelMXTDevice",
        "VoodooI2CUPDDEngine",
        "VoodooI2CGoodixTouchpadDriver",
        "VoodooInputSimulatorDevice"
    ]
    for cls in reportClasses {
        let out = ExtractIORegClassSection(from: ioTree, className: cls, maxLines: 65)
        if !out.isEmpty {
            lines.append("\n--- \(cls) IORegistry ---")
            lines.append(out)
        }
    }

    let (haveErr, haveWarn, diagMsgs) = DiagnosisLog()
    lines.append("\n[3] AUTOMATED LOG DIAGNOSIS")
    lines.append("----------------------------------------------------------")
    if diagMsgs.isEmpty {
        lines.append("Status: OK (No known VoodooI2C/AlpsHID errors detected in boot log)")
    } else {
        lines.append("Status: \(haveErr ? "ERROR" : (haveWarn ? "WARNING" : "INFO"))")
        for m in diagMsgs {
            lines.append(" - \(m)")
        }
    }

    let bootArgs = GetCurrentBootArgs()
    let hasAnyI2CDbg = HasAnyI2CDebugBootArg(bootArgs: bootArgs)
    lines.append("\n[4] RECENT BOOT CONSOLE & KERNEL LOGS (All I2C / Touchpad Kexts)")
    if !bootArgs.isEmpty {
        lines.append("Boot-args: \(bootArgs)")
    }
    lines.append("----------------------------------------------------------")
    let filteredLines = FetchI2CKernelLogs(includeInfo: true, includeDebug: hasAnyI2CDbg, filterPacketFlood: true)
    if filteredLines.isEmpty {
        lines.append("No matching boot log lines found.")
    } else {
        lines.append(contentsOf: filteredLines.suffix(150))
    }

    return lines.joined(separator: "\n") + "\n"
}

func DiagnosisCPU() -> Bool {
    let cpuString = runCommand("/usr/sbin/sysctl", arguments: ["-n", "machdep.cpu.brand_string"])
    if cpuString.contains("Intel") && cpuString.contains("Core") {
        let tokens = cpuString.components(separatedBy: CharacterSet(charactersIn: " -"))
        for token in tokens {
            let digits = token.prefix { $0.isNumber }
            if digits.count == 5, let gen = Int(digits.prefix(2)) {
                return gen >= 10 && gen <= 15
            } else if digits.count == 4, let gen = Int(digits.prefix(1)) {
                return gen >= 4
            }
        }
    }
    return false
}

func DiagnosisAppleIntel() -> (Bool, Bool) {
    let lpssI2C = LoadedKextListing(bundleID: "com.apple.driver.AppleIntelLpssI2C")
        .components(separatedBy: "\n").filter { !$0.isEmpty }
    let lpssController = LoadedKextListing(bundleID: "com.apple.driver.AppleIntelLpssI2CController")
        .components(separatedBy: "\n").filter { !$0.isEmpty }
    return (lpssI2C.count > 1, lpssController.count > 1)
}

func DiagnosisVoodooI2C() -> Bool {
    let out = LoadedKextListing(bundleID: "com.alexandred.VoodooI2C")
        .components(separatedBy: "\n").filter { !$0.isEmpty }
    return out.count > 1
}

func DiagnosisMT2() -> Bool {
    let out = runCommand("/usr/sbin/ioreg", arguments: ["-c", "AppleMultitouchDevice", "-r", "-d", "1"])
    if out.contains("AppleMultitouchDevice") || out.contains("MT2") {
        return true
    }
    let nubOut = runCommand("/usr/sbin/ioreg", arguments: ["-c", "VoodooI2CMT2ActuatorDevice", "-r", "-d", "1"])
    return nubOut.contains("VoodooI2CMT2ActuatorDevice")
}

func GetCurrentBootArgs() -> String {
    return runCommand("/usr/sbin/nvram", arguments: ["boot-args"])
        .replacingOccurrences(of: "boot-args", with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

func HasAnyI2CDebugBootArg(bootArgs: String) -> Bool {
    let dbgArgs = ["-alpshiddbg", "-voodooi2cdbg", "-voodooinpdbg", "-voodoogpiodbg", "-voodooelandbg", "-voodoormidbg"]
    return dbgArgs.contains { bootArgs.localizedCaseInsensitiveContains($0) }
}

func BuildI2CLogPredicate() -> String {
    let tokens = [
        "VoodooI2C", "VoodooGPIO", "AlpsHID", "VoodooInput",
        "VoodooELAN", "Synaptics", "Goodix", "Atmel", "VoodooFTE",
        "UPDD", "VoodooRMI", "VoodooSMBus", "AppleIntelLpssI2C"
    ]
    let msgClauses = tokens.map { "(eventMessage CONTAINS[c] \"\($0)\")" }.joined(separator: " OR ")
    return "(subsystem == \"com.baio1977.AlpsHID\") OR (subsystem == \"com.blankmac.AlpsHID\") OR (subsystem BEGINSWITH \"com.alexandred.Voodoo\") OR (subsystem BEGINSWITH \"org.coolstar.Voodoo\") OR (subsystem BEGINSWITH \"me.kishorprins.Voodoo\") OR (subsystem BEGINSWITH \"as.acidanthera.voodoo\") OR (senderImagePath CONTAINS[c] \"Voodoo\") OR (senderImagePath CONTAINS[c] \"AlpsHID\") OR ((process == \"kernel\") AND (\(msgClauses)))"
}

func FetchI2CKernelLogs(includeInfo: Bool, includeDebug: Bool, filterPacketFlood: Bool) -> [String] {
    var args = ["show", "--style", "compact"]
    if includeInfo { args.append("--info") }
    if includeDebug { args.append("--debug") }
    let timeWindow = includeDebug ? "10m" : "boot"
    args.append(contentsOf: ["--predicate", BuildI2CLogPredicate(), "--last", timeWindow])
    let rawLog = runCommand("/usr/bin/log", arguments: args, timeoutSeconds: 15.0)
    var lines = rawLog.components(separatedBy: "\n").filter { line in
        !line.isEmpty && !line.contains("log run noninteractively")
    }
    if filterPacketFlood {
        // Mantiene tutti i log di init/hardware/sleep/wake/errori e limita il flood ad alta frequenza dei pacchetti touch
        let floodMarkers = ["[DBG]", "Receiving report:", "Getting touched", "Finger ", "keyPressed ="]
        var nonFlood: [String] = []
        var dbgLines: [String] = []
        for line in lines {
            if floodMarkers.contains(where: { line.contains($0) }) {
                dbgLines.append(line)
            } else {
                nonFlood.append(line)
            }
        }
        if dbgLines.count > 35 {
            let omitted = dbgLines.count - 35
            nonFlood.append("... [Touchpad DBGLOG: \(omitted) high-frequency packet lines omitted; use Deep Kext Debug for full trace] ...")
            nonFlood.append(contentsOf: dbgLines.suffix(35))
        } else {
            nonFlood.append(contentsOf: dbgLines)
        }
        lines = nonFlood
    }
    return lines
}

func IdentifyTouchpadVendor(vid: Int) -> String {
    switch vid {
    case 0x044E: return "ALPS"
    case 0x0488: return "Cirque"
    case 0x04F3: return "ELAN"
    case 0x06CB: return "Synaptics"
    case 0x27C6: return "Goodix"
    case 0x03EB: return "Atmel"
    case 0x2808: return "FTE"
    case 0x056A: return "Wacom"
    case 0x05AC: return "Apple / VoodooInput MT2"
    default: return "Unknown"
    }
}

func ExtractIORegProperties(_ ioregOutput: String, keys: [String]) -> [String: String] {
    var found: [String: String] = [:]
    for line in ioregOutput.components(separatedBy: "\n") {
        var trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("|") {
            trimmed = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        for k in keys where found[k] == nil {
            let prefix = "\"\(k)\" ="
            if trimmed.hasPrefix(prefix) {
                let val = trimmed.replacingOccurrences(of: prefix, with: "").trimmingCharacters(in: .whitespaces)
                found[k] = val
            }
        }
    }
    return found
}

func FetchAllIOServiceTree() -> String {
    return runCommand("/usr/sbin/ioreg", arguments: ["-p", "IOService", "-l", "-w", "0"], timeoutSeconds: 8.0)
}

func ExtractIORegClassSection(from tree: String, className: String, maxLines: Int = 60) -> String {
    let lines = tree.components(separatedBy: "\n")
    var result: [String] = []
    var capturing = false
    var baseIndent = 0
    for line in lines {
        if line.contains("<class \(className),") {
            if !result.isEmpty { result.append("") }
            capturing = true
            baseIndent = line.prefix(while: { $0 == " " || $0 == "|" }).count
            result.append(line)
            continue
        }
        if capturing {
            let curIndent = line.prefix(while: { $0 == " " || $0 == "|" }).count
            if curIndent <= baseIndent && line.contains("+-o ") {
                capturing = false
                continue
            }
            if result.count < maxLines {
                result.append(line)
            } else if result.count == maxLines {
                result.append("  | ... [truncated for readability] ...")
            }
        }
    }
    return result.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
}

func BuildUniversalI2CTelemetrySummary(preloadedTree: String? = nil) -> String {
    var out: [String] = []

    // 1. Bus & ACPI Nub info
    let nubOut = runCommand("/usr/sbin/ioreg", arguments: ["-c", "VoodooI2CDeviceNub", "-r", "-d", "1", "-w", "0"], timeoutSeconds: 4.0)
    if !nubOut.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        let nubProps = ExtractIORegProperties(nubOut, keys: ["IOName", "i2cAddress", "sclHz", "Interrupt Mode", "gpioPin", "gpioIRQ", "_STA"])
        var busParts: [String] = []
        if let ioName = nubProps["IOName"] {
            busParts.append("ACPI Device: \(ioName.replacingOccurrences(of: "\"", with: ""))")
        }
        if let addrStr = nubProps["i2cAddress"], let addr = Int(addrStr) {
            busParts.append(String(format: "I2C Addr: 0x%02X (%d)", addr, addr))
        }
        if let hzStr = nubProps["sclHz"], let hz = Int(hzStr), hz > 0 {
            busParts.append("Bus Speed: \(hz / 1000) kHz")
        }
        if let mode = nubProps["Interrupt Mode"] {
            var intDesc = "Interrupt: \(mode.replacingOccurrences(of: "\"", with: ""))"
            if let pin = nubProps["gpioPin"] { intDesc += " (Pin \(pin)" + (nubProps["gpioIRQ"].map { ", IRQ \($0))" } ?? ")") }
            busParts.append(intDesc)
        }
        if !busParts.isEmpty {
            out.append(busParts.joined(separator: " | "))
        }
    }

    // 2. Satellite / HID Driver info (cerca in ordine di specificita')
    let satelliteCandidates = [
        "AlpsHIDEventDriver",
        "VoodooI2CELANTouchpadDriver",
        "VoodooI2CSynapticsDevice",
        "VoodooI2CFTETouchpadDriver",
        "VoodooI2CAtmelMXTDevice",
        "VoodooI2CUPDDEngine",
        "VoodooI2CGoodixTouchpadDriver",
        "VoodooI2CHIDDevice"
    ]
    for cls in satelliteCandidates {
        let drvOut = runCommand("/usr/sbin/ioreg", arguments: ["-c", cls, "-r", "-d", "1", "-w", "0"], timeoutSeconds: 3.0)
        if !drvOut.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let summary = ParseAlpsHIDDriverSummary(ioregOutput: drvOut)
            if !summary.isEmpty {
                out.append("Active Driver: \(cls)")
                out.append(summary)
                break
            }
        }
    }

    // 3. AppleMultitouchDevice (MT2 gesture / sensor matrix)
    let mt2Out = runCommand("/usr/sbin/ioreg", arguments: ["-c", "AppleMultitouchDevice", "-r", "-d", "1", "-w", "0"], timeoutSeconds: 3.0)
    if !mt2Out.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        let mt2Props = ExtractIORegProperties(mt2Out, keys: ["Sensor Rows", "Sensor Columns", "Sensor Surface Width", "Sensor Surface Height", "ForceSupported"])
        var mt2Parts: [String] = []
        if let r = mt2Props["Sensor Rows"], let c = mt2Props["Sensor Columns"] {
            mt2Parts.append("MT2 Matrix: \(c)x\(r)")
        }
        if let w = mt2Props["Sensor Surface Width"], let h = mt2Props["Sensor Surface Height"] {
            mt2Parts.append("Surface: \(w)x\(h)")
        }
        if let force = mt2Props["ForceSupported"] {
            mt2Parts.append("ForceTouch: \(force)")
        }
        if !mt2Parts.isEmpty {
            out.append(mt2Parts.joined(separator: " | "))
        }
    }

    // 4. Transport (I2C vs USB), HID Collections & TrackPoint / VoodooInput Stack
    let hidStackSummary = BuildHIDCollectionsAndTransportSummary(preloadedTree: preloadedTree)
    if !hidStackSummary.isEmpty {
        out.append(hidStackSummary)
    }

    // 5. Sleep/Wake & Power Management Health
    let pmSummary = BuildSleepWakeHealthSummary(preloadedTree: preloadedTree)
    if !pmSummary.isEmpty {
        out.append(pmSummary)
    }

    let joined = out.joined(separator: "\n")
    if joined.contains("TouchScreen") && !joined.contains("TouchPad") {
        // Touchscreens also go through the MT2 simulator; label them so they are not read as trackpads.
        return "Device Type: Touchscreen\n" + joined.replacingOccurrences(of: "MT2 Matrix:", with: "Touchscreen MT2 Matrix:")
    }
    return joined
}

func DecodeHIDUsagePair(page: Int, usage: Int) -> String {
    switch (page, usage) {
    case (0x01, 0x01): return "Pointer"
    case (0x01, 0x02): return "Mouse"
    case (0x01, 0x06): return "Keyboard"
    case (0x0D, 0x04): return "TouchScreen"
    case (0x0D, 0x05): return "TouchPad"
    case (0x0D, 0x02): return "Pen/Stylus"
    default:
        if page >= 0xFF00 {
            return String(format: "Vendor(0x%04X:0x%02X)", page, usage)
        }
        return String(format: "HID(0x%02X:0x%02X)", page, usage)
    }
}

func BuildHIDCollectionsAndTransportSummary(preloadedTree: String? = nil) -> String {
    var lines: [String] = []
    let tree = preloadedTree ?? FetchAllIOServiceTree()

    // Rileva Transport reale (I2C vs USB) e collezioni HID dai driver attivi
    let driverClasses = [
        "AlpsHIDEventDriver",
        "VoodooI2CELANTouchpadDriver",
        "VoodooI2CSynapticsDevice",
        "VoodooI2CFTETouchpadDriver",
        "VoodooI2CAtmelMXTDevice",
        "VoodooI2CUPDDEngine",
        "VoodooI2CGoodixTouchpadDriver",
        "VoodooI2CHIDDevice"
    ]
    var drvBlock = ""
    for cls in driverClasses {
        let out = runCommand("/usr/sbin/ioreg", arguments: ["-c", cls, "-r", "-d", "1", "-w", "0"], timeoutSeconds: 3.0)
        if !out.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            drvBlock = out
            break
        }
    }

    if !drvBlock.isEmpty {
        let props = ExtractIORegProperties(drvBlock, keys: ["Transport", "LocationID", "DeviceUsagePairs", "VoodooInput Trackpoint"])
        var transportParts: [String] = []
        if let tr = props["Transport"]?.replacingOccurrences(of: "\"", with: ""), !tr.isEmpty {
            transportParts.append("Transport: \(tr)")
        }
        if let loc = props["LocationID"], let locInt = Int(loc), locInt != 0 {
            transportParts.append(String(format: "LocationID: 0x%08X", locInt))
        }
        if let pairsRaw = props["DeviceUsagePairs"] {
            let regex = try? NSRegularExpression(pattern: #"\"DeviceUsagePage\"=(\d+),\"DeviceUsage\"=(\d+)"#)
            let ns = pairsRaw as NSString
            let matches = regex?.matches(in: pairsRaw, range: NSRange(location: 0, length: ns.length)) ?? []
            var decoded: [String] = []
            for m in matches where m.numberOfRanges == 3 {
                if let p = Int(ns.substring(with: m.range(at: 1))),
                   let u = Int(ns.substring(with: m.range(at: 2))) {
                    let label = DecodeHIDUsagePair(page: p, usage: u)
                    if !decoded.contains(label) { decoded.append(label) }
                }
            }
            if !decoded.isEmpty {
                transportParts.append("HID Collections: [\(decoded.joined(separator: ", "))]")
            }
        }
        if !transportParts.isEmpty {
            lines.append(transportParts.joined(separator: " | "))
        }

        if let tpRaw = props["VoodooInput Trackpoint"] {
            var btnCount = "3"
            if let r = tpRaw.range(of: #"\"Button Count\"=(\d+)"#, options: .regularExpression) {
                let sub = String(tpRaw[r])
                btnCount = sub.components(separatedBy: "=").last ?? "3"
            }
            lines.append("TrackPoint Config: Present (Buttons: \(btnCount))")
        }
    }

    let hasSim = tree.contains("<class VoodooInputSimulatorDevice,")
    let hasAct = tree.contains("<class VoodooInputActuatorDevice,")
    let hasAppleMT = tree.contains("<class AppleMultitouchTrackpadHIDEventDriver,")
    lines.append("VoodooInput Stack: Simulator=\(hasSim ? "Active" : "Missing") | Actuator=\(hasAct ? "Active" : "Missing") | AppleMT2Driver=\(hasAppleMT ? "Active" : "Missing")")

    return lines.joined(separator: "\n")
}

func BuildSleepWakeHealthSummary(preloadedTree: String? = nil) -> String {
    var lines: [String] = []
    let tree = preloadedTree ?? FetchAllIOServiceTree()

    // 1. Verifica CurrentPowerState su Controller, HIDDevice e EventDriver
    let pmClasses = ["VoodooI2CControllerDriver", "VoodooI2CHIDDevice", "AlpsHIDEventDriver", "VoodooInputSimulatorDevice"]
    var pmStates: [String] = []
    for cls in pmClasses {
        let sec = ExtractIORegClassSection(from: tree, className: cls, maxLines: 45)
        guard !sec.isEmpty else { continue }
        if let r = sec.range(of: #"\"CurrentPowerState\"=(\d+)"#, options: .regularExpression) {
            let val = String(sec[r]).components(separatedBy: "=").last ?? "?"
            pmStates.append("\(cls)=\(val)")
        }
    }
    if !pmStates.isEmpty {
        lines.append("Power States (PM): \(pmStates.joined(separator: " -> "))")
    }

    // 2. Ultimi eventi Sleep/Wake nella sessione di boot corrente
    var bootDateStr = ""
    let bootRaw = runCommand("/usr/sbin/sysctl", arguments: ["-n", "kern.boottime"], timeoutSeconds: 2.0)
    if let secRange = bootRaw.range(of: #"sec = (\d+)"#, options: .regularExpression) {
        let secStr = String(bootRaw[secRange]).replacingOccurrences(of: "sec = ", with: "")
        if let secVal = TimeInterval(secStr) {
            let df = DateFormatter()
            df.dateFormat = "yyyy-MM-dd HH:mm:ss"
            bootDateStr = df.string(from: Date(timeIntervalSince1970: secVal))
        }
    }
    let pmLog = runCommand("/usr/bin/pmset", arguments: ["-g", "log"], timeoutSeconds: 4.0)
    let wakeEvents = pmLog.components(separatedBy: "\n").filter { l in
        let isEvent = (l.contains("\tSleep  ") || l.contains("\tWake   ") || l.contains("\tDarkWake")) && l.contains("Using ")
        guard isEvent else { return false }
        if !bootDateStr.isEmpty && l.count >= 19 {
            return String(l.prefix(19)) >= bootDateStr
        }
        return true
    }
    if let lastWake = wakeEvents.last?.trimmingCharacters(in: .whitespaces), !lastWake.isEmpty {
        lines.append("Last System Power Event: \(lastWake)")
    } else {
        lines.append("Last System Power Event: Current Boot (no Sleep/Wake cycle recorded yet)")
    }

    let recentLogs = FetchI2CKernelLogs(includeInfo: true, includeDebug: false, filterPacketFlood: false)
    let wakeKextEvents = recentLogs.filter { l in
        l.contains("Awake") || l.contains("Woke up") || l.contains("Post-wake") || l.contains("Going to sleep") || l.contains("adaptive fallback poll")
    }
    if !wakeKextEvents.isEmpty {
        lines.append("Kext Post-Wake Events: \(wakeKextEvents.count) event(s) recorded (last: \(wakeKextEvents.last ?? ""))")
    }

    return lines.joined(separator: "\n")
}

func ParseAlpsHIDDriverSummary(ioregOutput: String) -> String {
    let keys = ["VendorID", "ProductID", "Logical Max X", "Logical Max Y", "Physical Max X", "Physical Max Y", "PhysicalScale", "ReportInterval"]
    let found = ExtractIORegProperties(ioregOutput, keys: keys)
    guard !found.isEmpty else { return "" }
    var out: [String] = []
    if let vidStr = found["VendorID"], let vid = Int(vidStr) {
        let vendorName = IdentifyTouchpadVendor(vid: vid)
        let pidPart = found["ProductID"].flatMap { Int($0) }.map { String(format: " | ProductID: 0x%04X (%d)", $0, $0) } ?? ""
        out.append(String(format: "VendorID: 0x%04X (%d - %@)%@", vid, vid, vendorName, pidPart))
    }
    if let lx = found["Logical Max X"], let ly = found["Logical Max Y"] {
        out.append("Logical Max:  X = \(lx), Y = \(ly)")
    }
    if let px = found["Physical Max X"], let py = found["Physical Max Y"] {
        out.append("Physical Max: X = \(px), Y = \(py)")
    }
    if let scale = found["PhysicalScale"] {
        out.append("PhysicalScale: \(scale)")
    }
    return out.joined(separator: "\n")
}

func DiagnosisLog() -> (Bool, Bool, [String]) {
    let logLines = FetchI2CKernelLogs(includeInfo: true, includeDebug: false, filterPacketFlood: false)
    var haveError = false
    var haveWarning = false
    var errors: [String] = []

    let (lpssBusLoaded, lpssCtrlLoaded) = DiagnosisAppleIntel()
    if lpssBusLoaded || lpssCtrlLoaded {
        haveError = true
        errors.append("AppleIntelLpssI2C / Controller is loaded and blocking VoodooI2C (check SSDT-XOSI or _OSI patch).")
    }

    for line in logLines {
        if line.contains("Could not find GPIO controller") {
            haveError = true
            errors.append(NSLocalizedString("The GPIO controller enable patch has not been applied.", comment: ""))
        } else if line.contains("Pin cannot be used as IRQ") {
            haveError = true
            errors.append(NSLocalizedString("The GPIO pin for your device in the DSDT is likely wrong.", comment: ""))
        } else if line.contains("Could not get interrupt event source") {
            if line.contains("using polling instead") {
                haveWarning = true
                errors.append(NSLocalizedString("Device works in polling mode", comment: ""))
            } else {
                haveError = true
                errors.append(NSLocalizedString("Could not find either APIC or GPIO interrupts in your device's DSDT entry.", comment: ""))
            }
        } else if line.contains("Unknown Synopsys component type: 0xffffffff") {
            haveError = true
            errors.append(NSLocalizedString("The I2C controller patch has not been applied.", comment: ""))
        } else if line.contains("Found F12 but this protocol is not yet implemented") {
            haveError = true
            errors.append(NSLocalizedString("The Synaptics device implements F12 which is not yet supported by VoodooI2CSynaptics.", comment: ""))
        } else if line.contains("cannot be used as IRQ") {
            haveError = true
            errors.append(NSLocalizedString("GPIO Pin Out of range", comment: ""))
        } else if line.contains("slave address not acknowledged (7bit mode)") {
            haveError = true
            errors.append(NSLocalizedString("Slave Address Error", comment: ""))
        } else if line.contains("Could not get controller") {
            haveError = true
            errors.append(NSLocalizedString("Could not get controller", comment: ""))
        } else if line.contains("Warning: Error getting bus config, using defaults where necessary") {
            haveWarning = true
            errors.append(NSLocalizedString("Missing SSCN or FMCN bus speed config", comment: ""))
        } else if !line.contains("kernelmanager_helper") && !line.contains("log run noninteractively") {
            let satNames = ["AlpsHID", "VoodooI2CHID", "VoodooI2CELAN", "VoodooELAN", "VoodooI2CSynaptics", "VoodooI2CFTE", "VoodooI2CAtmelMXT", "VoodooI2CUPDDEngine", "VoodooI2CGoodix", "VoodooRMI", "VoodooSMBus"]
            if let matchedSat = satNames.first(where: { line.localizedCaseInsensitiveContains($0) }),
               (line.localizedCaseInsensitiveContains("error") || line.localizedCaseInsensitiveContains("failed") || line.localizedCaseInsensitiveContains("Could not") || line.localizedCaseInsensitiveContains("timed out")) {
                haveError = true
                errors.append("\(matchedSat) reported an initialization/communication error in log.")
            } else if line.contains("VoodooInput") && line.localizedCaseInsensitiveContains("failed") {
                haveWarning = true
                errors.append(NSLocalizedString("VoodooInput reported a warning/failure in kernel log.", comment: ""))
            }
        }
    }

    var uniqueErrors: [String] = []
    for err in errors where !uniqueErrors.contains(err) {
        uniqueErrors.append(err)
    }
    return (haveError, haveWarning, uniqueErrors)
}

func FetchKernelDmesgI2CLines() -> [String] {
    let scriptSource = "do shell script \"/sbin/dmesg\" with administrator privileges"
    guard let script = NSAppleScript(source: scriptSource) else { return [] }
    var errDict: NSDictionary?
    let res = script.executeAndReturnError(&errDict)
    guard errDict == nil, let raw = res.stringValue, !raw.isEmpty else { return [] }
    let tokens = ["AlpsHID", "VoodooI2C", "VoodooGPIO", "VoodooInput", "VoodooELAN", "Synaptics", "Goodix", "Atmel", "VoodooFTE", "UPDD", "VoodooRMI", "VoodooSMBus", "AppleIntelLpssI2C"]
    return raw.components(separatedBy: CharacterSet.newlines).filter { line in
        let t = line.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return false }
        return tokens.contains { t.localizedCaseInsensitiveContains($0) }
    }
}

func GenerateDeepKextDebugReport() -> String {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    let timestamp = dateFormatter.string(from: Date())

    var lines: [String] = []
    lines.append("==========================================================")
    lines.append(" GenI2C - DEEP KEXT DEBUG SESSION (DEBUG BUILDS REQUIRED)")
    lines.append(" Timestamp: \(timestamp)")
    lines.append("==========================================================")
    lines.append("NOTE: Deep verbose logs require DEBUG builds of VoodooI2C,")
    lines.append("      VoodooInput and your satellite kext (e.g. AlpsHID Debug).\n")

    let statuses = InspectAllI2CKexts()
    lines.append("[1] ACTIVE KEXTS & BUILD TYPE CHECK")
    lines.append("----------------------------------------------------------")
    for s in statuses where s.isLoaded {
        lines.append("[LOADED] \(s.name) (\(s.bundleID)) v\(s.version) @ \(s.address)")
    }

    lines.append("\n[2] MULTITOUCH & HID DRIVER STACK (IORegistry)")
    lines.append("----------------------------------------------------------")
    let ioTree = FetchAllIOServiceTree()
    let universalSummary = BuildUniversalI2CTelemetrySummary(preloadedTree: ioTree)
    if !universalSummary.isEmpty {
        lines.append("--- Universal I2C & Touchpad Telemetry Summary ---")
        lines.append(universalSummary)
    }
    let driverClasses = [
        "AlpsHIDEventDriver",
        "VoodooI2CELANTouchpadDriver",
        "VoodooI2CSynapticsDevice",
        "VoodooI2CFTETouchpadDriver",
        "VoodooI2CAtmelMXTDevice",
        "VoodooI2CUPDDEngine",
        "VoodooI2CGoodixTouchpadDriver",
        "VoodooInputSimulatorDevice",
        "AppleMultitouchDevice",
        "VoodooI2CHIDDevice",
        "VoodooI2CDeviceNub",
        "VoodooI2CControllerDriver",
        "VoodooGPIO"
    ]
    for cls in driverClasses {
        let out = ExtractIORegClassSection(from: ioTree, className: cls, maxLines: 65)
        if !out.isEmpty {
            lines.append("--- \(cls) ---")
            lines.append(out)
        }
    }

    lines.append("\n[3] KERNEL RING BUFFER (dmesg - AlpsHID / VoodooI2C / VoodooGPIO / VoodooInput)")
    lines.append("----------------------------------------------------------")
    let dmesgLines = FetchKernelDmesgI2CLines()
    if dmesgLines.isEmpty {
        lines.append("No matching dmesg lines (or administrator prompt canceled).")
    } else {
        lines.append(contentsOf: dmesgLines.suffix(150))
    }

    lines.append("\n[4] UNIFIED LOGS (log show --info --debug)")
    lines.append("----------------------------------------------------------")
    let cleanLines = FetchI2CKernelLogs(includeInfo: true, includeDebug: true, filterPacketFlood: false)
    if cleanLines.isEmpty {
        lines.append("No kernel debug messages found in unified log.")
    } else {
        lines.append(contentsOf: cleanLines.suffix(150))
    }

    return lines.joined(separator: "\n") + "\n"
}

func InspectExtraI2CInfo() -> (deps: String, acpiPath: String, hidIds: String, busSpeed: String, appleConflict: String) {
    let statuses = InspectAllI2CKexts()
    let depMap: [(full: String, short: String)] = [
        ("VoodooGPIO", "GPIO"),
        ("VoodooInput", "Input"),
        ("VoodooI2CServices", "I2CSvc")
    ]
    var shortDeps: [String] = []
    for item in depMap {
        if let st = statuses.first(where: { $0.name == item.full && $0.isLoaded }) {
            shortDeps.append("\(item.short) (\(st.version))")
        }
    }
    let depsStr = shortDeps.isEmpty ? NSLocalizedString("nil", comment: "") : shortDeps.joined(separator: " · ")

    let conflicts = statuses.filter { $0.category == "Apple Conflict" && $0.isLoaded }
    let conflictStr = conflicts.isEmpty
        ? NSLocalizedString("Blocked (OK)", comment: "")
        : NSLocalizedString("Active (LpssI2C)", comment: "")

    let nubOut = runCommand("/usr/sbin/ioreg", arguments: ["-c", "VoodooI2CDeviceNub", "-r", "-d", "4"])
    var acpiPath = NSLocalizedString("nil", comment: "")
    var hidIds = NSLocalizedString("nil", comment: "")
    var busSpeed = NSLocalizedString("nil", comment: "")

    var vid = ""
    var pid = ""
    for line in nubOut.components(separatedBy: "\n") {
        var trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("|") {
            trimmed = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        if trimmed.contains("+-o ") && acpiPath == NSLocalizedString("nil", comment: "") {
            if let namePart = trimmed.components(separatedBy: "+-o ").last?.components(separatedBy: "  <").first {
                acpiPath = namePart
            }
        } else if trimmed.contains("\"acpi-path\"") {
            if let val = trimmed.components(separatedBy: "= ").last?.replacingOccurrences(of: "\"", with: "") {
                acpiPath = val
            }
        } else if trimmed.hasPrefix("\"VendorID\" =") && vid.isEmpty {
            vid = trimmed.components(separatedBy: "= ").last ?? ""
        } else if trimmed.hasPrefix("\"ProductID\" =") && pid.isEmpty {
            pid = trimmed.components(separatedBy: "= ").last ?? ""
        } else if (trimmed.hasPrefix("\"sclHz\" =") || trimmed.contains("\"i2c-bus-frequency\"") || trimmed.contains("\"BusSpeed\"")) && busSpeed == NSLocalizedString("nil", comment: "") {
            if let hzStr = trimmed.components(separatedBy: "= ").last, let hz = Int(hzStr), hz > 0 {
                busSpeed = "\(hz / 1000) kHz"
            }
        }
    }

    if !vid.isEmpty || !pid.isEmpty {
        let vidHex = Int(vid).map { String(format: "0x%04X", $0) } ?? vid
        let pidHex = Int(pid).map { String(format: "0x%04X", $0) } ?? pid
        hidIds = "\(vidHex) : \(pidHex)"
    }

    return (deps: depsStr, acpiPath: acpiPath, hidIds: hidIds, busSpeed: busSpeed, appleConflict: conflictStr)
}


// ============================================================================
// HARDWARE & DSDT/ACPI INFO REPORT + NATIVE .IOREG EXPORTER (RexDataStore)
// ============================================================================

func GenerateHardwareAndDSDTInfoReport() -> String {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    var lines: [String] = []

    lines.append("==========================================================")
    lines.append(" GenI2C - HARDWARE, PCI & DSDT/ACPI DIAGNOSTIC INFO")
    lines.append(" Timestamp: \(dateFormatter.string(from: Date()))")
    lines.append("==========================================================")

    lines.append("\n[1] SYSTEM & SMBIOS OVERVIEW")
    lines.append("----------------------------------------------------------")
    let hwOverview = runCommand("/usr/sbin/system_profiler", arguments: ["SPHardwareDataType"], timeoutSeconds: 8.0)
        .trimmingCharacters(in: .whitespacesAndNewlines)
    if !hwOverview.isEmpty {
        lines.append(hwOverview)
    }
    let kernVer = runCommand("/usr/sbin/sysctl", arguments: ["-n", "kern.version"], timeoutSeconds: 3.0)
        .trimmingCharacters(in: .whitespacesAndNewlines)
    if !kernVer.isEmpty {
        lines.append("Kernel: \(kernVer)")
    }
    let bootArgs = GetCurrentBootArgs()
    lines.append("Boot-args: \(bootArgs.isEmpty ? "(none)" : bootArgs)")

    lines.append("\n[2] LOADED ACPI TABLES (DSDT / SSDT IN IOREGISTRY)")
    lines.append("----------------------------------------------------------")
    let acpiTables = FetchLoadedACPITables()
    if acpiTables.isEmpty {
        lines.append("No ACPI Tables exposed in AppleACPIPlatformExpert.")
    } else {
        for item in acpiTables {
            let oemStr = item.oemTableID.isEmpty ? "" : " | OEM TableID: \(item.oemTableID)"
            let paddedName = item.name.padding(toLength: 14, withPad: " ", startingAt: 0)
            lines.append(String(format: "  • %@ (%6d bytes)%@", paddedName, item.data.count, oemStr))
        }
    }

    lines.append("\n[3] PCI I2C / LPSS / INPUT CONTROLLERS (IODeviceTree)")
    lines.append("----------------------------------------------------------")
    let pciTree = runCommand("/usr/sbin/ioreg", arguments: ["-p", "IODeviceTree", "-l", "-w", "0"], timeoutSeconds: 6.0)
    let pciLines = pciTree.components(separatedBy: "\n")
    var idx = 0
    while idx < pciLines.count {
        let l = pciLines[idx]
        if l.contains("+-o ") && (l.contains("I2C") || l.contains("GPI") || l.contains("TPD") || l.contains("ETPD") || l.contains("SYNA") || l.contains("ELAN") || l.contains("ALPS") || l.contains("PCI0")) {
            lines.append(l)
            let subEnd = min(pciLines.count, idx + 18)
            for j in (idx + 1)..<subEnd {
                let sl = pciLines[j]
                if sl.contains("+-o ") { break }
                if sl.contains("\"compatible\"") || sl.contains("\"vendor-id\"") || sl.contains("\"device-id\"") || sl.contains("\"subsystem-vendor-id\"") || sl.contains("\"subsystem-id\"") || sl.contains("\"IOName\"") || sl.contains("\"acpi-path\"") {
                    lines.append(sl)
                }
            }
        }
        idx += 1
    }

    lines.append("\n[4] ACPI PLANE NODES (I2C / GPIO / TRACKPAD / XOSI)")
    lines.append("----------------------------------------------------------")
    let acpiPlane = runCommand("/usr/sbin/ioreg", arguments: ["-p", "IOACPIPlane", "-l", "-w", "0"], timeoutSeconds: 6.0)
    let acpiLines = acpiPlane.components(separatedBy: "\n")
    var aIdx = 0
    while aIdx < acpiLines.count {
        let l = acpiLines[aIdx]
        if l.contains("+-o ") && (l.contains("I2C") || l.contains("GPI") || l.contains("TPD") || l.contains("TPL") || l.contains("ETPD") || l.contains("SYNA") || l.contains("ELAN") || l.contains("ALPS") || l.contains("DLL") || l.contains("PNP0C50")) {
            lines.append(l)
            let subEnd = min(acpiLines.count, aIdx + 22)
            for j in (aIdx + 1)..<subEnd {
                let sl = acpiLines[j]
                if sl.contains("+-o ") { break }
                if sl.contains("\"_STA\"") || sl.contains("\"_HID\"") || sl.contains("\"_CID\"") || sl.contains("\"_UID\"") || sl.contains("\"compatible\"") || sl.contains("\"IOName\"") || sl.contains("\"IOInterruptSpecifiers\"") || sl.contains("\"IOInterruptControllers\"") {
                    lines.append(sl)
                }
            }
        }
        aIdx += 1
    }

    return lines.joined(separator: "\n") + "\n"
}


func FetchLoadedACPITables() -> [(name: String, data: Data, oemTableID: String)] {
    var results: [(name: String, data: Data, oemTableID: String)] = []
    let matching = IOServiceMatching("AppleACPIPlatformExpert")
    let mainPort: mach_port_t
    if #available(macOS 12.0, *) { mainPort = kIOMainPortDefault } else { mainPort = kIOMasterPortDefault }
    let service = IOServiceGetMatchingService(mainPort, matching)
    guard service != 0 else { return results }
    defer { IOObjectRelease(service) }

    guard let cfProp = IORegistryEntryCreateCFProperty(service, "ACPI Tables" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue(),
          let dict = cfProp as? [String: Any] else {
        return results
    }

    for key in dict.keys.sorted() {
        guard let tableData = dict[key] as? Data, !tableData.isEmpty else { continue }
        var oemTableID = ""
        if tableData.count >= 24 {
            let sub = tableData.subdata(in: 16..<24)
            if let s = String(data: sub, encoding: .ascii) {
                oemTableID = s.trimmingCharacters(in: CharacterSet.controlCharacters.union(.whitespaces))
            }
        }
        results.append((name: key, data: tableData, oemTableID: oemTableID))
    }
    return results
}

