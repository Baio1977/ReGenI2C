/*
 * Add Rename EFI/Clover/config.plist

 * Find _CRS:          5F 43 52 53
 * Replace XCRS:       58 43 52 53
 * Target Bridge TPD0: 54504430
 * Add Rename EFI/OC/config.plist (ACPI -> Patch)
 * Comment: TPD0: Change _CRS to XCRS
 * Find: 14 33 5F 43 52 53 00 A0 0E 95 | Replace: 14 33 58 43 52 53 00 A0 0E 95
 * 
 * Find USTP:          55 53 54 50 08
 * Replace XSTP:       58 53 54 50 08
 */
DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)
{
    External(_SB.PCI0.I2C0.TPD0, DeviceObj)
    External(\_SB.PCI0.I2C0.TPD0.XCRS, MethodObj)
    External(_SB.PCI0.I2C0, DeviceObj)
    External(_SB.PCI0.I2C0.TPD0.SBFB, IntObj)
    External(_SB.PCI0.I2C0.TPD0.SBFG, IntObj)
    External(\_SB.PCI0.GETD, MethodObj)
    External(\_SB.PCI0.LPD0, MethodObj)
    External(\_SB.PCI0.LPD3, MethodObj)
    External(\SB10, FieldUnitObj)
    Name (USTP, One)
    Scope(_SB.PCI0.I2C0)
    {
        Method (_PSC, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                GETD (SB10)
            }
            Return (Zero)
        }

        Method (_PS0, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                LPD0 (SB10)
            }
        }

        Method (_PS3, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                LPD3 (SB10)
            }
        }
        Scope(TPD0)
        {
            Name (OSYS, 0x07DC)
                Method (_CRS, 0, NotSerialized)  // _CRS: Current Resource Settings
                {
                    If (_OSI ("Darwin"))
                    {
                        Return (ConcatenateResTemplate (SBFB, SBFG))
                    }
                    Else
                    {
                        Return (\_SB.PCI0.I2C0.TPD0.XCRS ())
                    }
                }
        }
    }
}