/*
 * Add Rename EFI/Clover/config.plist

 * Find _CRS:          5F 43 52 53
 * Replace XCRS:       58 43 52 53
 * Target Bridge TPD0: 54504430
 * Add Rename EFI/OC/config.plist (ACPI -> Patch)
 * Comment: TPD0: Change _CRS to XCRS
 * Find: 14 33 5F 43 52 53 00 A0 0E 95 | Replace: 14 33 58 43 52 53 00 A0 0E 95
 */
DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)
{
    External(_SB.PCI0.I2C2.TPD0, DeviceObj)
    External(\_SB.PCI0.I2C2.TPD0.XCRS, MethodObj)
    External(_SB.PCI0.I2C2, DeviceObj)
    External(_SB.PCI0.I2C2.TPD0.SBFB, IntObj)
    External(_SB.PCI0.I2C2.TPD0.SBFG, IntObj)
    External(_SB.PCI0.I2C2.I2CX, IntObj)
    External(\SB.PCI0.I2CM, MethodObj)
    External(_SB.PCI0.I2C2.TPD0.BADR, FieldUnitObj)
    External(_SB.PCI0.I2C2.TPD0.SPED, FieldUnitObj)
    External(SB, FieldUnitObj)
    Scope(_SB.PCI0.I2C2)
    {
        Name (SSCN, Package () { 432, 507, 30 })
        Name (FMCN, Package () { 72, 160, 30 })
        Scope(TPD0)
        {
            Name (OSYS, 0x07DC)
                Method (_CRS, 0, NotSerialized)  // _CRS: Current Resource Settings
                {
                    If (_OSI ("Darwin"))
                    {
                        If ((OSYS < 0x07DC))
                        {
                            Return (ConcatenateResTemplate (SBFB, SBFG)) // Usually this return won't function, please check your Windows Patch
                        }
        
                        Return (ConcatenateResTemplate (\SB.PCI0.I2CM (\_SB.PCI0.I2C2.I2CX, \_SB.PCI0.I2C2.TPD0.BADR, \_SB.PCI0.I2C2.TPD0.SPED), SBFG))
                    }
                    Else
                    {
                        Return (\_SB.PCI0.I2C2.TPD0.XCRS ())
                    }
                }
        }
    }
}