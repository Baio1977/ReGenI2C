/*
 * Add Rename EFI/Clover/config.plist

 * Find _CRS:          5F 43 52 53
 * Replace XCRS:       58 43 52 53
 * Target Bridge TPAD: 54504144
 * Add Rename EFI/OC/config.plist (ACPI -> Patch)
 * Comment: TPAD: Change _CRS to XCRS
 * Find: 14 40 09 5F 43 52 53 08 70 00 60 70 00 61 70 83 88 83 88 54 50 49 44 60 00 00 00 61 A2 29 90 92 93 61 0A FE | Replace: 14 40 09 58 43 52 53 08 70 00 60 70 00 61 70 83 88 83 88 54 50 49 44 60 00 00 00 61 A2 29 90 92 93 61 0A FE
 */
DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)
{
    External(_SB.PCI0.I2C2.TPAD, DeviceObj)
    External(\_SB.PCI0.I2C2.TPAD.XCRS, MethodObj)
    External(_SB.PCI0.I2C2.TPAD.SBFB, IntObj)
    External(_SB.PCI0.I2C2.TPAD.SBFG, IntObj)
    External(_SB.PCI0.I2C2.TPAD.ADR0, FieldUnitObj)
    External(_SB.PCI0.I2C2.TPAD.HID2, IntObj)
    External(_SB.PCI0.I2C2.TPAD.TPID, IntObj)
    External(_SB.PCI0.I2C2.TPAD.TPDF, IntObj)
    Scope(_SB.PCI0.I2C2.TPAD)
    {
        Name (OSYS, 0x07DC)
                Method (_CRS, 0, Serialized)  // _CRS: Current Resource Settings
                {
                    If (_OSI ("Darwin"))
                    {
                        Local0 = Zero
                        Local1 = Zero
                        Local1 = DerefOf (DerefOf (TPID [Local0]) [Zero])
                        While (((Local1 != 0xFE) && (Local1 != TPDF)))
                        {
                            Local0++
                            If ((Local0 >= SizeOf (TPID)))
                            {
                                Break
                            }
    
                            Local1 = DerefOf (DerefOf (TPID [Local0]) [Zero])
                        }
    
                        ADR0 = DerefOf (DerefOf (TPID [Local0]) [One])
                        HID2 = DerefOf (DerefOf (TPID [Local0]) [0x02])
                        Return (ConcatenateResTemplate (SBFB, SBFG))
                    }
                    Else
                    {
                        Return (\_SB.PCI0.I2C2.TPAD.XCRS ())
                    }
                }
    }
}