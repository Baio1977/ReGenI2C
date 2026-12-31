1. OpenCore Bootloader: Inserisci VoodooI2C e il Satellite in EFI/OC/Kexts, copia i file SSDT-*.aml generati in EFI/OC/ACPI e importa/unisci OC-ACPI-Patch.plist (oppure inserisci le rinomine qui sotto) in config.plist (ACPI -> Patch — basato sulla logica ACPIRename di corpnewt: https://github.com/corpnewt/ACPIRename)
2. Clover Bootloader: Place VoodooI2C and its Satellite into Clover/Kexts/Other, copy SSDT .aml files into Clover/ACPI/patched, and insert the rename(s) into config.plist
++++++++++++++++++++++++++++++++++++++

    Add Rename EFI/Clover/config.plist
    Find _CRS:          5F 43 52 53
    Replace XCRS:       58 43 52 53
    Target Bridge TPAD: 54504144

    Add Rename EFI/Clover/config.plist
    Find _STA:          5F 53 54 41
    Replace XSTA:       58 53 54 41
    Target Bridge GPI0: 47 50 49 30

    Add Rename EFI/OC/config.plist (ACPI -> Patch)
    - Comment:  TPAD: Change _CRS to XCRS
      Find:     14 40 09 5F 43 52 53 08 70 00 60 70 00 61 70 83 88 83 88 54 50 49 44 60 00 00 00 61 A2 29 90 92 93 61 0A FE  [Base64: FEAJX0NSUwhwAGBwAGFwg4iDiFRQSURgAAAAYaIpkJKTYQr+]
      Replace:  14 40 09 58 43 52 53 08 70 00 60 70 00 61 70 83 88 83 88 54 50 49 44 60 00 00 00 61 A2 29 90 92 93 61 0A FE  [Base64: FEAJWENSUwhwAGBwAGFwg4iDiFRQSURgAAAAYaIpkJKTYQr+]

    - Comment:  GPI0: Change _STA to XSTA
      Find:     14 1D 5F 53 54 41 00 A0 09 93 53  [Base64: FB1fU1RBAKAJk1M=]
      Replace:  14 1D 58 53 54 41 00 A0 09 93 53  [Base64: FB1YU1RBAKAJk1M=]

Please use the Rename(s) above in the given order

++++++++++++++++++++++++++++++++++++++3. If you have problems, report them here: https://github.com/Baio1977/ReGenI2C/issues