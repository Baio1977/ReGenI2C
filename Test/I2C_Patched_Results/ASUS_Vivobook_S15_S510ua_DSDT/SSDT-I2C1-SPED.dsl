/*
 * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages for controller I2C1 under macOS.
 * OpenCore: Place SSDT-I2C1-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add
 * Clover:   Place SSDT-I2C1-SPED.aml into EFI/CLOVER/ACPI/patched
 */
DefinitionBlock("", "SSDT", 2, "HACK", "I2C1SPED", 0)
{
    External (_SB.PCI0.I2C1, DeviceObj)
    External (\SSD1, FieldUnitObj)
    External (\SSH1, FieldUnitObj)
    External (\SSL1, FieldUnitObj)
    External (\FMD1, FieldUnitObj)
    External (\FMH1, FieldUnitObj)
    External (\FML1, FieldUnitObj)
    Scope (\_SB.PCI0.I2C1)
    {
        Method (SSCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\SSH1, Index (PKG, Zero))
            Store (\SSL1, Index (PKG, One))
            Store (\SSD1, Index (PKG, 0x02))
            Return (PKG)
        }
        Method (FMCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\FMH1, Index (PKG, Zero))
            Store (\FML1, Index (PKG, One))
            Store (\FMD1, Index (PKG, 0x02))
            Return (PKG)
        }
    }
}
