/*
 * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages for controller I2C3 under macOS.
 * OpenCore: Place SSDT-I2C3-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add
 * Clover:   Place SSDT-I2C3-SPED.aml into EFI/CLOVER/ACPI/patched
 */
DefinitionBlock("", "SSDT", 2, "HACK", "I2C3SPED", 0)
{
    External (_SB.PCI0.I2C3, DeviceObj)
    External (\SSD3, FieldUnitObj)
    External (\SSH3, FieldUnitObj)
    External (\SSL3, FieldUnitObj)
    External (\FMD3, FieldUnitObj)
    External (\FMH3, FieldUnitObj)
    External (\FML3, FieldUnitObj)
    Scope (\_SB.PCI0.I2C3)
    {
        Method (SSCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\SSH3, Index (PKG, Zero))
            Store (\SSL3, Index (PKG, One))
            Store (\SSD3, Index (PKG, 0x02))
            Return (PKG)
        }
        Method (FMCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\FMH3, Index (PKG, Zero))
            Store (\FML3, Index (PKG, One))
            Store (\FMD3, Index (PKG, 0x02))
            Return (PKG)
        }
    }
}
