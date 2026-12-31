/*
 * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages for controller I2C2 under macOS.
 * OpenCore: Place SSDT-I2C2-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add
 * Clover:   Place SSDT-I2C2-SPED.aml into EFI/CLOVER/ACPI/patched
 */
DefinitionBlock("", "SSDT", 2, "HACK", "I2C2SPED", 0)
{
    External (_SB.PCI0.I2C2, DeviceObj)
    Scope (\_SB.PCI0.I2C2)
    {
        Method (SSCN, 0, NotSerialized)
        {
            Return (Package (0x03) { 0x01B0, 0x01FB, 0x1E })
        }
        Method (FMCN, 0, NotSerialized)
        {
            Return (Package (0x03) { 0x0101, 0x012C, 0x62 })
        }
    }
}
