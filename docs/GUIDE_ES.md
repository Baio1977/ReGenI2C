# ReGenI2C 1.0.0 — Guía Completa de Uso

> **Idiomas:** [English](GUIDE_EN.md) · [Italiano](GUIDE_IT.md) · **Español** · [Русский](GUIDE_RU.md) · [← Volver al README](../README.md)

## 1. Descripción General
**ReGenI2C 1.0.0** es una utilidad nativa para macOS para configurar, diagnosticar y depurar trackpads y pantallas táctiles I2C con **VoodooI2C** en **OpenCore** y **Clover**. Las herramientas incluidas `iasl` y `maclog` requieren Rosetta en Apple Silicon.

## 2. Pestaña 1 — Info I2C (Telemetría en Vivo)
Consulta `sysctl`, `kextstat` e `IORegistry` en tiempo real:
- **Modelo CPU**, **Estado y Versión VoodooI2C**, **Satélites** (`VoodooI2CHID`, **`AlpsHID`**, `VoodooI2CELAN`, `VoodooI2CSynaptics`, `VoodooI2CFTE`, `VoodooI2CAtmelMXT`, `VoodooI2CUPDDEngine`, `VoodooI2CGoodix`), **Dependencias** (`VoodooGPIO`, `VoodooInput`, `VoodooI2CServices`), **Ruta ACPI**, **HID VID/PID**, **Velocidad Bus (`kHz`)** y **Bloqueo `AppleIntelLpssI2C`**.

## 3. Pestaña 2 — GenSSDT (Generador de Parches SSDT y OpenCore)
- **Política Estricta Solo `DSDT.dsl`:** Acepta **únicamente archivos `.dsl`** con una tabla **`DSDT`** válida; archivos `.aml` y otras tablas ACPI (`SSDT`, `FACP`, `APIC`) son rechazados. *(Convierte primero `.aml` en **Desensamblar**).*
- **Modo Live:** Extrae el `DSDT` desde la BIOS, escanea `IOACPIPlane` y genera `SSDT-*.aml`, `SSDT-GPI0.aml`, `SSDT-I2Cx-SPED.aml` y `OC-ACPI-Patch.plist` en `~/Desktop/GenI2C-Interrupt/`.

## 4. Pestaña 3 — Desensamblar (`.aml` → `.dsl`)
Regla inversa a `GenSSDT`: acepta **todas las tablas ACPI `.aml`** (carpeta completa o selección múltiple) y las decompila en `.dsl` mediante `iasl`.

## 5. Pestaña 4 — Diagnóstico (5 Puntos)
Verifica soporte CPU, bloqueo de `AppleIntelLpssI2C` / `AppleIntelLpssI2CController`, carga de `VoodooI2C`, motor MT2 (`VoodooInput`) y registros de arranque.

## 6. Pestaña 5 — Depuración (Sesión de Depuración Kernel)
1. **Instala `Lilu` Debug y Kexts `DEBUG`:** Descarga **`DEBUG`** desde **Descargar Kexts**: **[Lilu.kext](https://github.com/acidanthera/Lilu/releases)**, **[VoodooI2C.kext](https://github.com/VoodooI2C/VoodooI2C/releases)**, satélite activo (ej. **[AlpsHID Debug](https://github.com/Baio1977/AlpsHID/releases)**) y **[VoodooInput.kext](https://github.com/acidanthera/VoodooInput/releases)** (dentro de `VoodooI2C.kext/Contents/PlugIns/`).
2. **`boot-args` y Bloqueo LPSS (`config.plist`):** Añade `-v -liludbgall keepsyms=1 debug=0x100` en `boot-args`, bloquea `com.apple.driver.AppleIntelLpssI2C` y `com.apple.driver.AppleIntelLpssI2CController` en `Kernel -> Block` y reinicia.
3. **Actividad HID Real:** Usa el trackpad/pantalla táctil durante **10–15 segundos** (1 y 2 dedos, tap, clic, gestos) antes de escanear.
4. **Informes (`~/Desktop/GenI2C-Debug/`):** **Actualizar Escaneo** (`GenI2C_Kext_Debug.txt`) y **Depuración Profunda** (`GenI2C_Deep_Kext_Debug.txt`).

## 7. Pestaña 6 — Info y Enlaces
- **[GenI2C (Baio1977)](https://github.com/Baio1977/ReGenI2C)** · **[AlpsHID (Baio1977)](https://github.com/Baio1977/AlpsHID)** · **[VoodooPS2](https://github.com/acidanthera/VoodooPS2)** · **[VoodooInput](https://github.com/acidanthera/VoodooInput)** · **[VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)** · **[IORegistryExplorer](https://github.com/khronokernel/IORegistryClone)** · **[OCAT](https://github.com/ic005k/OCAuxiliaryTools)** · **[OCLittleTranslated](https://github.com/5T33Z0/OC-Little-Translated)**
