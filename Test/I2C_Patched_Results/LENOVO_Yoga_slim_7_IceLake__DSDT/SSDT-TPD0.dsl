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
    External(_SB.PCI0.I2C1.TPD0.SBFS, IntObj)
    External(_SB.PCI0.I2C1.TPD0.SBFZ, IntObj)
    External(\SB.INUM, MethodObj)
    External(INT1, FieldUnitObj)
    External(_SB.PCI0.I2C1.TPD0.IDAD, IntObj)
    Scope(_SB.PCI0.I2C1.TPD0)
    {
        Name (OSYS, 0x07DC)
            Method (_CRS, 0, Serialized)  // _CRS: Current Resource Settings
            {
                If (_OSI ("Darwin"))
                {
                    Name (SBFI, ResourceTemplate ()
                    {
                        Interrupt (ResourceConsumer, Level, ActiveLow, Exclusive, ,, _Y41)
                        {
                            0x00000000,
                        }
                    })
                    CreateDWordField (SBFI, 0x0005, INT1)  // _INT: Interrupts
                    INT1 = \SB.INUM (0x0603000F)
                    IDAD = 0x20
                    Return (ConcatenateResTemplate (SBFS, SBFZ))
                }
                Else
                {
                    Return (\_SB.PCI0.I2C1.TPD0.XCRS ())
                }
            }
    }
}