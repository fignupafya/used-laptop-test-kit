# marka_testi.ps1 - English strings (UTF-8 BOM). {0}, {1} ... are format placeholders.
@{
    # --- General ---
    'marka_testi.adim'                 = 'Brand hardware test'
    'marka_testi.bolum'                = 'Brand Hardware Test'
    'marka_testi.bolum_istege'         = 'Brand Hardware Test (optional)'
    'marka_testi.marka_testi'          = 'Brand test'
    'marka_testi.okunamadi'            = '(could not be read)'
    'marka_testi.cihaz'                = 'Device'
    'marka_testi.etiket_uretici'       = 'Manufacturer'
    'marka_testi.etiket_model'         = 'Model'
    'marka_testi.etiket_arac'          = 'Diagnostic tool'
    'marka_testi.etiket_tus'           = 'Startup key'
    'marka_testi.etiket_oneri'         = 'Recommended test'
    'marka_testi.adimlar_baslik'       = 'Steps – {0}'
    'marka_testi.not_modele_gore'      = 'This may vary by model; if the screen shows a different key, use that one.'
    'marka_testi.not_genel_kural'      = 'If the screen shows a different key, the general rule is: {0}.'
    'marka_testi.ozet_yok'             = '{0}: no known built-in brand diagnostic tool'
    'marka_testi.ozet_windows'         = '{0}: brand diagnostics via a Windows app – {1}'
    'marka_testi.ozet_uefi'            = '{0}: {1} at startup – {2}'
    'marka_testi.secim_tekrar'         = 'Please type {0} and press Enter.'
    'marka_testi.secimin'              = 'Your choice'
    'marka_testi.tanilamasi'           = '{0} diagnostics'

    # --- Recording the result manually ---
    'marka_testi.sonuc_baslik'         = 'Brand test result:'
    'marka_testi.secenek_gecti'        = 'All passed (no errors)'
    'marka_testi.secenek_hata'         = 'Showed an error code / error message'
    'marka_testi.secenek_yapilmadi'    = 'Not done'
    'marka_testi.sonuc_gecti'          = '{0}: all tests passed'
    'marka_testi.hata_kodu_soru'       = 'Error code / message (as shown in the photo)'
    'marka_testi.sonuc_hata'           = '{0}: reported an error code'
    'marka_testi.sonuc_hata_not'       = 'The meaning of the error code can be found on the manufacturer''s support site or from a service center; keep the photo of the screen.'
    'marka_testi.sonuc_yapilmadi'      = '{0}: not done'

    # --- Report ---
    'marka_testi.rapor_kaydedildi'     = 'Report saved.'
    'marka_testi.rapor_modul_yok'      = 'Report module is not loaded; the report could not be saved.'
    'marka_testi.rapor_yazilamadi'     = 'Report could not be written – {0}'

    # --- Restart ---
    'marka_testi.deneme_modu'          = '[dry run] not executed: shutdown {0}'
    'marka_testi.yb_secenekler'        = 'Restart options:'
    'marka_testi.yb_fw'                = 'Restart into the BIOS/UEFI screen'
    'marka_testi.yb_fw_yok'            = '(not available on this device: legacy BIOS mode)'
    'marka_testi.yb_normal'            = 'Normal restart (I will press the key myself: {0})'
    'marka_testi.yb_iptal'             = 'Cancel'
    'marka_testi.yb_not_fw'            = 'On this brand, diagnostics are inside the BIOS/UEFI screen: [1] is suitable.'
    'marka_testi.yb_not_tus'           = 'On this brand, diagnostics open with a startup key: [2] is recommended; press {0} while the computer restarts.'
    'marka_testi.yb_eski_bios'         = 'This device is in legacy BIOS mode; restarting directly into the BIOS screen is not supported. A normal restart can be used.'
    'marka_testi.yb_secim_2_3'         = '2 for a normal restart, 3 to cancel'
    'marka_testi.yb_uyari'             = 'All open programs will close; unsaved work will be lost. This window will close too.'
    'marka_testi.yb_onay'              = 'Restart now?'
    'marka_testi.yb_soru'              = 'Do you want to restart?'
    'marka_testi.yol_fw'               = 'into BIOS/UEFI'
    'marka_testi.yol_normal'           = 'normal'
    'marka_testi.not_yol'              = ' · restart: {0}'
    'marka_testi.fw_basarisiz'         = 'Could not restart directly into the BIOS/UEFI screen (not supported by the device or permission required).'
    'marka_testi.normal_soru'          = 'Do a normal restart? (you will press {0} at startup)'
    'marka_testi.not_kendin'           = 'You can also restart Windows yourself and press the key above at startup.'
    'marka_testi.birazdan'             = 'The computer will restart in a few seconds.'
    'marka_testi.ekran_karardiginda'   = 'As soon as the screen goes dark, start pressing {0} repeatedly.'
    'marka_testi.bios_acilinca'        = 'When the BIOS/UEFI screen opens, follow the steps above.'
    'marka_testi.test_bitince'         = 'When the test is done and Windows starts, run the tool again and enter the result in the "{0}" section.'
    'marka_testi.deger_iptal'          = 'Brand test instructions shown (restart cancelled)'
    'marka_testi.deger_onaylanmadi'    = 'Brand test instructions shown (restart not confirmed)'
    'marka_testi.deger_yapilmadi'      = 'Brand test instructions shown (restart not performed)'
    'marka_testi.deger_basladi'        = 'Brand test started via restart; the result is shown on the device screen'

    # --- Main flow ---
    'marka_testi.oto_talimat'          = 'Instructions: {0} (no restart in automatic mode)'
    'marka_testi.giris_not'            = 'The manufacturer''s own hardware test runs outside Windows and shows some faults more clearly.'
    'marka_testi.once_soru'            = 'Have you already run the brand test?'
    'marka_testi.windows_not'          = 'On this brand, the test runs inside Windows; no restart is needed.'
    'marka_testi.uygulama_soru'        = 'Will you run the test with the app now?'
    'marka_testi.test_bitince_enter'   = 'When the test is done, come back here and press Enter...'
    'marka_testi.deger_gosterildi'     = 'Brand test instructions shown'
    'marka_testi.deger_atlandi'        = 'Brand test – skipped by the user'
    'marka_testi.hata_on'              = 'Brand test – {0}'
    'marka_testi.bilmen_gerekenler'    = 'Good to know'
    'marka_testi.bilgi1'               = 'This test requires restarting the computer; ask the seller''s permission first.'
    'marka_testi.bilgi2'               = 'Restarting closes this window and all open programs.'
    'marka_testi.bilgi3'               = 'The test result appears on the laptop''s own screen; take a photo of it with your phone.'
    'marka_testi.bilgi4'               = 'When Windows starts again, run the tool again and answer Yes to "Have you already run the brand test?" in this section to enter the result.'

    # --- Brand table: shared texts ---
    'marka_testi.sarj_tak'             = 'Connect the charger.'
    'marka_testi.foto_kod'             = 'Take a photo of the result screen with your phone; note any error code.'
    'marka_testi.foto_ekran'           = 'Take a photo of the result screen with your phone.'
    'marka_testi.foto_sonuc'           = 'Take a photo of the result with your phone.'
    'marka_testi.arac_windows'         = '{0} (Windows app)'
    'marka_testi.oneri_varsa'          = '{0} (if available).'
    'marka_testi.tus_genel'            = 'usually F2 / F10 / F12 / Esc'
    'marka_testi.tus_uefi_bilinmiyor'  = '(no known built-in UEFI test)'
    'marka_testi.tus_uefi_genelde_yok' = '(usually no built-in UEFI test)'

    # Lenovo ThinkPad / ThinkCentre
    'marka_testi.lenovo_think_arac'    = 'Lenovo UEFI Diagnostics (built-in)'
    'marka_testi.lenovo_think_adim2'   = 'As the computer starts (before the operating system loads), immediately press F10 repeatedly.'
    'marka_testi.lenovo_think_adim3'   = 'Lenovo UEFI Diagnostics opens; follow the on-screen instructions to start the Quick Test for all devices.'
    'marka_testi.lenovo_think_adim4'   = 'If you have time, you can also choose the Extended Test.'
    'marka_testi.lenovo_think_adim6'   = 'Press Esc to exit; the computer restarts by itself.'
    'marka_testi.lenovo_think_oneri'   = 'Quick Test first; Extended Test if there is time.'
    'marka_testi.lenovo_think_not1'    = 'If F10 does not work, look for "Diagnostics" in the F12 Boot Menu at startup.'

    # Lenovo IdeaPad / Legion / Yoga / ThinkBook
    'marka_testi.lenovo_idea_arac'     = 'Lenovo UEFI Diagnostics (depending on model)'
    'marka_testi.lenovo_idea_tus'      = 'F11 (usually)'
    'marka_testi.lenovo_idea_adim2'    = 'As the computer starts, immediately press F11 repeatedly (according to Lenovo documentation, the diagnostics key on the Idea family is usually F11).'
    'marka_testi.lenovo_idea_adim3'    = 'If the diagnostics screen opens, start the Quick Test for all devices.'
    'marka_testi.lenovo_idea_oneri'    = 'The Quick Test is enough; Extended Test if there is time.'
    'marka_testi.lenovo_idea_not1'     = 'F11 may not work on some models; in that case try F10.'
    'marka_testi.lenovo_idea_not2'     = 'If there is no built-in diagnostics, the hardware scan in the Lenovo Vantage app in Windows can be used.'
    'marka_testi.lenovo_idea_not3'     = 'The Novo button menu (small pinhole/button) is for BIOS and recovery; do not choose "System Recovery".'

    # HP
    'marka_testi.hp_adim1'             = 'As the computer starts, press Esc repeatedly; the Startup Menu opens.'
    'marka_testi.hp_adim2'             = 'Press F2 to select "System Diagnostics" (HP PC Hardware Diagnostics UEFI).'
    'marka_testi.hp_adim3'             = 'Under Component Tests or System Tests, start the Quick Test; if there is time, choose the Extensive Test.'
    'marka_testi.hp_adim4'             = 'If an error is found, a 24-digit Failure ID is shown; take a photo of it with your phone.'
    'marka_testi.hp_adim5'             = 'Press Esc to stop the test.'
    'marka_testi.hp_oneri'             = 'System Tests > Quick Test.'

    # Dell / Alienware
    'marka_testi.dell_arac'            = 'SupportAssist Pre-boot System Performance Check (ePSA)'
    'marka_testi.dell_adim1'           = 'While the Dell logo is shown, press F12 repeatedly (One-Time Boot Menu).'
    'marka_testi.dell_adim2'           = 'Select "Diagnostics" from the list; the quick test starts automatically.'
    'marka_testi.dell_adim3'           = 'Answer the on-screen questions (display, fan, etc.); you can switch to the Advanced tests if you like.'
    'marka_testi.dell_adim4'           = 'If there is an error, take a photo of the error code and the validation code with your phone.'
    'marka_testi.dell_oneri'           = 'Quick test (starts automatically).'
    'marka_testi.dell_not1'            = 'On some Latitude models diagnostics can also be opened with a power button combination; F12 is the most common way.'

    # ASUS
    'marka_testi.asus_arac'            = 'ASUS System Diagnostics (inside the UEFI BIOS) / MyASUS'
    'marka_testi.asus_tus'             = 'F2 (or Esc > Enter Setup)'
    'marka_testi.asus_adim1'           = 'At startup, press F2 repeatedly (or Esc > "Enter Setup") to enter the UEFI BIOS.'
    'marka_testi.asus_adim2'           = 'Select "System Diagnostics" on consumer models; F5 / "ADT" on business models; F7 > Advanced > "ASUS System Diagnostics" on gaming models.'
    'marka_testi.asus_adim3'           = 'Run the quick tests (SSD, memory, fan, power) first.'
    'marka_testi.asus_oneri'           = 'Quick tests (SSD, memory, fan, power).'
    'marka_testi.asus_not1'            = 'This menu is usually available on Intel 12th gen / AMD Ryzen 6000 and newer models.'
    'marka_testi.asus_not2'            = 'Otherwise no restart is needed: in Windows, use MyASUS > System Diagnosis > Hardware Check (one-click diagnosis).'

    # Huawei
    'marka_testi.huawei_arac'          = 'HUAWEI built-in diagnostics (F10 recovery screen > Diagnosis)'
    'marka_testi.huawei_adim1'         = 'Keep only the charger connected (unplug other peripherals).'
    'marka_testi.huawei_adim2'         = 'Press the power button and immediately hold F10; the HUAWEI recovery screen opens.'
    'marka_testi.huawei_adim3'         = 'After a short pre-check the "Diagnosis" option becomes available; click it, then click "Start" at the top right.'
    'marka_testi.huawei_adim4'         = 'When the counter at the top left reaches 100, the top right shows "Complete" = no problems found, or "Error" = possible hardware fault.'
    'marka_testi.huawei_adim5'         = 'Take a photo of the result with your phone; return to Windows with "Back" > "Continue".'
    'marka_testi.huawei_oneri'         = 'Diagnosis > Start (single test).'
    'marka_testi.huawei_not1'          = 'IMPORTANT: Do NOT press "Recovery" – it restores factory settings and erases the data on the device.'

    # Honor
    'marka_testi.honor_arac'           = 'Built-in diagnostics (similar to Huawei, depending on model)'
    'marka_testi.honor_tus'            = 'F10 (usually)'
    'marka_testi.honor_adim1'          = 'Keep only the charger connected.'
    'marka_testi.honor_adim2'          = 'Press the power button and immediately hold F10; the recovery/diagnostics screen may open.'
    'marka_testi.honor_adim3'          = 'If a "Diagnosis" option is shown, select it and start the test.'
    'marka_testi.honor_oneri'          = 'Single test, if the Diagnosis option is available.'
    'marka_testi.honor_not1'           = 'IMPORTANT: Do NOT press "Recovery" or factory reset options – data will be erased.'
    'marka_testi.honor_not2'           = 'If it does not open, the Honor PC Manager app in Windows may offer a hardware check.'

    # Samsung
    'marka_testi.samsung_tus'          = 'F5 (or F2 > Advanced > PC UEFI Diagnostics)'
    'marka_testi.samsung_adim1'        = 'After pressing the power button, press F5 repeatedly before the Samsung logo appears; PC Diagnostics opens.'
    'marka_testi.samsung_adim2'        = 'If it does not open, press F2 to enter the BIOS > Advanced > "PC UEFI Diagnostics".'
    'marka_testi.samsung_adim3'        = 'Select "Test all"; failed items are marked in orange.'
    'marka_testi.samsung_not1'         = 'Older models may not have this menu; the Samsung PC Diagnostics app in Windows can be used.'

    # Microsoft Surface
    'marka_testi.surface_tus'          = '(UEFI: Volume Up + Power while off)'
    'marka_testi.surface_adim1'        = 'The Surface UEFI screen (hold Volume Up and press Power while the device is off) usually shows only settings and hardware info; there is no built-in hardware test.'
    'marka_testi.surface_adim2'        = 'For a hardware test, Microsoft''s "Surface Diagnostic Toolkit" app is used (requires a download).'
    'marka_testi.surface_adim3'        = 'Device info and warranty status can be checked in the "Surface" app in Windows.'

    # Apple
    'marka_testi.apple_marka'          = 'Apple (Windows via Boot Camp)'
    'marka_testi.apple_tus'            = 'D (hold)'
    'marka_testi.apple_adim1'          = 'On Intel-based Mac hardware only: hold the D key while restarting.'
    'marka_testi.apple_adim2'          = 'Apple Diagnostics runs automatically and shows a reference code at the end.'
    'marka_testi.apple_adim3'          = 'Take a photo of the reference code with your phone.'
    'marka_testi.apple_oneri'          = 'Apple Diagnostics (automatic).'
    'marka_testi.apple_not1'           = 'If Windows is selected at startup, you may need to choose the disk with the Option key.'

    # Fujitsu
    'marka_testi.fujitsu_arac'         = 'Fujitsu Diagnostic Program (Boot Menu)'
    'marka_testi.fujitsu_adim1'        = 'While the FUJITSU logo is shown, press F12 repeatedly; the Boot Menu opens.'
    'marka_testi.fujitsu_adim2'        = 'Select "Diagnostic Program" from the list.'
    'marka_testi.fujitsu_adim3'        = 'The hardware check runs; when it finishes, take a photo of the result and note any error code.'
    'marka_testi.fujitsu_oneri'        = 'Diagnostic Program (single test).'
    'marka_testi.fujitsu_not1'         = 'If the menu does not appear on the first try, restart and press F12 several times.'

    # Toshiba / Dynabook
    'marka_testi.dynabook_adim1'       = 'Search for "PC Diagnostic Tool" in the Start menu (if installed).'
    'marka_testi.dynabook_adim2'       = 'Select the components to test and start the test (Start Diagnostic).'
    'marka_testi.dynabook_oneri'       = 'All components.'
    'marka_testi.dynabook_not1'        = 'This app may not be installed on newer Dynabook models.'

    # Acer
    'marka_testi.acer_adim1'           = 'Most Acer models do not appear to have a built-in hardware test that runs at startup.'
    'marka_testi.acer_adim2'           = 'If the Acer Care Center app (AcerSense on newer models) is installed in Windows, run its "Checkup" section.'

    # MSI
    'marka_testi.msi_adim1'            = 'MSI laptops usually do not have a built-in hardware test that runs at startup.'
    'marka_testi.msi_adim2'            = 'If MSI Center (Dragon Center on older models) is installed in Windows, check the diagnostic tools in its Support section.'

    # Brands without a known tool (Medion, Xiaomi, Casper, Monster)
    'marka_testi.yok_arac'             = '(no known built-in diagnostic tool)'
    'marka_testi.yok_adim1'            = 'No built-in hardware diagnostic tool is known for this brand.'
    'marka_testi.yok_adim2'            = 'This toolkit''s own tests (disk, battery, RAM, stress test) largely cover this gap.'
    'marka_testi.yok_oneri'            = 'The toolkit''s own tests.'
    'marka_testi.yok_not1'             = 'Optionally, enter the BIOS (usually F2 or Del) and check that the disk, memory and battery are detected.'

    # Unknown brand (general guidance)
    'marka_testi.genel_marka'          = 'Unknown brand'
    'marka_testi.genel_arac'           = 'Manufacturer''s built-in diagnostics (if any)'
    'marka_testi.genel_adim1'          = 'Watch for the keys shown on screen at startup; {0}.'
    'marka_testi.genel_adim2'          = 'If the boot menu (usually F12 or Esc) has a "Diagnostics" option, select it.'
    'marka_testi.genel_adim3'          = 'Otherwise, check whether the BIOS (usually F2 or Del) has a section called "Diagnostics".'
    'marka_testi.genel_adim4'          = 'Take a photo of the test result screen with your phone.'
    'marka_testi.genel_oneri'          = 'Quick test, if available.'
    'marka_testi.genel_not1'           = 'Do NOT press "Recovery", "Reset" or factory reset options – data may be erased.'
}
