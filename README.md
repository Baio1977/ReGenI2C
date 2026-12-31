<div align="center">

# ReGenI2C 1.0.0

🇬🇧 **English** · 🇮🇹 **[Leggi il README in italiano](README_IT.md)**

**Next-Generation macOS I2C Touchpad & Touchscreen Patcher, ACPI Toolkit & Kernel Debugger**

[![Repositories](https://img.shields.io/badge/Repositories-Baio1977-informational?style=for-the-badge&logo=apple&logoColor=white&color=2ea44f)](https://github.com/Baio1977)
[![Telegram](https://img.shields.io/badge/Telegram-Baio1977-informational?style=for-the-badge&logo=telegram&logoColor=white&color=26A5E4)](https://t.me/Baio1977)
[![PayPal](https://img.shields.io/badge/PayPal-Supportami-informational?style=for-the-badge&logo=paypal&logoColor=white&color=00457C)](https://paypal.me/Baio1977)

[![Release](https://img.shields.io/github/v/release/Baio1977/ReGenI2C?label=release&logo=github)](https://github.com/Baio1977/ReGenI2C/releases)
[![Pre-release](https://img.shields.io/github/v/release/Baio1977/ReGenI2C?include_prereleases&label=pre-release&color=orange)](https://github.com/Baio1977/ReGenI2C/releases)
[![CI](https://github.com/Baio1977/ReGenI2C/actions/workflows/main.yml/badge.svg)](https://github.com/Baio1977/ReGenI2C/actions/workflows/main.yml)
![Platform](https://img.shields.io/badge/macOS-Universal-blue?logo=apple)
![Languages](https://img.shields.io/badge/Languages-EN%20%7C%20IT%20%7C%20ES%20%7C%20RU%20%7C%20ZH-success)

---

### Complete Documentation & User Guides
**[English Guide](docs/GUIDE_EN.md)** · **[Guida Italiana](docs/GUIDE_IT.md)** · **[Guía en Español](docs/GUIDE_ES.md)** · **[Руководство на русском](docs/GUIDE_RU.md)**

</div>

---

<details>
<summary><strong>Overview & Project History</strong></summary>

<br>

**ReGenI2C 1.0.0** is a native macOS utility (**macOS 11.0+**, Universal `arm64` + `x86_64`) for **VoodooI2C** ACPI patching, `.aml` batch disassembly, OpenCore binary renames, and universal I2C/USB kernel diagnostics. The bundled `iasl` and `maclog` tools are Intel binaries and require Rosetta on Apple Silicon.

- **v1.0.0 (ReGenI2C) — Universal Telemetry, Sleep/Wake Health & AlpsHID v2.0.0 Synergy:**
  - Added `Transport` (`I2C` vs `USB`) and `LocationID` reporting for HID-over-I2C and HID-over-USB input devices.
  - Added decoded **HID Collections** (`Pointer`, `Mouse`, `Keyboard`, `TouchPad`, `TouchScreen`, `Pen/Stylus`), **TrackPoint** button inspection, and **VoodooInput Stack** status (`Simulator`, `Actuator`, `AppleMT2Driver`).
  - Added **Sleep/Wake & Power Management Health** tracking (`CurrentPowerState` chain, current-boot `pmset` events via `kern.boottime`, and post-wake kext recovery logs).
  - Updated unified log predicates to capture `com.baio1977.AlpsHID`, `com.blankmac.AlpsHID`, and `com.alexandred.Voodoo*` subsystems.
  - **Generic Multi-Bus & Dual-Device I2C HID Detection:** Added objective ACPI device scoring (`_HID`, active `HID2`, valid non-zero `I2cSerialBus` address) to automatically select genuine I2C controllers over disabled OEM stubs across `I2C0..I2C7`, expanded Touchscreen classification (`TCS*`, `TSC*`, `TCP*`, `TPHD`), and added companion Touchpad + Touchscreen SSDT generation.
  - **Cross-Bus `I2CM(...)` & `External` Compilation Hardening:** Fixed OEM cross-bus `I2CM` path resolution (e.g., Dell G15 5510), scope-safe `External` symbol declarations (`BID`, `GPDI`), ISO-Latin-1 `.dsl` fallback decoding, and Xcode 16+ / macOS 15+ Universal CI build compatibility.
- **Earlier GenI2C lineage — macOS 11.0+ Modernization, Tooltips & Zipped Debug Bundle:**
  - Raised minimum deployment target to macOS 11.0 with `unifiedCompact` toolbar, multi-language hover tooltips, auto-updater, and zipped `GenI2C-Debug` bundles.
- **Earlier GenI2C lineage — Live BIOS Mode, `ACPIRename` Engine & Skylake/Modern Fixes:**
  - Added one-click `OC-ACPI-Patch.plist` export, Live `IOACPIPlane` scanning, strict `DSDT.dsl` validation, Skylake LPSS power fixes, `PC00`/`GNUM()` support, and 5-language localizations (`EN`, `IT`, `ES`, `RU`, `ZH-Hans`).
- **Earlier GenI2C lineage (v1.4 - v1.5) — Localization & Core Hardening:**
  - Added Italian localization (`it.lproj`), 14th Gen CPU detection, and duplicate LPSS kext checks.

</details>

<details>
<summary><strong>Feature Tour & Screenshots</strong></summary>

<br>

### 1. Live I2C & USB Telemetry (`I2C Info`)
<p align="center"><img src="screenshots/I2C_Info/1.png" width="660" alt="I2C Info" /></p>

### 2. Smart SSDT Hotpatch Generator (`GenSSDT`)
<p align="center">
  <img src="screenshots/GenSSDT/2.png" width="660" alt="GenSSDT 2" /><br><br>
  <img src="screenshots/GenSSDT/4.png" width="660" alt="GenSSDT 4" /><br><br>
  <img src="screenshots/GenSSDT/7.png" width="660" alt="GenSSDT 7" />
</p>

### 3. Batch ACPI Disassembler (`Disassemble`)
<p align="center">
  <img src="screenshots/Disassemble/8.png" width="660" alt="Disassemble 8" /><br><br>
  <img src="screenshots/Disassemble/11.png" width="660" alt="Disassemble 11" />
</p>

### 4. Automated Problem Diagnosis (`Diagnosis`)
<p align="center"><img src="screenshots/Diagnosis/13.png" width="660" alt="Diagnosis" /></p>

### 5. Dedicated Kernel Debug Suite (`Debug`)
<p align="center"><img src="screenshots/Debug/14.png" width="660" alt="Debug" /></p>

### 6. About & Ecosystem Links (`About`)
<p align="center"><img src="screenshots/About/15.png" width="660" alt="About" /></p>

</details>

<details>
<summary><strong>App Debug Workflow & Underlying Terminal Commands</strong></summary>

<br>

### How to Run a Diagnostic Session in GenI2C
1. Open the **Debug** tab in **GenI2C** and click **Refresh Scan** to generate `~/Desktop/GenI2C-Debug/GenI2C_Kext_Debug.txt`.
2. For full verbose traces (using `Lilu`, `VoodooI2C`, `VoodooInput`, and satellite Debug builds with `-v -liludbgall` / `-alpshiddbg`), click **Deep Kext Debug** to export a timestamped `.zip` bundle containing `GenI2C_Deep_Kext_Debug.txt` and `GenI2C_Hardware_DSDT_Info.txt`.

### Terminal Commands Executed Under the Hood by GenI2C
- **1. Loaded Kexts, Versions & Kernel Addresses:**
  ```bash
  /usr/sbin/kextstat
  ```
- **2. Boot Arguments & Kernel Version:**
  ```bash
  /usr/sbin/nvram boot-args
  /usr/sbin/sysctl -n machdep.cpu.brand_string kern.version kern.boottime
  ```
- **3. IORegistry Service, PCI DeviceTree & ACPI Plane Inspection:**
  ```bash
  /usr/sbin/ioreg -p IOService -l -w 200
  /usr/sbin/ioreg -p IODeviceTree -l -w 180
  /usr/sbin/ioreg -p IOACPIPlane -l -w 180
  ```
- **4. Unified Kernel & Subsystem Logs (`AlpsHID` / `VoodooI2C` / `VoodooInput`):**
  ```bash
  /usr/bin/log show --style compact --info --debug --predicate '(subsystem == "com.baio1977.AlpsHID") OR (subsystem == "com.blankmac.AlpsHID") OR (subsystem BEGINSWITH "com.alexandred.Voodoo") OR ((process == "kernel") AND (eventMessage CONTAINS[c] "VoodooI2C" OR eventMessage CONTAINS[c] "AlpsHID" OR eventMessage CONTAINS[c] "VoodooInput"))' --last boot
  ```
- **5. Kernel Ring Buffer & Sleep/Wake History (Deep Debug):**
  ```bash
  sudo /sbin/dmesg
  /usr/bin/pmset -g log
  ```

</details>

<details>
<summary><strong>CPU & ACPI Platform Compatibility</strong></summary>

<br>

- **6th Gen Skylake (`\\_SB.PCI0`):** Converts APIC pins (`> 0x2F`) to 4-digit GPIO hex (`APIC - 0x18`), injects `USTP`/`SSCN`/`FMCN` and Skylake LPSS `_PSC`/`_PS0`/`_PS3` power methods when needed, and generates variable-based `SSDT-GPI0`.
- **7th & 8th Gen Kaby Lake / KBL-R / Coffee Lake (`\\_SB.PCI0`):** Maps KBL-R (`8130U`-`8650U`) timing profiles and detects OEM `GPI0` variables (`GPEN`, `GPHD`, `SBRG`) without `_STA -> XSTA` renames.
- **8th & 10th Gen Whiskey Lake / Comet Lake (`\\_SB.PCI0`):** Overrides `_CRS` with `OSYS = 0x07DC`, unlocks `GPI0` via `GPHD = Zero`, and builds unique `_CRS -> XCRS` binary patches.
- **11th - 14th Gen Tiger / Alder / Raptor Lake (`\\_SB.PC00`):** Detects `Device (PC00)`, preserves `I2CM(...)` helper arguments, skips redundant `_CRS` renames when `GNUM()` is present, and supports clean `Return (SBFB)` in Polling mode.

</details>

<details>
<summary><strong>Disclaimer & License</strong></summary>

<br>

> **THIS SOFTWARE IS *NOT* SUPPORTED BY THE VoodooI2C DEVELOPER TEAM.**
> Do not open issues on the official `VoodooI2C` repository using logs or SSDTs generated by this tool. Report bugs or open pull requests on [Baio1977/ReGenI2C](https://github.com/Baio1977/ReGenI2C).

Released under the [MIT License](/LICENSE).

</details>

---

## User Experiences

Did ReGenI2C work on your laptop? Tell us how it went — what worked, what didn't, and any tips for others with the same hardware.

**[Share your experience](https://github.com/Baio1977/ReGenI2C/issues/new?template=user-experience.yml)** · **[Read other users' experiences](https://github.com/Baio1977/ReGenI2C/issues?q=label%3Auser-experience)**

---

## Credits & Acknowledgments

- **Bat.bat** [(@williambj1)](https://github.com/williambj1) — Original idea and **Visual Basic .NET** implementation
- **DogAndPot** [(@DogAndPot)](https://github.com/DogAndPot) — Original **Swift** macOS port
- **宪武** — Sample SSDTs and ACPI theoretical foundation
- **[Alexandred](https://github.com/alexandred)** — **VoodooI2C** [(Full Credits)](https://github.io)
- **Startpenghubingzhou** [(@penghubingzhou)](https://github.com/penghubingzhou) — Theoretical support and DSDT references
- **Steve Zheng** [(@stevezhengshiqi)](https://github.com/stevezhengshiqi) — Testing and bug reporting
- **[corpnewt](https://github.com/corpnewt/ACPIRename)** — **ACPIRename** unique binary patch generation logic
- **http://patorjk.com** — ASCII Art font `Impossible`

### GenI2C Fork Maintainers & Contributors (2024–2026)
- **[Baio1977](https://github.com/Baio1977)** — Fork maintainer, **ReGenI2C 1.0.0** architecture, OpenCore `ACPIRename` integration, **AlpsHID** synergy, Universal I2C/USB & Sleep/Wake Kernel Debug suite, UI overhaul, and multi-language localizations (`EN`, `IT`, `ES`, `RU`, `ZH-Hans`)
- **Massimiliano** [(@mbarbierato)](https://github.com/mbarbierato) — Core support and collaboration
- **Lorys89** [(@Lorys89)](https://github.com/Lorys89) — Development, testing, and technical contributions

## Origin & Credits

**ReGenI2C** is a fresh, independent repository continuing the **GenI2C** project. It is based on the original GenI2C by **梁怀宇 (Bat.bat)** and on the later fork by **CrisHotpatch** ([CrisHotpatch/GenI2C](https://github.com/CrisHotpatch/GenI2C)), whose original repository is no longer available. The project is released under the same MIT License, and all original copyright notices are preserved in [`LICENSE`](LICENSE). The commit history was intentionally restarted from this release; see the contributor lists above for everyone who made the project possible.

## Laptop DSDT Test Suite & Submit Your DSDT

The repository includes a historical benchmark report for **92 laptop DSDTs** (`69 PASS / 0 FAIL / 23 SKIP`) and its generated outputs. This report is not an automated hardware test; successful compilation does not guarantee that a patch works on a particular machine.

<details>
<summary><strong>1. Test Suite Folder Structure (<code>Test/</code>)</strong></summary>

* **`Test/DSDT_Test_Suite/`** — 92 original OEM laptop DSDTs (`.dsl`) spanning Haswell, Broadwell, Skylake, Kaby Lake/KBL-R, Coffee/Whiskey Lake, Ice/Comet Lake, Tiger Lake, and Alder/Raptor Lake (`PCI0` & `PC00`).
* **`Test/I2C_Patched_Results/`** — Generated `SSDT-*.dsl`, compiled `SSDT-*.aml`, and `OC-ACPI-Patch.plist` outputs for each tested system.
* **`Test/I2C_Patched_Results/04_BENCHMARK_92_DSDT_REPORT.txt`** — Complete validation log across all 92 OEM DSDTs (`69 PASS / 0 FAIL / 23 SKIP`).
* **`tests/test_acpi_fixtures.py`** — Checks the report against the saved inputs and outputs, AML headers and checksums, and plist patch lengths. On macOS, set `GENI2C_IASL="$PWD/GenI2C/iasl"` to compile the saved DSL fixtures too. These checks do not rerun the generator or test hardware.

</details>

<details>
<summary><strong>2. ACPI &amp; macOS Compatibility Improvements Validated in This Suite</strong></summary>

* **`GPI0` Safe Enablement:** Parses `GPI0._STA` to toggle only genuine enable flags (`GPEN`, `GPHD`, `GPMN`, `GPOE`), never overwriting 32-bit MMIO base registers (`SBRG`) or GPIO pin numbers (`GPDI`).
* **Interrupt vs. Polling Mode (`_CRS`):**
  * *Interrupt Mode:* Preserves dynamic OEM constructs (`I2CM`, `GNUM`/`INUM`, `Create*Field`) while delivering I2C + Interrupt (`GpioInt` / native APIC `< 0x2F`) for VoodooI2C.
  * *Polling Mode:* Outputs clean I2C-only resource descriptors (`Return (SBFB)` / `SBFS` / `I2CM(...)`) without synthetic APIC pins.
* **Dynamic `External` Type Resolution:** Scans the final active `_CRS` and bus timing methods (`SSCN`/`FMCN`) to match exact DSDT object types (`FieldUnitObj` vs. `IntObj` vs. `BuffObj` vs. `MethodObj`) and strips empty multiline `ResourceTemplate` blocks.
* **OpenCore Binary Rename Precision:** Anchors `_CRS`/`_STA` binary patches strictly to `MethodOp` (`0x14`) and attaches explicit device `Base` scopes (`\_SB.PCI0.I2C0.TPD0`) whenever multiple devices share identical bytecode.
* **Generic Multi-Bus & Dual-Device Disambiguation:** Scores candidate `Device (XXXX)` blocks by `_HID`, active `HID2`, and real slave address (`!= 0x0000`) to ignore disabled OEM stubs across multiple `I2C` buses and support systems with both Touchpad and Touchscreen controllers.
* **Cross-Bus `I2CM(...)` Path Normalization:** Dynamically resolves `I2CM` full ACPI paths (`findMethodFullPath`) and aligns `BADR`/`SPED` targets to the active `I2C` scope even when OEM DSDTs contain cross-bus copy-paste references.
* **Non-I2C Device Exclusion:** Cleanly ignores PS/2 (`PS2M`/`PS2K`), SMBus, and USB trackpads without generating unnecessary SSDTs.

</details>

<details>
<summary><strong>3. Submit Your Laptop DSDT (<code>DSDT.aml</code> / <code>DSDT.dsl</code>)</strong></summary>

Have an OEM laptop DSDT not covered yet or want to report an ACPI edge case? Use the pre-filled issue form:

* **[Open Pre-Filled Laptop DSDT Report](https://github.com/Baio1977/ReGenI2C/issues/new?template=dsdt-report.yml)** — Enter your laptop brand/model, CPU generation, and drag-and-drop a `.zip` containing your OEM `DSDT.aml` (or `DSDT.dsl`) along with the generated `SSDT-*.dsl` and `OC-ACPI-Patch.plist`.

</details>
