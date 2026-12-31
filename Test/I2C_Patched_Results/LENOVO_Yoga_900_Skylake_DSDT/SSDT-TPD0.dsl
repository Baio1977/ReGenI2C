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
    External(_SB.PCI0.I2C1.TPD0, DeviceObj)
    External(\_SB.PCI0.I2C1.TPD0.XCRS, MethodObj)
    External(_SB.PCI0.I2C1, DeviceObj)
    External(_SB.PCI0.I2C1.TPD0.SBFG, IntObj)
    External(\_SB.PCI0.GETD, MethodObj)
    External(\_SB.PCI0.LPD0, MethodObj)
    External(\_SB.PCI0.LPD3, MethodObj)
    External(\SB11, FieldUnitObj)
    External(\SB.GNUM, MethodObj)
    External(\SB.INUM, MethodObj)
    External(INT1, FieldUnitObj)
    External(INT2, FieldUnitObj)
    External(GPDI, FieldUnitObj)
    Name (USTP, One)
    Scope(_SB.PCI0.I2C1)
    {
        Method (_PSC, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                GETD (SB11)
            }
            Return (Zero)
        }

        Method (_PS0, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                LPD0 (SB11)
            }
        }

        Method (_PS3, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                LPD3 (SB11)
            }
        }
        Scope(TPD0)
        {
            Name (OSYS, 0x07DC)
                Method (_CRS, 0, NotSerialized)  // _CRS: Current Resource Settings
                {
                    If (_OSI ("Darwin"))
                    {
                        Name (SBFB, ResourceTemplate ()
                        {
                            I2cSerialBusV2 (0x002C, ControllerInitiated, 0x00061A80,
                                AddressingMode7Bit, "\\_SB.PCI0.I2C1",
                                0x00, ResourceConsumer, , Exclusive,
                                )
                        })
                        Name (SBFI, ResourceTemplate ()
                        {
                            Interrupt (ResourceConsumer, Level, ActiveLow, ExclusiveAndWake, ,, _Y1F)
                            {
                                0x00000000,
                            }
                        })
                        Name (SBFG, ResourceTemplate ()
                        {
                            GpioInt (Level, ActiveLow, ExclusiveAndWake, PullDefault, 0x0000,
                                "\\_SB.PCI0.GPI0", 0x00, ResourceConsumer, ,
                                )
                                {   // Pin list
                                    0x0000
                                }
                        })
                        CreateWordField (SBFG, 0x17, INT1)
                        CreateDWordField (SBFI, 0x0005, INT2)  // _INT: Interrupts
                        INT1 = \SB.GNUM (GPDI)
                        INT2 = \SB.INUM (GPDI)
                        Return (ConcatenateResTemplate (SBFB, SBFG))
                    }
                    Else
                    {
                        Return (\_SB.PCI0.I2C1.TPD0.XCRS ())
                    }
                }
        }
    }
}