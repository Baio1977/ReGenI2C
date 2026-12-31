# Changelog

All notable changes to **ReGenI2C** are documented here.
Versioning: official releases (`1.0.0`, `1.1.0`, …) are preceded by pre-releases (`1.0.1`, `1.0.2`, …).

> **Origin:** ReGenI2C continues the **GenI2C** project, started from the original
> [GenI2C by Bat.bat (梁怀宇)](https://github.com/CrisHotpatch/GenI2C) (MIT License) and its fork by CrisHotpatch.
> Version numbering was restarted at 1.0.0 in this repository. See [Origin & Credits](README.md#origin--credits).

## [Unreleased] — 1.0.1 (pre-release)
- Development started; pre-releases are published automatically as `pre-<version>`.

## [1.0.0] — 2026-12-31 — First ReGenI2C release
Fresh independent repository, history restarted, based on the latest GenI2C lineage.

### Added
- Universal telemetry: `Transport` (I2C/USB), `LocationID`, decoded HID Collections, TrackPoint buttons, VoodooInput stack status.
- Sleep/Wake & Power Management health tracking (`CurrentPowerState`, `pmset`, post-wake kext recovery).
- Unified log predicates for `com.baio1977.AlpsHID`, `com.blankmac.AlpsHID`, `com.alexandred.Voodoo*`.
- Generic multi-bus (`I2C0..I2C7`) and dual-device (Touchpad + Touchscreen) detection with companion SSDT generation.
- Italian README ([`README_IT.md`](README_IT.md)) and guides in EN/IT/ES/RU (`docs/`).
- Python fixture tests (`tests/`) validating the 92-DSDT benchmark report.
- CI: universal Debug/Release build, DMG/ZIP packaging, automatic pre-releases.

### Fixed
- Cross-bus `I2CM(...)` path resolution (e.g. Dell G15 5510), scope-safe `External` declarations (`BID`, `GPDI`), ISO-Latin-1 `.dsl` fallback decoding.
- Xcode 16+ / macOS 15+ universal build compatibility.
- Benchmark report renamed to `04_BENCHMARK_92_DSDT_REPORT.txt` (92 DSDTs: 69 PASS / 0 FAIL / 23 SKIP); version references aligned.

### Changed
- Update checker now points to `Baio1977/ReGenI2C` releases.

## Earlier GenI2C lineage (before ReGenI2C)
Summary of the history inherited from the original project, kept for reference (tags `V1.3.2`–`V2.0.0` of the old repository):
- **V2.0.0** — AlpsHID synergy, universal I2C/USB telemetry, kernel debug suite.
- **V1.5** — Live BIOS mode, `ACPIRename` engine, one-click `OC-ACPI-Patch.plist`, Skylake LPSS fixes, `PC00`/`GNUM()` support, 5-language localization.
- **V1.4** — Italian localization, 14th Gen CPU detection, duplicate LPSS kext check.
- **V1.3.x** — macOS 11.0+ modernization, tooltips, auto-updater, zipped debug bundle.
- **Original** — Visual Basic .NET tool by Bat.bat, later ported to Swift/macOS by DogAndPot.

[Unreleased]: https://github.com/Baio1977/ReGenI2C/compare/V1.0.0...dev
[1.0.0]: https://github.com/Baio1977/ReGenI2C/releases/tag/V1.0.0
