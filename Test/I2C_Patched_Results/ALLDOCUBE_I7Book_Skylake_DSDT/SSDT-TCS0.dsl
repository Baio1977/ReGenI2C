/*
 * Add Rename EFI/Clover/config.plist

 * Find _CRS:          5F 43 52 53
 * Replace XCRS:       58 43 52 53
 * Target Bridge TCS0: 54435330
 * Add Rename EFI/OC/config.plist (ACPI -> Patch)
 * Comment: TCS0: Change _CRS to XCRS
 * Find: 14 4E 10 5F 43 52 53 00 08 57 42 | Replace: 14 4E 10 58 43 52 53 00 08 57 42
 */
DefinitionBlock("", "SSDT", 2, "hack", "I2Cpatch", 0)
{
    External(_SB.PCI0.I2C1.TCS0, DeviceObj)
    External(\_SB.PCI0.I2C1.TCS0.XCRS, MethodObj)
    External(_SB.PCI0.I2C1, DeviceObj)
    External(_SB.PCI0.I2C1.TCS0.SBFG, IntObj)
    External(_SB.PCI0.I2C1.TCS0.SBFB, IntObj)
    External(\SB.GNUM, MethodObj)
    External(\SB.INUM, MethodObj)
    External(_SB.PCI0.I2C1.TCS0.SPED, FieldUnitObj)
    External(INT2, FieldUnitObj)
    External(TCHI, FieldUnitObj)
    External(TPRT, FieldUnitObj)
    Scope(_SB.PCI0.I2C1)
    {
            Name (SSCN, Package () { 528, 640, 30 })
            Name (FMCN, Package () { 128, 160, 30 })
        Scope(TCS0)
        {
            Name (OSYS, 0x07DC)
                    Method (_CRS, 0, NotSerialized)  // _CRS: Current Resource Settings
                    {
                        If (_OSI ("Darwin"))
                        {
                            Name (WBUF, ResourceTemplate ()
                            {
                                I2cSerialBusV2 (0x005D, ControllerInitiated, 0x00061A80,
                                    AddressingMode7Bit, "\\_SB.PCI0.I2C1",
                                    0x00, ResourceConsumer, _Y28, Exclusive,
                                    )
                                GpioInt (Level, ActiveLow, Shared, PullDefault, 0x0000,
                                    "\\_SB.PCI0.GPI0", 0x00, ResourceConsumer, ,
                                    )
                                    {   // Pin list
                                        0x0000
                                    }
                                GpioIo (Shared, PullDefault, 0x0000, 0x0000, IoRestrictionOutputOnly,
                                    "\\_SB.PCI0.GPI0", 0x00, ResourceConsumer, ,
                                    )
                                    {   // Pin list
                                        0x0000
                                    }
                            })
                            Name (SBFI, ResourceTemplate ()
                            {
                                Interrupt (ResourceConsumer, Level, ActiveLow, ExclusiveAndWake, ,, _Y27)
                                {
                                    0x00000000,
                                }
                            })
                            CreateDWordField (SBFI, 0x0005, INT2)  // _INT: Interrupts
                            CreateDWordField (WBUF, 0x000C, SPED)  // _SPE: Speed
                            CreateWordField (WBUF, 0x38, TCHI)
                            CreateWordField (WBUF, 0x60, TPRT)
                            SPED = 0x00061A80
                            INT2 = \SB.INUM (0x02040007)
                            TCHI = \SB.GNUM (0x02040007)
                            TPRT = \SB.GNUM (0x02040017)
                            If ((OSYS < 0x07DC))
                            {
                                Return (ConcatenateResTemplate (SBFB, SBFG)) // Usually this return won't function, please check your Windows Patch
                            }
                            Else
                            {
                                Return (WBUF) /* \_SB_.PCI0.I2C1.TCS0._CRS.WBUF */
                            }
                        }
                        Else
                        {
                            Return (\_SB.PCI0.I2C1.TCS0.XCRS ())
                        }
                    }
        }
    }
}