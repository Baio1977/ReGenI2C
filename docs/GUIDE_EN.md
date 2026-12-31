# ReGenI2C 1.0.0 — Complete User Guide

> **Languages:** **English** · [Italiano](GUIDE_IT.md) · [Español](GUIDE_ES.md) · [Русский](GUIDE_RU.md) · [← Back to README](../README.md)

## 1. Overview
**ReGenI2C 1.0.0** is a native macOS utility to configure, diagnose, and debug I2C trackpads and touchscreens powered by **VoodooI2C** on **OpenCore** and **Clover**. The bundled `iasl` and `maclog` tools require Rosetta on Apple Silicon.

## 2. Tab 1 — I2C Info (Live Telemetry)
Queries `sysctl`, `kextstat`, and `IORegistry` in real time:
- **CPU Model** & generation
- **VoodooI2C** status & version
- **Satellites**: detects `VoodooI2CHID`, **`AlpsHID`**, `VoodooI2CELAN`, `VoodooI2CSynaptics`, `VoodooI2CFTE`, `VoodooI2CAtmelMXT`, `VoodooI2CUPDDEngine`, `VoodooI2CGoodix`
- **Dependencies**: `VoodooGPIO`, `VoodooInput`, `VoodooI2CServices`
- **Device, IOName & ACPI Path** (`TPD0`/`TPD1`, `DLL07A6`, etc.)
- **HID VID/PID**, **Mode & Pin (GPIO/APIC)**, **Bus Speed (`kHz`)**, and **`AppleIntelLpssI2C` Block Status**

## 3. Tab 2 — GenSSDT (SSDT Hotpatch & OpenCore Generator)
- **Strict `DSDT.dsl` Input Policy:** Only valid decompiled **`DSDT.dsl`** files (`DefinitionBlock (..., "DSDT", ...)`) are accepted; binary `.aml` files and non-DSDT tables (`SSDT`, `FACP`, `APIC`, etc.) are rejected so unrelated tables never interfere with touchpad detection. *(Convert `.aml` tables first in the **Disassemble** tab).*
- **Generate patches for this computer (Live Mode):** Extracts live BIOS ACPI tables, scans `IOACPIPlane` (`I2C0`–`I2C7`), detects Intel CPU generation (`6th`–`14th Gen`, including `Kaby Lake-R` and `PC00`), and generates compiled `SSDT-*.aml`, `SSDT-GPI0.aml`, `SSDT-I2Cx-SPED.aml`, and `OC-ACPI-Patch.plist` in `~/Desktop/GenI2C-Interrupt/`.

## 4. Tab 3 — Disassemble (Batch `.aml` → `.dsl` Decompiler)
Inverse rule of `GenSSDT`: accepts **all `.aml` ACPI tables** (an entire ACPI folder or multiple selected `.aml` files) and decompiles them into clean `.dsl` files using bundled `iasl`.

## 5. Tab 4 — Diagnosis (Automated 5-Point Health Check)
Verifies CPU platform support, `AppleIntelLpssI2C.kext` and `AppleIntelLpssI2CController.kext` blocking status, `VoodooI2C` loading, Magic Trackpad 2 simulator (`VoodooInput`), and analyzes boot logs.

## 6. Tab 5 — Debug (How to Perform a Proper Kernel Debug Session)
1. **Install `Lilu` Debug & `DEBUG` Kexts:** Download **`DEBUG`** builds from the **Download Kexts** menu in the **Debug** tab:
   - **[Lilu.kext](https://github.com/acidanthera/Lilu/releases)** *(required so Lilu/VoodooInput plugins emit `DBGLOG` messages)*
   - **[VoodooI2C.kext](https://github.com/VoodooI2C/VoodooI2C/releases)** & active satellite (e.g. **[AlpsHID Debug](https://github.com/Baio1977/AlpsHID/releases)** or `VoodooI2CHID.kext` Debug)
   - **[VoodooInput.kext](https://github.com/acidanthera/VoodooInput/releases)** *(place inside `VoodooI2C.kext/Contents/PlugIns/` and ensure only **one** `VoodooInput` is enabled in `config.plist`)*
2. **Set `boot-args` & Block Apple LPSS (`config.plist`):**
   - In `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args`, add: `-v -liludbgall keepsyms=1 debug=0x100`
   - In `Kernel -> Block`, exclude `com.apple.driver.AppleIntelLpssI2C` and `com.apple.driver.AppleIntelLpssI2CController` (`Strategy = Exclude`, `Enabled = True`), then **reboot** (reset NVRAM if needed).
3. **Generate Real HID Activity Before Scanning:** Physically use the trackpad/touchscreen for **10–15 seconds** (1-finger slow move, tap, physical click, 2-finger scroll, pinch, 3/4-finger gestures) so the kernel records live HID packets.
4. **Capture Reports (`~/Desktop/GenI2C-Debug/`):**
   - **Refresh Scan**: saves `kextstat`, `IORegistry` summary, automated diagnosis, and boot logs to `GenI2C_Kext_Debug.txt`.
   - **Deep Kext Debug**: captures kernel debug logs (`senderImagePath` & `eventMessage` for `AlpsHID`, `VoodooInput`, `VoodooI2C`, `VoodooGPIO`) and full multitouch `IORegistry` stack to `GenI2C_Deep_Kext_Debug.txt`.

## 7. Tab 6 — About & Ecosystem Links
- **[GenI2C (Baio1977)](https://github.com/Baio1977/ReGenI2C)** · **[AlpsHID (Baio1977)](https://github.com/Baio1977/AlpsHID)** · **[VoodooPS2](https://github.com/acidanthera/VoodooPS2)** · **[VoodooInput](https://github.com/acidanthera/VoodooInput)** · **[VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)** · **[IORegistryExplorer](https://github.com/khronokernel/IORegistryClone)** · **[OCAT](https://github.com/ic005k/OCAuxiliaryTools)** · **[OCLittleTranslated](https://github.com/5T33Z0/OC-Little-Translated)**
