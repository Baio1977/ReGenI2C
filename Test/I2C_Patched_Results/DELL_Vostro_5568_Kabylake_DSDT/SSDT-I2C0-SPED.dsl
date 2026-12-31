/*
 * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages for controller I2C0 under macOS.
 * OpenCore: Place SSDT-I2C0-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add
 * Clover:   Place SSDT-I2C0-SPED.aml into EFI/CLOVER/ACPI/patched
 */
DefinitionBlock("", "SSDT", 2, "HACK", "I2C0SPED", 0)
{
    External (_SB.PCI0.I2C0, DeviceObj)
    External (\SSD0, FieldUnitObj)
    External (\SSH0, FieldUnitObj)
    External (\SSL0, FieldUnitObj)
    External (\FMD0, FieldUnitObj)
    External (\FMH0, FieldUnitObj)
    External (\FML0, FieldUnitObj)
    Scope (\_SB.PCI0.I2C0)
    {
        Method (SSCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\SSH0, Index (PKG, Zero))
            Store (\SSL0, Index (PKG, One))
            Store (\SSD0, Index (PKG, 0x02))
            Return (PKG)
        }
        Method (FMCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\FMH0, Index (PKG, Zero))
            Store (\FML0, Index (PKG, One))
            Store (\FMD0, Index (PKG, 0x02))
            Return (PKG)
        }
    }
}
