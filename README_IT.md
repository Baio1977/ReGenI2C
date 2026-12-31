<div align="center">

# ReGenI2C 1.0.0

**Patcher I2C per Touchpad e Touchscreen su macOS, Toolkit ACPI e Debugger del Kernel di nuova generazione**

🇬🇧 [English README](README.md) · 🇮🇹 **Italiano**

[![Repositories](https://img.shields.io/badge/Repositories-Baio1977-informational?style=for-the-badge&logo=apple&logoColor=white&color=2ea44f)](https://github.com/Baio1977)
[![Telegram](https://img.shields.io/badge/Telegram-Baio1977-informational?style=for-the-badge&logo=telegram&logoColor=white&color=26A5E4)](https://t.me/Baio1977)
[![PayPal](https://img.shields.io/badge/PayPal-Supportami-informational?style=for-the-badge&logo=paypal&logoColor=white&color=00457C)](https://paypal.me/Baio1977)

[![Release](https://img.shields.io/github/v/release/Baio1977/ReGenI2C?label=release&logo=github)](https://github.com/Baio1977/ReGenI2C/releases)
[![Pre-release](https://img.shields.io/github/v/release/Baio1977/ReGenI2C?include_prereleases&label=pre-release&color=orange)](https://github.com/Baio1977/ReGenI2C/releases)
[![CI](https://github.com/Baio1977/ReGenI2C/actions/workflows/main.yml/badge.svg)](https://github.com/Baio1977/ReGenI2C/actions/workflows/main.yml)
![Platform](https://img.shields.io/badge/macOS-Universal-blue?logo=apple)
![Languages](https://img.shields.io/badge/Languages-EN%20%7C%20IT%20%7C%20ES%20%7C%20RU%20%7C%20ZH-success)

---

### Documentazione e Guide Complete
**[🇮🇹 Guida Italiana](docs/GUIDE_IT.md)** · **[English Guide](docs/GUIDE_EN.md)** · **[Guía en Español](docs/GUIDE_ES.md)** · **[Руководство на русском](docs/GUIDE_RU.md)**

</div>

---

<details>
<summary><strong>Panoramica e Storia del Progetto</strong></summary>

<br>

**ReGenI2C 1.0.0** è un'utility nativa per macOS (**macOS 11.0+**, Universal `arm64` + `x86_64`) per la patch ACPI di **VoodooI2C**, il disassemblaggio in blocco di `.aml`, le rinomine binarie per OpenCore e la diagnostica del kernel I2C/USB. Gli strumenti inclusi `iasl` e `maclog` sono binari Intel e richiedono Rosetta su Apple Silicon.

- **v1.0.0 (ReGenI2C) — Telemetria Universale, Salute Sleep/Wake e Sinergia con AlpsHID v2.0.0:**
  - Aggiunto il reporting di `Transport` (`I2C` o `USB`) e `LocationID` per i dispositivi di input HID-over-I2C e HID-over-USB.
  - Aggiunte le **HID Collection** decodificate (`Pointer`, `Mouse`, `Keyboard`, `TouchPad`, `TouchScreen`, `Pen/Stylus`), l'ispezione dei pulsanti **TrackPoint** e lo stato dello **stack VoodooInput** (`Simulator`, `Actuator`, `AppleMT2Driver`).
  - Aggiunto il monitoraggio della **salute Sleep/Wake e Power Management** (catena `CurrentPowerState`, eventi `pmset` del boot corrente tramite `kern.boottime`, log di recupero delle kext dopo il risveglio).
  - Aggiornati i predicati dei log unificati per catturare i subsystem `com.baio1977.AlpsHID`, `com.blankmac.AlpsHID` e `com.alexandred.Voodoo*`.
  - **Rilevamento generico Multi-Bus e Dual-Device I2C HID:** punteggio oggettivo dei dispositivi ACPI (`_HID`, `HID2` attivo, indirizzo `I2cSerialBus` valido diverso da zero) per selezionare i veri controller I2C rispetto agli stub OEM disabilitati su `I2C0..I2C7`, classificazione Touchscreen estesa (`TCS*`, `TSC*`, `TCP*`, `TPHD`) e generazione di SSDT combinati Touchpad + Touchscreen.
  - **Hardening di `I2CM(...)` cross-bus e di `External`:** risoluzione corretta dei percorsi `I2CM` cross-bus OEM (es. Dell G15 5510), dichiarazioni `External` con scope sicuro (`BID`, `GPDI`), decodifica di fallback ISO-Latin-1 dei `.dsl` e compatibilità con le build CI Universal Xcode 16+ / macOS 15+.
- **Linea GenI2C precedente — Modernizzazione macOS 11.0+, Tooltip e Bundle Debug zippato:**
  - Target minimo portato a macOS 11.0 con toolbar `unifiedCompact`, tooltip multilingua, auto-updater e bundle `GenI2C-Debug` in formato zip.
- **Linea GenI2C precedente — Modalità Live BIOS, motore `ACPIRename` e fix Skylake/Moderni:**
  - Export `OC-ACPI-Patch.plist` con un clic, scansione live di `IOACPIPlane`, validazione rigorosa di `DSDT.dsl`, fix di alimentazione LPSS Skylake, supporto `PC00`/`GNUM()` e localizzazioni in 5 lingue (`EN`, `IT`, `ES`, `RU`, `ZH-Hans`).
- **Linea GenI2C precedente (v1.4 - v1.5) — Localizzazione e Hardening del core:**
  - Aggiunta la localizzazione italiana (`it.lproj`), il rilevamento delle CPU di 14ª gen e il controllo delle kext LPSS duplicate.

</details>

<details>
<summary><strong>Tour delle Funzioni e Screenshot</strong></summary>

<br>

### 1. Telemetria I2C e USB Live (`I2C Info`)
<p align="center"><img src="screenshots/I2C_Info/1.png" width="660" alt="I2C Info" /></p>

### 2. Generatore Intelligente di SSDT Hotpatch (`GenSSDT`)
<p align="center">
  <img src="screenshots/GenSSDT/2.png" width="660" alt="GenSSDT 2" /><br><br>
  <img src="screenshots/GenSSDT/4.png" width="660" alt="GenSSDT 4" /><br><br>
  <img src="screenshots/GenSSDT/7.png" width="660" alt="GenSSDT 7" />
</p>

### 3. Disassemblatore ACPI in Blocco (`Disassemble`)
<p align="center">
  <img src="screenshots/Disassemble/8.png" width="660" alt="Disassemble 8" /><br><br>
  <img src="screenshots/Disassemble/11.png" width="660" alt="Disassemble 11" />
</p>

### 4. Diagnosi Automatica dei Problemi (`Diagnosis`)
<p align="center"><img src="screenshots/Diagnosis/13.png" width="660" alt="Diagnosis" /></p>

### 5. Suite Dedicata di Debug del Kernel (`Debug`)
<p align="center"><img src="screenshots/Debug/14.png" width="660" alt="Debug" /></p>

### 6. Info e Link dell'Ecosistema (`About`)
<p align="center"><img src="screenshots/About/15.png" width="660" alt="About" /></p>

</details>

<details>
<summary><strong>Flusso di Debug dell'App e Comandi Terminale Sottostanti</strong></summary>

<br>

### Come eseguire una sessione diagnostica
1. Apri la scheda **Debug** e clicca **Refresh Scan** per generare `~/Desktop/GenI2C-Debug/GenI2C_Kext_Debug.txt`.
2. Per le tracce verbose complete (con `Lilu`, `VoodooI2C`, `VoodooInput` e i satelliti in versione Debug, con `-v -liludbgall` / `-alpshiddbg`), clicca **Deep Kext Debug** per esportare un `.zip` con timestamp contenente `GenI2C_Deep_Kext_Debug.txt` e `GenI2C_Hardware_DSDT_Info.txt`.

### Comandi Terminale eseguiti dall'app
- **1. Kext caricate, versioni e indirizzi kernel:**
  ```bash
  /usr/sbin/kextstat
  ```
- **2. Boot-args e versione del kernel:**
  ```bash
  /usr/sbin/nvram boot-args
  /usr/sbin/sysctl -n machdep.cpu.brand_string kern.version kern.boottime
  ```
- **3. Ispezione di IORegistry, DeviceTree PCI e piano ACPI:**
  ```bash
  /usr/sbin/ioreg -p IOService -l -w 200
  /usr/sbin/ioreg -p IODeviceTree -l -w 180
  /usr/sbin/ioreg -p IOACPIPlane -l -w 180
  ```
- **4. Log unificati del kernel e dei subsystem (`AlpsHID` / `VoodooI2C` / `VoodooInput`):**
  ```bash
  /usr/bin/log show --style compact --info --debug --predicate '(subsystem == "com.baio1977.AlpsHID") OR (subsystem == "com.blankmac.AlpsHID") OR (subsystem BEGINSWITH "com.alexandred.Voodoo") OR ((process == "kernel") AND (eventMessage CONTAINS[c] "VoodooI2C" OR eventMessage CONTAINS[c] "AlpsHID" OR eventMessage CONTAINS[c] "VoodooInput"))' --last boot
  ```
- **5. Kernel ring buffer e cronologia Sleep/Wake (Deep Debug):**
  ```bash
  sudo /sbin/dmesg
  /usr/bin/pmset -g log
  ```

</details>

<details>
<summary><strong>Compatibilità con CPU e Piattaforme ACPI</strong></summary>

<br>

- **6ª gen Skylake (`\\_SB.PCI0`):** converte i pin APIC (`> 0x2F`) in GPIO esadecimali a 4 cifre (`APIC - 0x18`), inietta `USTP`/`SSCN`/`FMCN` e i metodi di alimentazione LPSS Skylake `_PSC`/`_PS0`/`_PS3` quando servono, e genera `SSDT-GPI0` basato su variabili.
- **7ª e 8ª gen Kaby Lake / KBL-R / Coffee Lake (`\\_SB.PCI0`):** mappa i profili di timing KBL-R (`8130U`-`8650U`) e rileva le variabili OEM `GPI0` (`GPEN`, `GPHD`, `SBRG`) senza rinomine `_STA -> XSTA`.
- **8ª e 10ª gen Whiskey Lake / Comet Lake (`\\_SB.PCI0`):** sovrascrive `_CRS` con `OSYS = 0x07DC`, sblocca `GPI0` con `GPHD = Zero` e costruisce patch binarie univoche `_CRS -> XCRS`.
- **11ª - 14ª gen Tiger / Alder / Raptor Lake (`\\_SB.PC00`):** rileva `Device (PC00)`, preserva gli argomenti dell'helper `I2CM(...)`, salta le rinomine `_CRS` ridondanti quando è presente `GNUM()` e supporta un `Return (SBFB)` pulito in modalità Polling.

</details>

<details>
<summary><strong>Disclaimer e Licenza</strong></summary>

<br>

> **QUESTO SOFTWARE *NON* È SUPPORTATO DAL TEAM DI SVILUPPO DI VoodooI2C.**
> Non aprire issue nel repository ufficiale `VoodooI2C` usando log o SSDT generati da questo strumento. Segnala i bug o apri pull request su [Baio1977/ReGenI2C](https://github.com/Baio1977/ReGenI2C).

Rilasciato sotto [Licenza MIT](LICENSE).

</details>

---

## Esperienze degli Utenti

ReGenI2C ha funzionato sul tuo laptop? Raccontaci com'è andata: cosa ha funzionato, cosa no e qualche consiglio per chi ha lo stesso hardware.

**[Condividi la tua esperienza](https://github.com/Baio1977/ReGenI2C/issues/new?template=user-experience.yml)** · **[Leggi le esperienze degli altri utenti](https://github.com/Baio1977/ReGenI2C/issues?q=label%3Auser-experience)**

---

## Crediti e Ringraziamenti

- **Bat.bat** [(@williambj1)](https://github.com/williambj1) — Idea originale e implementazione in **Visual Basic .NET**
- **DogAndPot** [(@DogAndPot)](https://github.com/DogAndPot) — Port originale in **Swift** per macOS
- **宪武** — SSDT di esempio e basi teoriche ACPI
- **[Alexandred](https://github.com/alexandred)** — **VoodooI2C** [(Crediti completi)](https://github.io)
- **Startpenghubingzhou** [(@penghubingzhou)](https://github.com/penghubingzhou) — Supporto teorico e riferimenti DSDT
- **Steve Zheng** [(@stevezhengshiqi)](https://github.com/stevezhengshiqi) — Test e segnalazione bug
- **[corpnewt](https://github.com/corpnewt/ACPIRename)** — logica di generazione delle patch binarie univoche di **ACPIRename**
- **http://patorjk.com** — font ASCII Art `Impossible`

### Maintainer e Contributori del Fork GenI2C (2024–2026)
- **[Baio1977](https://github.com/Baio1977)** — Maintainer del fork, architettura di **ReGenI2C 1.0.0**, integrazione OpenCore `ACPIRename`, sinergia con **AlpsHID**, suite Universal I2C/USB e Kernel Debug Sleep/Wake, rinnovo dell'interfaccia e localizzazioni multilingua (`EN`, `IT`, `ES`, `RU`, `ZH-Hans`)
- **Massimiliano** [(@mbarbierato)](https://github.com/mbarbierato) — Supporto al core e collaborazione
- **Lorys89** [(@Lorys89)](https://github.com/Lorys89) — Sviluppo, test e contributi tecnici

## Origine e Crediti

**ReGenI2C** è un repository nuovo e indipendente che prosegue il progetto **GenI2C**. Si basa sul GenI2C originale di **梁怀宇 (Bat.bat)** e sul successivo fork di **CrisHotpatch** ([CrisHotpatch/GenI2C](https://github.com/CrisHotpatch/GenI2C)), il cui repository originale non è più disponibile. Il progetto è rilasciato con la stessa Licenza MIT e tutti gli avvisi di copyright originali sono conservati in [`LICENSE`](LICENSE). La cronologia dei commit è stata volutamente riavviata da questa release; le liste dei contributori qui sopra indicano chi ha reso possibile il progetto.

## Suite di Test DSDT dei Laptop e Invio del Tuo DSDT

Il repository include un report di benchmark storico su **92 DSDT di laptop** (`69 PASS / 0 FAIL / 23 SKIP`) e i relativi output generati. Il report non è un test hardware automatico: una compilazione riuscita non garantisce che la patch funzioni su una macchina specifica.

<details>
<summary><strong>1. Struttura della cartella di test (<code>Test/</code>)</strong></summary>

* **`Test/DSDT_Test_Suite/`** — 92 DSDT OEM originali di laptop (`.dsl`) che coprono Haswell, Broadwell, Skylake, Kaby Lake/KBL-R, Coffee/Whiskey Lake, Ice/Comet Lake, Tiger Lake e Alder/Raptor Lake (`PCI0` e `PC00`).
* **`Test/I2C_Patched_Results/`** — Output generati `SSDT-*.dsl`, `SSDT-*.aml` compilati e `OC-ACPI-Patch.plist` per ogni sistema testato.
* **`Test/I2C_Patched_Results/04_BENCHMARK_92_DSDT_REPORT.txt`** — Log di validazione completo su tutti i 92 DSDT OEM (`69 PASS / 0 FAIL / 23 SKIP`).
* **`tests/test_acpi_fixtures.py`** — Verifica il report rispetto agli input e output salvati, agli header e ai checksum AML e alle lunghezze delle patch nei plist. Su macOS, imposta `GENI2C_IASL="$PWD/GenI2C/iasl"` per compilare anche i fixture DSL salvati. Questi controlli non rieseguono il generatore né testano l'hardware.

</details>

<details>
<summary><strong>2. Miglioramenti ACPI e macOS validati in questa suite</strong></summary>

* **Abilitazione sicura di `GPI0`:** analizza `GPI0._STA` per attivare solo i veri flag di abilitazione (`GPEN`, `GPHD`, `GPMN`, `GPOE`), senza mai sovrascrivere i registri base MMIO a 32 bit (`SBRG`) o i numeri di pin GPIO (`GPDI`).
* **Modalità Interrupt vs. Polling (`_CRS`):**
  * *Interrupt:* preserva i costrutti OEM dinamici (`I2CM`, `GNUM`/`INUM`, `Create*Field`) fornendo I2C + Interrupt (`GpioInt` / APIC nativo `< 0x2F`) a VoodooI2C.
  * *Polling:* produce descrittori di risorse solo I2C puliti (`Return (SBFB)` / `SBFS` / `I2CM(...)`) senza pin APIC sintetici.
* **Risoluzione dinamica dei tipi `External`:** analizza il `_CRS` attivo finale e i metodi di timing del bus (`SSCN`/`FMCN`) per far corrispondere i tipi di oggetto esatti del DSDT (`FieldUnitObj`, `IntObj`, `BuffObj`, `MethodObj`) ed elimina i blocchi `ResourceTemplate` multilinea vuoti.
* **Precisione delle rinomine binarie OpenCore:** ancora le patch binarie `_CRS`/`_STA` a `MethodOp` (`0x14`) e aggiunge scope `Base` espliciti del dispositivo (`\_SB.PCI0.I2C0.TPD0`) quando più dispositivi condividono lo stesso bytecode.
* **Disambiguazione generica Multi-Bus e Dual-Device:** assegna un punteggio ai blocchi `Device (XXXX)` candidati in base a `_HID`, `HID2` attivo e indirizzo slave reale (`!= 0x0000`) per ignorare gli stub OEM disabilitati su più bus `I2C` e supportare sistemi con controller Touchpad e Touchscreen insieme.
* **Normalizzazione dei percorsi `I2CM(...)` cross-bus:** risolve dinamicamente i percorsi ACPI completi di `I2CM` (`findMethodFullPath`) e allinea i target `BADR`/`SPED` allo scope `I2C` attivo anche quando i DSDT OEM contengono riferimenti cross-bus copiati.
* **Esclusione dei dispositivi non I2C:** ignora in modo pulito trackpad PS/2 (`PS2M`/`PS2K`), SMBus e USB senza generare SSDT inutili.

</details>

<details>
<summary><strong>3. Invia il DSDT del tuo laptop (<code>DSDT.aml</code> / <code>DSDT.dsl</code>)</strong></summary>

Hai il DSDT OEM di un laptop non ancora coperto, o vuoi segnalare un caso limite ACPI? Usa il modulo issue precompilato:

* **[Apri il modulo precompilato per il report DSDT](https://github.com/Baio1977/ReGenI2C/issues/new?template=dsdt-report.yml)** — Inserisci marca/modello del laptop, generazione della CPU e trascina uno `.zip` con il tuo `DSDT.aml` (o `DSDT.dsl`) OEM insieme agli `SSDT-*.dsl` generati e all'`OC-ACPI-Patch.plist`.

</details>
