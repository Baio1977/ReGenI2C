# ReGenI2C 1.0.0 — Полное руководство пользователя

> **Языки:** [English](GUIDE_EN.md) · [Italiano](GUIDE_IT.md) · [Español](GUIDE_ES.md) · **Русский** · [← Назад к README](../README.md)

## 1. Обзор
**ReGenI2C 1.0.0** — нативная утилита macOS для настройки, диагностики и отладки тачпадов и сенсорных экранов I2C на базе **VoodooI2C** в **OpenCore** и **Clover**. Встроенным инструментам `iasl` и `maclog` требуется Rosetta на Apple Silicon.

## 2. Вкладка 1 — Инфо I2C (Телеметрия в реальном времени)
Опрашивает `sysctl`, `kextstat` и `IORegistry`: **Модель ЦП**, **Статус VoodooI2C**, **Сателлиты** (`VoodooI2CHID`, **`AlpsHID`**, `VoodooI2CELAN`, `VoodooI2CSynaptics`, `VoodooI2CFTE`, `VoodooI2CAtmelMXT`, `VoodooI2CUPDDEngine`, `VoodooI2CGoodix`), **Зависимости** (`VoodooGPIO`, `VoodooInput`, `VoodooI2CServices`), **Путь ACPI**, **HID VID/PID**, **Частота шины (`kHz`)** и **Блокировка `AppleIntelLpssI2C`**.

## 3. Вкладка 2 — GenSSDT (Генератор патчей SSDT и OpenCore)
- **Строгое правило только `DSDT.dsl`:** Принимаются **только файлы `.dsl`**, содержащие таблицу **`DSDT`**; файлы `.aml` и другие таблицы ACPI (`SSDT`, `FACP`, `APIC`) отклоняются. *(Сначала конвертируйте `.aml` во вкладке **Дизассемблер**).*
- **Режим Live:** Извлекает `DSDT` из BIOS, сканирует `IOACPIPlane` и создаёт `SSDT-*.aml`, `SSDT-GPI0.aml`, `SSDT-I2Cx-SPED.aml` и `OC-ACPI-Patch.plist` в `~/Desktop/GenI2C-Interrupt/`.

## 4. Вкладка 3 — Дизассемблер (`.aml` → `.dsl`)
Обратное правило: принимает **все таблицы ACPI `.aml`** (папку или несколько файлов) и декомпилирует их в `.dsl` через `iasl`.

## 5. Вкладка 4 — Диагностика (5 пунктов)
Проверяет поддержку ЦП, блокировку `AppleIntelLpssI2C` / `AppleIntelLpssI2CController`, загрузку `VoodooI2C`, движок MT2 (`VoodooInput`) и журнал загрузки.

## 6. Вкладка 5 — Отладка (Сессия отладки ядра)
1. **Установите `Lilu` Debug и `DEBUG` kext:** Скачайте **`DEBUG`**-версии из меню **Скачать Kext**: **[Lilu.kext](https://github.com/acidanthera/Lilu/releases)**, **[VoodooI2C.kext](https://github.com/VoodooI2C/VoodooI2C/releases)**, активный сателлит (например, **[AlpsHID Debug](https://github.com/Baio1977/AlpsHID/releases)**) и **[VoodooInput.kext](https://github.com/acidanthera/VoodooInput/releases)** (внутри `VoodooI2C.kext/Contents/PlugIns/`).
2. **`boot-args` и блокировка LPSS (`config.plist`):** Добавьте `-v -liludbgall keepsyms=1 debug=0x100` в `boot-args`, заблокируйте `com.apple.driver.AppleIntelLpssI2C` и `com.apple.driver.AppleIntelLpssI2CController` в `Kernel -> Block` и перезагрузите ПК.
3. **Реальная HID-активность:** Поработайте с тачпадом/экраном **10–15 секунд** (1 и 2 пальца, касания, нажатия, жесты) перед сканированием.
4. **Отчёты (`~/Desktop/GenI2C-Debug/`):** **Обновить скан** (`GenI2C_Kext_Debug.txt`) и **Глубокая отладка** (`GenI2C_Deep_Kext_Debug.txt`).

## 7. Вкладка 6 — Инфо и ссылки
- **[GenI2C (Baio1977)](https://github.com/Baio1977/ReGenI2C)** · **[AlpsHID (Baio1977)](https://github.com/Baio1977/AlpsHID)** · **[VoodooPS2](https://github.com/acidanthera/VoodooPS2)** · **[VoodooInput](https://github.com/acidanthera/VoodooInput)** · **[VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)** · **[IORegistryExplorer](https://github.com/khronokernel/IORegistryClone)** · **[OCAT](https://github.com/ic005k/OCAuxiliaryTools)** · **[OCLittleTranslated](https://github.com/5T33Z0/OC-Little-Translated)**
