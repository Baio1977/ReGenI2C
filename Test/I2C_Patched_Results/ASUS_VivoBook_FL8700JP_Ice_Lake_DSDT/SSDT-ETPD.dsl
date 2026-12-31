/*
 * Add Rename EFI/Clover/config.plist

 * Find _CRS:          5F 43 52 53
 * Replace XCRS:       58 43 52 53
 * Target Bridge ETPD: 45545044
 * Add Rename EFI/OC/config.plist (ACPI -> Patch)
 * Comment: ETPD: Change _CRS to XCRS
 * Find: 14 41 04 5F 43 52 53 08 08 53 42 | Replace: 14 41 04 58 43 52 53 08 08 53 42
 * 
 * Find USTP:          55 53 54 50 08
 * Replace XSTP:       58 53 54 50 08
 */
DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)
{
    External(_SB.PCI0.I2C1.ETPD, DeviceObj)
    External(\_SB.PCI0.I2C1.ETPD.XCRS, MethodObj)
    Name (USTP, One)
    Scope(_SB.PCI0.I2C1.ETPD)
    {
        Name (OSYS, 0x07DC)
        Name (SBFZ, ResourceTemplate ()
        {
            GpioInt (Level, ActiveLow, Exclusive, PullUp, 0x0000,
               "\\_SB.GPI0", 0x00, ResourceConsumer, ,
                )
                {   // Pin list
                    0x0025 // Try this if the first one doesn't work: 0x0085
                }
        })
        Name (SBFX, ResourceTemplate ()
        {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,,)
            {
                0x00000035,
            }
        })
            Method (_CRS, 0, Serialized)  // _CRS: Current Resource Settings
            {
                If (_OSI ("Darwin"))
                {
                    Name (SBFI, ResourceTemplate ()
                    {
                        I2cSerialBusV2 (0x0015, ControllerInitiated, 0x00061A80,
                            AddressingMode7Bit, "\\_SB.PCI0.I2C1",
                            0x00, ResourceConsumer, , Exclusive,
                            )
                        Interrupt (ResourceConsumer, Level, ActiveLow, Exclusive, ,, )
                        {
                            0x00000035,
                        }
                    })
                    Return (ConcatenateResTemplate (SBFI, SBFZ)) // Usually this return won't function, please check your Windows Patch
                }
                Else
                {
                    Return (\_SB.PCI0.I2C1.ETPD.XCRS ())
                }
            }
    }
}