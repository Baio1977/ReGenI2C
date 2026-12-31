/*
 * Add Rename EFI/Clover/config.plist

 * Find _CRS:          5F 43 52 53
 * Replace XCRS:       58 43 52 53
 * Target Bridge TPL1: 54504c31
 * Add Rename EFI/OC/config.plist (ACPI -> Patch)
 * Comment: TPL1: Change _CRS to XCRS
 * Find: 14 41 04 5F 43 52 53 00 08 53 42 | Replace: 14 41 04 58 43 52 53 00 08 53 42
 */
DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)
{
    External(_SB.PCI0.I2C2.TPL1, DeviceObj)
    External(\_SB.PCI0.I2C2.TPL1.XCRS, MethodObj)
    External(_SB.PCI0.I2C2.TPL1.SBFB, IntObj)
    External(_SB.PCI0.I2C2.TPL1.SBFG, IntObj)
    External(_SB.PCI0.I2C2.I2CX, IntObj)
    External(\SB.PCI0.I2CM, MethodObj)
    External(_SB.PCI0.I2C2.TPL1.BADR, FieldUnitObj)
    External(_SB.PCI0.I2C2.TPL1.SPED, FieldUnitObj)
    External(SB, FieldUnitObj)
    Scope(_SB.PCI0.I2C2.TPL1)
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
    
                    Return (ConcatenateResTemplate (\SB.PCI0.I2CM (\_SB.PCI0.I2C2.I2CX, \_SB.PCI0.I2C2.TPL1.BADR, \_SB.PCI0.I2C2.TPL1.SPED), SBFG))
                }
                Else
                {
                    Return (\_SB.PCI0.I2C2.TPL1.XCRS ())
                }
            }
    }
}