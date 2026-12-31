# ReGenI2C 1.0.0 — Guida Completa all'Uso

> **Lingue:** [English](GUIDE_EN.md) · **Italiano** · [Español](GUIDE_ES.md) · [Русский](GUIDE_RU.md) · [← Torna al README](../README.md)

## 1. Panoramica
**ReGenI2C 1.0.0** è un'utility nativa macOS per configurare, diagnosticare e fare debug di trackpad e touchscreen I2C basati su **VoodooI2C** con **OpenCore** e **Clover**. Su Apple Silicon gli strumenti inclusi `iasl` e `maclog` richiedono Rosetta.

## 2. Scheda 1 — Info I2C (Telemetria Live)
Interroga `sysctl`, `kextstat` e `IORegistry` in tempo reale:
- **Modello CPU** e generazione
- **Stato e Versione VoodooI2C**
- **Satelliti**: rileva `VoodooI2CHID`, **`AlpsHID`**, `VoodooI2CELAN`, `VoodooI2CSynaptics`, `VoodooI2CFTE`, `VoodooI2CAtmelMXT`, `VoodooI2CUPDDEngine`, `VoodooI2CGoodix`
- **Dipendenze**: `VoodooGPIO`, `VoodooInput`, `VoodooI2CServices`
- **Dispositivo, IOName & Percorso ACPI** (`TPD0`/`TPD1`, `DLL07A6`, ecc.)
- **HID VID/PID**, **Modalità & Pin (GPIO/APIC)**, **Velocità Bus (`kHz`)** e **Stato Blocco `AppleIntelLpssI2C`**

## 3. Scheda 2 — GenSSDT (Generazione Patch SSDT & OpenCore)
- **Regola Rigorosa Solo `DSDT.dsl`:** Accetta **solo file decompilati `.dsl`** contenenti una tabella **`DSDT`** (`DefinitionBlock (..., "DSDT", ...)`). File `.aml` e altre tabelle ACPI (`SSDT`, `FACP`, `APIC`, ecc.) vengono rifiutati per evitare interferenze. *(Converti prima i file `.aml` nella scheda **Disassembla**).*
- **Genera patch per questo PC (Modalità Live):** Estrae il `DSDT` dal BIOS live, scansiona `IOACPIPlane` (`I2C0`–`I2C7`), rileva la generazione CPU Intel (`6th`–`14th Gen`, incluso `Kaby Lake-R` e `PC00`) e genera `SSDT-*.aml`, `SSDT-GPI0.aml`, `SSDT-I2Cx-SPED.aml` e `OC-ACPI-Patch.plist` in `~/Desktop/GenI2C-Interrupt/`.

## 4. Scheda 3 — Disassembla (Decompilazione Batch `.aml` → `.dsl`)
Logica inversa rispetto a `GenSSDT`: accetta **tutte le tabelle ACPI `.aml`** (cartella intera o selezione multipla di file `.aml`) e le decompila in `.dsl` tramite `iasl`.

## 5. Scheda 4 — Diagnosi (Controllo Automatico 5 Punti)
Verifica supporto generazione CPU, blocco di `AppleIntelLpssI2C.kext` e `AppleIntelLpssI2CController.kext`, caricamento `VoodooI2C`, simulatore Magic Trackpad 2 (`VoodooInput`) e analisi dei log di avvio.

## 6. Scheda 5 — Debug (Come Eseguire una Sessione di Debug Kernel Seria)
1. **Installa `Lilu` Debug e Kext `DEBUG`:** Scarica le versioni **`DEBUG`** dal menu **Scarica Kext** nella scheda **Debug**:
   - **[Lilu.kext](https://github.com/acidanthera/Lilu/releases)** *(obbligatoria affinché i plugin Lilu/VoodooInput emettano messaggi `DBGLOG`)*
   - **[VoodooI2C.kext](https://github.com/VoodooI2C/VoodooI2C/releases)** e il satellite attivo (es. **[AlpsHID Debug](https://github.com/Baio1977/AlpsHID/releases)** o `VoodooI2CHID.kext` Debug)
   - **[VoodooInput.kext](https://github.com/acidanthera/VoodooInput/releases)** *(inseriscila in `VoodooI2C.kext/Contents/PlugIns/` con **una sola** copia attiva in `config.plist`)*
2. **Configura `boot-args` e Blocca Apple LPSS (`config.plist`):**
   - In `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args`, aggiungi: `-v -liludbgall keepsyms=1 debug=0x100`
   - In `Kernel -> Block`, blocca `com.apple.driver.AppleIntelLpssI2C` e `com.apple.driver.AppleIntelLpssI2CController` (`Strategy = Exclude`, `Enabled = True`), poi **riavvia** (reset NVRAM se necessario).
3. **Genera Attività HID Reale Prima della Scansione:** Usa fisicamente il trackpad/touchscreen per **10–15 secondi** (movimento lento a 1 dito, tap, click fisico, scroll a 2 dita, pinch, gesture a 3/4 dita) così il kernel registra pacchetti HID reali.
4. **Acquisisci i Report (`~/Desktop/GenI2C-Debug/`):**
   - **Aggiorna Scansione**: salva `kextstat`, riepilogo `IORegistry`, diagnosi automatica e log di avvio in `GenI2C_Kext_Debug.txt`.
   - **Debug Approfondito**: cattura i log kernel dettagliati (`senderImagePath` & `eventMessage` per `AlpsHID`, `VoodooInput`, `VoodooI2C`, `VoodooGPIO`) e l'intero stack multitouch `IORegistry` in `GenI2C_Deep_Kext_Debug.txt`.

## 7. Scheda 6 — Info & Ecosistema
- **[GenI2C (Baio1977)](https://github.com/Baio1977/ReGenI2C)** · **[AlpsHID (Baio1977)](https://github.com/Baio1977/AlpsHID)** · **[VoodooPS2](https://github.com/acidanthera/VoodooPS2)** · **[VoodooInput](https://github.com/acidanthera/VoodooInput)** · **[VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)** · **[IORegistryExplorer](https://github.com/khronokernel/IORegistryClone)** · **[OCAT](https://github.com/ic005k/OCAuxiliaryTools)** · **[OCLittleTranslated](https://github.com/5T33Z0/OC-Little-Translated)**
