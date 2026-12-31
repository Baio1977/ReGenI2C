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
    External(GR13, FieldUnitObj)
    External(VAL3, FieldUnitObj)
    External(BID, FieldUnitObj)
    External(VAL4, FieldUnitObj)
    Scope(_SB.PCI0.I2C1.TPD0)
    {
        Name (OSYS, 0x07DC)
        Name (SBFX, ResourceTemplate ()
        {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,,)
            {
                0x00000027,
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
                        Interrupt (ResourceConsumer, Level, ActiveLow, Exclusive, ,, _Y29)
                        {
                            0x00000027,
                        }
                    })
                    If ((GR13 == One))
                    {
                        CreateByteField (SBFI, 0x0005, VAL3)  // _INT: Interrupts
                        VAL3 = 0x1B
                    }
                    If ((((BID == 0x80) || (BID == 0x82)) || (BID == 0x83)))
                    {
                        CreateByteField (SBFI, 0x0005, VAL4)  // _INT: Interrupts
                        VAL4 = 0x1A
                    }
                    Return (ConcatenateResTemplate (SBFI, SBFX)) // Usually this return won't function, please check your Windows Patch
                }
                Else
                {
                    Return (\_SB.PCI0.I2C1.TPD0.XCRS ())
                }
            }
    }
}