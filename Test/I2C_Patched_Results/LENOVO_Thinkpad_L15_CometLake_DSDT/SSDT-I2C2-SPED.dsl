/*
 * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages for controller I2C2 under macOS.
 * OpenCore: Place SSDT-I2C2-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add
 * Clover:   Place SSDT-I2C2-SPED.aml into EFI/CLOVER/ACPI/patched
 */
DefinitionBlock("", "SSDT", 2, "HACK", "I2C2SPED", 0)
{
    External (_SB.PCI0.I2C2, DeviceObj)
    External (\SSD2, FieldUnitObj)
    External (\SSH2, FieldUnitObj)
    External (\SSL2, FieldUnitObj)
    External (\FMD2, FieldUnitObj)
    External (\FMH2, FieldUnitObj)
    External (\FML2, FieldUnitObj)
    Scope (\_SB.PCI0.I2C2)
    {
        Method (SSCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\SSH2, Index (PKG, Zero))
            Store (\SSL2, Index (PKG, One))
            Store (\SSD2, Index (PKG, 0x02))
            Return (PKG)
        }
        Method (FMCN, 0, NotSerialized)
        {
            Name (PKG, Package (0x03) { Zero, Zero, Zero })
            Store (\FMH2, Index (PKG, Zero))
            Store (\FML2, Index (PKG, One))
            Store (\FMD2, Index (PKG, 0x02))
            Return (PKG)
        }
    }
}
