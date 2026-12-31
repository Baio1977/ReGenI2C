1. OpenCore Bootloader: Inserisci VoodooI2C e il Satellite in EFI/OC/Kexts, copia i file SSDT-*.aml generati in EFI/OC/ACPI e importa/unisci OC-ACPI-Patch.plist (oppure inserisci le rinomine qui sotto) in config.plist (ACPI -> Patch — basato sulla logica ACPIRename di corpnewt: https://github.com/corpnewt/ACPIRename)
2. Clover Bootloader: Place VoodooI2C and its Satellite into Clover/Kexts/Other, copy SSDT .aml files into Clover/ACPI/patched, and insert the rename(s) into config.plist
++++++++++++++++++++++++++++++++++++++

    Add Rename EFI/Clover/config.plist
    Find _CRS:          5F 43 52 53
    Replace XCRS:       58 43 52 53
    Target Bridge TPL0: 54504c30

    Add Rename EFI/Clover/config.plist
    Find _STA:          5F 53 54 41
    Replace XSTA:       58 53 54 41
    Target Bridge GPI0: 47 50 49 30

    Find USTP:          55 53 54 50 08
    Replace XSTP:       58 53 54 50 08

    Add Rename EFI/OC/config.plist (ACPI -> Patch)
    - Comment:  TPL0: Change _CRS to XCRS
      Find:     14 33 5F 43 52 53 00 A0 0E 95  [Base64: FDNfQ1JTAKAOlQ==]
      Replace:  14 33 58 43 52 53 00 A0 0E 95  [Base64: FDNYQ1JTAKAOlQ==]

    - Comment:  GPI0: Change _STA to XSTA
      Find:     14 1D 5F 53 54 41 00 A0 09 93  [Base64: FB1fU1RBAKAJkw==]
      Replace:  14 1D 58 53 54 41 00 A0 09 93  [Base64: FB1YU1RBAKAJkw==]

Please use the Rename(s) above in the given order

++++++++++++++++++++++++++++++++++++++3. If you have problems, report them here: https://github.com/Baio1977/ReGenI2C/issues