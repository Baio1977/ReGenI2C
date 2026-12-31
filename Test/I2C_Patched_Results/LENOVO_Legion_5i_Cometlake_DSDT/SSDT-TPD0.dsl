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
    External(_SB.PCI0.I2C1.TPD0, DeviceObj)
    External(\_SB.PCI0.I2C1.TPD0.XCRS, MethodObj)
    External(_SB.PCI0.I2C1.TPD0.SBFB, IntObj)
    External(_SB.PCI0.I2C1.TPD0.SBFG, IntObj)
    External(TPTY, FieldUnitObj)
    External(_SB.PCI0.I2C1.TPD0.BADR, FieldUnitObj)
    External(_SB.PCI0.I2C1.TPD0.HID2, IntObj)
    Scope(_SB.PCI0.I2C1.TPD0)
    {
        Name (OSYS, 0x07DC)
            Method (_CRS, 0, NotSerialized)  // _CRS: Current Resource Settings
            {
                If (_OSI ("Darwin"))
                {
                    If ((TPTY == One))
                    {
                        BADR = 0x15
                        HID2 = One
                    }
    
                    If ((TPTY == 0x02))
                    {
                        BADR = 0x2C
                        HID2 = 0x20
                    }
    
                    If ((TPTY == 0x03))
                    {
                        BADR = 0x2C
                        HID2 = 0x20
                    }
    
                    Return (ConcatenateResTemplate (SBFB, SBFG))
                }
                Else
                {
                    Return (\_SB.PCI0.I2C1.TPD0.XCRS ())
                }
            }
    }
}