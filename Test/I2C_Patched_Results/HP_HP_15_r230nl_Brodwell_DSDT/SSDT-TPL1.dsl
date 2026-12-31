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
    External(_SB.PCI0.I2C1.TPL1, DeviceObj)
    External(\_SB.PCI0.I2C1.TPL1.XCRS, MethodObj)
    Scope(_SB.PCI0.I2C1.TPL1)
    {
        Name (OSYS, 0x07DC)
        Name (SBFX, ResourceTemplate ()
        {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,,)
            {
                0x00000022,
            }
        })
            Method (_CRS, 0, NotSerialized)  // _CRS: Current Resource Settings
            {
                If (_OSI ("Darwin"))
                {
                    Name (SBFI, ResourceTemplate ()
                    {
                        I2cSerialBusV2 (0x0010, ControllerInitiated, 0x00061A80,
                            AddressingMode7Bit, "\\_SB.PCI0.I2C1",
                            0x00, ResourceConsumer, , Exclusive,
                            )
                        Interrupt (ResourceConsumer, Level, ActiveLow, Exclusive, ,, )
                        {
                            0x00000022,
                        }
                    })
                    Return (ConcatenateResTemplate (SBFI, SBFX)) // Usually this return won't function, please check your Windows Patch
                }
                Else
                {
                    Return (\_SB.PCI0.I2C1.TPL1.XCRS ())
                }
            }
    }
}