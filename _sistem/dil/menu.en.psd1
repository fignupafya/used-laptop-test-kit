@{
    # ana_menu.ps1 - menu, tours, steps and instructions (English)
    # Instruction lists are arrays (one element per item).

    'menu.pencere_baslik'        = 'Used Laptop Test Tool'

    # Menu
    'menu.cihaz'                 = '   Device: '
    'menu.m1_ac'                 = 'system, security, hardware health + display, keyboard, audio, camera, charging, physical'
    'menu.m2_ac'                 = 'disk speed, RAM test, HDD scan, CPU + GPU load test'
    'menu.m3_ad'                 = 'Brand Hardware Test (optional)'
    'menu.m3_ac'                 = 'the manufacturer''s own hardware test; restarts only with your confirmation'
    'menu.m4_ad'                 = 'Show Report'
    'menu.m4_ac'                 = 'opens the most recent REPORT.html'
    'menu.m5_ad'                 = 'Download / Update Tools'
    'menu.m5_ac'                 = 'downloads missing test tools from their official sites (needs internet)'
    'menu.m6_ad'                 = 'Exit'
    'menu.secim'                 = '  Your choice (1-6): '
    'menu.ana_menu_enter'        = 'Press Enter to return to the main menu...'
    'menu.beklenmeyen'           = 'Unexpected problem – {0}'
    'menu.gorusmek'              = 'Goodbye! Reports are in the raporlar\ folder.'
    'menu.indir_yok'             = 'The tool downloader is not in this copy (_sistem\araclari_indir.ps1); you can download the tools from the official pages listed in the README.'
    'menu.indir_hata'            = 'Tool download could not be completed – {0}'

    # Tour names
    'menu.tur_hizli'             = 'Quick Tour'
    'menu.tur_stres'             = 'Stress Tour'
    'menu.tur_marka'             = 'Brand Hardware Test'
    'menu.tur_oto'               = 'Automatic Test'

    # Compatibility
    'menu.uyumluluk'             = 'Compatibility'
    'menu.uyum_derleme'          = ' (build {0})'
    'menu.uyum_eski_win'         = ' · old Windows 10 version; some measurements may be missing'
    'menu.uyum_arm64'            = 'ARM64 processor: tools that need a hardware driver do not run on this device; those steps are skipped.'
    'menu.uyum_yetki'            = 'Administrator: {0} · S mode: {1}'
    'menu.evet'                  = 'yes'
    'menu.hayir'                 = 'no'
    'menu.acik'                  = 'on'
    'menu.kapali'                = 'off'
    'menu.uyum_smodu'            = ' — .exe tools cannot run; browser pages and Windows measurements are used'
    'menu.uyum_yetkisiz'         = ' — disk S.M.A.R.T. and some measurements are limited'
    'menu.uyum_yetkisiz_not'     = 'For full measurements, start with START.bat and answer "Yes" to the administrator prompt.'
    'menu.uyum_hazir'            = 'Tools ready: {0}'
    'menu.uyum_yonetici_isteyen' = 'Needs administrator rights: {0} (Windows information is used instead)'
    'menu.uyum_uyumsuz'          = 'Not working on this device: {0} (their steps are skipped)'
    'menu.uyum_yok'              = 'Not found: {0} (the araclar folder may be incomplete)'
    'menu.uyum_indir_bilgi'      = 'You can download missing tools with [5] Download / Update Tools in the main menu; the official download pages are listed in the README.'
    'menu.uyum_manifest_yok'     = 'The tool list could not be read (_sistem\araclar.psd1); steps that need tools are skipped.'
    'menu.uyum_ascii'            = 'The console is in limited character mode; some symbols are shown in simplified form.'
    'menu.uyum_eksik_modul'      = 'Program file could not be loaded: {0} (related steps are skipped; check the _sistem\moduller folder)'
    'menu.ozet_yonetici'         = ' · administrator: {0}'
    'menu.ozet_calismayan'       = ' · not working: {0}'
    'menu.ozet_bulunamayan'      = ' · not found: {0}'
    'menu.ozet_eksik_modul'      = ' · module not loaded: {0}'

    # Summary table / report save
    'menu.ozet_baslik'           = ' {0} · SUMMARY '
    'menu.kayit_yok'             = 'No results recorded.'
    'menu.toplam'                = '  Total:   '
    'menu.modul_yok'             = 'program file could not be loaded ({0})'
    'menu.rapor_kaydedildi'      = 'Report saved:'
    'menu.rapor_yazilamadi'      = 'Report could not be written – {0}'
    'menu.rapor_klasoru_yok'     = 'Report folder could not be created – {0}'

    # Page tests
    'menu.sorun_var_mi'          = 'Any problems?'
    'menu.sayfa_acildi'          = 'Test page opened in the browser: {0}'
    'menu.sorun_yok'             = '{0}: no problems observed'
    'menu.kisa_not'              = 'Short note (what did you see?)'
    'menu.sorun_bildirildi'      = '{0}: problem reported by user'
    'menu.kullanici_atladi'      = '{0} – skipped by user'

    # Quick Tour steps
    'menu.adim.sistem'           = 'System Information'
    'menu.adim.guvenlik'         = 'Security'
    'menu.adim.batarya'          = 'Battery'
    'menu.adim.disk'             = 'Disk Health'
    'menu.adim.hata_gecmisi'     = 'Hardware Error History'
    'menu.adim.aygit'            = 'Device Manager'
    'menu.adim.ag'               = 'Wi-Fi and Bluetooth'
    'menu.adim.ekran'            = 'Display'
    'menu.adim.parlaklik'        = 'Screen Brightness'
    'menu.adim.klavye'           = 'Keyboard and Touchpad'
    'menu.adim.ses'              = 'Audio'
    'menu.adim.kamera'           = 'Camera and Microphone'
    'menu.adim.sarj'             = 'Charging Test (plug/unplug adapter)'
    'menu.adim.fiziksel'         = 'Physical Check'

    'menu.ekran.talimat'         = @(
        'Press F11 in the browser for full screen.',
        'Click or press Space to change the colors.',
        'On each color look for dead/stuck pixels, blotches, color defects and light bleeding at the edges.',
        'When done, press F11 to leave full screen and come back to this window.')
    'menu.klavye.talimat'        = @(
        'Press every key one by one; pressed keys are marked on the page.',
        'Try the Fn combinations (volume, brightness, keyboard backlight).',
        'Move the pointer to every corner with the touchpad; try left/right click and two-finger scrolling.',
        'When done, come back to this window.')
    'menu.ses.talimat'           = @(
        'Play the left and right speaker tests; check that the sound comes from the correct side.',
        'Turn the volume up and listen for crackling/rattling.',
        'If there is a headphone jack, try it as well.',
        'When done, come back to this window.')
    'menu.kamera.talimat'        = @(
        'If the browser asks for camera/microphone permission, choose "Allow".',
        'Check that the image is sharp and the microphone level moves when you speak.',
        'When done, come back to this window.')
    'menu.kamera.uygulama_soru'  = 'If the camera did not open on the page, shall I open the Windows Camera app?'
    'menu.kamera.uygulama_yok'   = 'The Camera app could not open (this device may have no camera or no Camera app)'
    'menu.fiziksel.talimat'      = @(
        'Go through the items of the opened checklist one by one.',
        'Check the case, hinges, ports, charging port, screws and labels.',
        'When done, come back to this window.')
    'menu.fiziksel.soru'         = 'Is there any checklist item with a problem?'

    # Stress Tour steps
    'menu.adim.sicaklik'         = 'Temperature Monitoring (HWiNFO)'
    'menu.adim.disk_hizi'        = 'Disk Speed (CrystalDiskMark)'
    'menu.adim.ram'              = 'RAM Test (TestMem5)'
    'menu.adim.hdd'              = 'HDD Surface Scan (Victoria)'
    'menu.adim.yuk'              = 'CPU + GPU Load Test (OCCT + FurMark)'
    'menu.adim.marka'            = 'Brand Hardware Test'

    # Temperature log
    'menu.kayit.ek_ad'           = 'Temperature / load log (every 5 s)'
    'menu.kayit.basladi'         = 'Background CPU load / temperature logging started (sicaklik_log.csv).'
    'menu.kayit.baslatilamadi'   = 'Temperature logging could not start – {0}'
    'menu.kayit.adim'            = 'Load log'
    'menu.kayit.olcum'           = 'Log: {0} samples'
    'menu.kayit.cpu_yuk'         = ' · peak CPU load {0}%'
    'menu.kayit.gpu_yuk'         = ' · peak GPU load {0}%'
    'menu.kayit.hiz_dustu'       = ' · processor speed under load dropped to {0}% of base speed{1}'
    'menu.kayit.hiz_iyi'         = ' · processor speed under load was {0}% of base speed{1}'
    'menu.kayit.not_dustu'       = 'Under sustained load the processor ran clearly below its base speed; this may be heat-related slowdown (throttling). The fan and air vents should be checked.'
    'menu.kayit.not_iyi'         = 'Under sustained load the processor did not drop below its base speed (100 = base speed, above = turbo).'
    'menu.kayit.not_yetersiz'    = 'Not enough samples under load; processor speed could not be evaluated.'
    'menu.kayit.acpi_sabit'      = 'This device''s ACPI temperature sensor reports a constant value (not the real CPU temperature); it was ignored. Use the OCCT/HWiNFO readings for temperatures.'
    'menu.kayit.acpi_max'        = 'Peak ACPI zone temperature {0} °C (approximate; on most devices lower than the CPU core temperature).'
    'menu.kayit.ayrinti'         = 'Details: sicaklik_log.csv'

    # HWiNFO
    'menu.hw.adaptor_yok'        = 'The adapter is not plugged in; plugging in the charger is recommended for the load tests.'
    'menu.hw.yedek_occt'         = 'In the load test step you will read the temperatures from OCCT''s own monitoring panel.'
    'menu.hw.yedek_kayit'        = 'In this tour temperatures are limited to the background log.'
    'menu.hw.talimat'            = @(
        'If a small HWiNFO window appears, tick "Sensors-only" and press "Start".',
        'The temperature table (sensor window) then opens; this can take a few seconds.',
        'The sensor table is the large window listing temperature / voltage / fan values row by row; the values update every second.',
        'AFTER the table has opened, come back here and press Enter. Keep the table open during the tour.')
    'menu.hw.enter'              = 'Press Enter once the sensor table is open...'
    'menu.hw.acildi'             = 'HWiNFO sensor monitoring opened'
    'menu.hw.acik_degil'         = 'HWiNFO is not open (it can close with some graphics drivers). That is fine.'
    'menu.hw.acilmadi_occt'      = 'HWiNFO did not open; temperatures will be read from the OCCT monitoring panel'
    'menu.hw.acilmadi_kayit'     = 'HWiNFO did not open; temperature monitoring is limited to the background log'
    'menu.hw.kapatabilirsin'     = 'You can close the HWiNFO window now.'

    # Disk speed
    'menu.dh.adim'               = 'Disk speed'
    'menu.dh.talimat'            = @(
        'Set the count at the top left to 1 and the size to 1GiB; choose the Windows disk (C:) in the list at the top right.',
        'Press the "All" button at the top left and wait for all tests to finish.',
        'When the test is done all 4 rows are filled and the top-left button reads ''All'' again (it reads ''Stop'' while testing).',
        'Enter the Read and Write values of the first row (SEQ1M Q8T1).',
        'When the test is done (the button reads ''All'' again), come back here and press Enter; I will ask for the values next.')
    'menu.test_bitince_enter'    = 'Press Enter when the test is done...'
    'menu.dh.erken'              = 'Disk speed – CrystalDiskMark closed unexpectedly'
    'menu.dh.kapandi'            = 'CrystalDiskMark closed; enter the values if you noted them, otherwise leave them empty.'
    'menu.dh.gir'                = 'Enter the Read and Write values of the first row (SEQ1M Q8T1).'
    'menu.dh.okuma_soru'         = 'SEQ1M Q8T1 Read (MB/s)'
    'menu.dh.yazma_soru'         = 'SEQ1M Q8T1 Write (MB/s)'
    'menu.dh.referans'           = 'Rough reference: NVMe SSD usually above 1500 MB/s · SATA SSD ~500 MB/s · HDD ~100 MB/s'
    'menu.dh.girilmedi'          = 'No disk speed value entered'
    'menu.dh.sonuc'              = 'SEQ1M Q8T1 read {0} · write {1}'

    # RAM test
    'menu.ram.adim'              = 'RAM test'
    'menu.ram.talimat'           = @(
        'Close other programs (especially the browser); HWiNFO may stay open.',
        'TestMem5 starts on its own with the default settings; if it does not, press "Start".',
        'While testing, the test number advances and the timer counts up; watch the "Errors" counter.',
        'When the test finishes the timer stops and completion is reported. This can take a long time depending on the device; close the window if you want to stop earlier.',
        'Note the error count, close the TestMem5 window, then come back here and press Enter.')
    'menu.ram.erken'             = 'RAM test – TestMem5 closed unexpectedly'
    'menu.ram.soru'              = 'Is the error count 0?'
    'menu.ram.iyi'               = 'No errors in the RAM test (TestMem5)'
    'menu.ram.not_soru'          = 'Error count / note'
    'menu.ram.hata'              = 'Errors found in the RAM test (TestMem5)'
    'menu.ram.atlandi'           = 'RAM test – skipped by user'

    # HDD scan
    'menu.hdd.adim'              = 'HDD surface scan'
    'menu.hdd.yok'               = 'No internal HDD, skipped (only SSD / eMMC detected)'
    'menu.hdd.talimat'           = @(
        'Select the internal HDD in the list at the top right.',
        'Go to the "Tests" tab and start the scan with "Scan" (read); let it run for a few minutes.',
        'Watch the red / blue (very slow or unreadable) block counts, then stop with "Stop".',
        'While scanning the button reads "Stop"; once stopped it reads "Scan" again — that shows the scan has stopped.',
        'Do NOT use the write/erase options (Write, Erase, Refresh).',
        'After the scan has stopped, come back here and press Enter.')
    'menu.hdd.enter'             = 'Press Enter after stopping the scan...'
    'menu.hdd.erken'             = 'HDD scan – Victoria closed unexpectedly'
    'menu.hdd.soru'              = 'Did you see red or blue blocks?'
    'menu.hdd.iyi'               = 'No red/blue blocks in the scanned area'
    'menu.hdd.not_soru'          = 'How many blocks / note'
    'menu.hdd.hata'              = 'Red/blue blocks found in the scanned area'
    'menu.hdd.atlandi'           = 'HDD scan – skipped by user'

    # Load test
    'menu.yuk.adim'              = 'Load test'
    'menu.yuk.occt'              = 'OCCT: select the "CPU" test and start it (Start / play button). While testing the button turns into a Stop button.'
    'menu.yuk.furmark'           = 'FurMark: start a stress test in windowed mode (full screen off); a window with a spinning ring opens.'
    'menu.yuk.calismiyor'        = 'Load test tools do not run on this device; step skipped'
    'menu.yuk.baslatilamadi'     = 'load test tools could not start'
    'menu.yuk.ikisi'             = 'Both tests run AT THE SAME TIME: start OCCT first, then FurMark right after (do not wait for one to finish).'
    'menu.yuk.izle_hwinfo'       = 'Run them together for about 5 minutes; watch the CPU and GPU "Maximum" temperatures in HWiNFO.'
    'menu.yuk.izle_occt'         = 'Run them together for about 5 minutes; watch the peak CPU and GPU temperatures in OCCT''s monitoring panel on the right.'
    'menu.yuk.izle_yok'          = 'Run for about 5 minutes; if you can see a temperature value anywhere, note the highest value.'
    'menu.yuk.gozle'             = 'Watch for fan noise, sudden performance drops (throttling), freezes, shutdowns or blue screens.'
    'menu.yuk.durdur'            = 'When the time is up, stop the tests: press Stop in OCCT (the button turns back into a start icon) and close FurMark''s render window.'
    'menu.yuk.don'               = 'After the tests have stopped, come back here and press Enter.'
    'menu.yuk.enter'             = 'Press Enter after stopping the test...'
    'menu.yuk.ve'                = ' and '
    'menu.yuk.kapandi_not'       = 'If the tools closed without you closing them, you can answer "Y" to the "freeze, crash or shutdown" question below.'
    'menu.yuk.cpu_soru'          = 'Peak CPU temperature (°C)'
    'menu.yuk.gpu_soru'          = 'Peak GPU temperature (°C)'
    'menu.yuk.kararlilik_soru'   = 'Was there a freeze, crash or shutdown during the test?'
    'menu.yuk.ne_oldu'           = 'What happened?'
    'menu.yuk.kararlilik'        = 'Load test stability'
    'menu.yuk.kararsiz'          = 'Freeze/crash/shutdown reported during the load test'
    'menu.yuk.kararli'           = 'No freeze/crash during the load test'
    'menu.yuk.kararlilik_atlandi' = 'Stability question skipped'
    'menu.yuk.cpu_adim'          = 'CPU temperature'
    'menu.yuk.gpu_adim'          = 'GPU temperature'
    'menu.yuk.cpu_sonuc'         = 'Peak CPU temperature under load {0} °C (threshold: {1})'
    'menu.yuk.gpu_sonuc'         = 'Peak GPU temperature under load {0} °C (threshold: {1})'
    'menu.yuk.cpu_girilmedi'     = 'No CPU temperature entered'
    'menu.yuk.gpu_girilmedi'     = 'No GPU temperature entered'
    'menu.yuk.kapat_soru'        = 'Shall I close the OCCT and FurMark windows?'
    'menu.yuk.kapatildi'         = 'Load test tools closed.'
    'menu.yuk.elle_kapat'        = 'Remember to close OCCT and FurMark yourself.'
}
