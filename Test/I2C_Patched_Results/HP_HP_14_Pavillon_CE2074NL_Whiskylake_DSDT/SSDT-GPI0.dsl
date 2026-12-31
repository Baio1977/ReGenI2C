/*
 * OpenCore: add SSDT-GPI0.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add
 * Clover:   add SSDT-GPI0.aml into EFI/CLOVER/ACPI/patched
 */
DefinitionBlock("", "SSDT", 2, "hack", "GPI0", 0)
{
    External (GPHD, FieldUnitObj)
    Scope (\)
    {
        If (_OSI ("Darwin"))
        {
            GPHD = Zero
        }
    }
}
