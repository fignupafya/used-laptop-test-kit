# =====================================================================
#  sistem_bilgisi.ps1  -  Donanim / Windows / garanti bilgileri
#  Metinler: _sistem\dil\sistem_bilgisi.<dil>.psd1  (T 'sistem_bilgisi.*')
# =====================================================================

function Get-CihazKimligi {
    # Rapor klasoru adi icin hizli uretici/model okumasi
    $uretici = ''; $model = ''
    try {
        $cs  = Get-CimGuvenli 'Win32_ComputerSystem' | Select-Object -First 1
        $csp = Get-CimGuvenli 'Win32_ComputerSystemProduct' | Select-Object -First 1
        if ($cs) { $uretici = Get-Temiz $cs.Manufacturer; $model = Get-Temiz $cs.Model }
        if ($csp) {
            $v = Get-Temiz $csp.Version
            # Lenovo'da asil urun adi "Version" alanindadir (Model alani makine tipidir)
            if ($v -and $uretici -match 'LENOVO') { $model = $v }
        }
    } catch { }
    if (-not $uretici) { $uretici = T 'sistem_bilgisi.bilinmeyen' }
    if (-not $model) { $model = T 'sistem_bilgisi.cihaz' }
    return @{ Uretici = $uretici; Model = $model }
}

function Get-GarantiAdresi {
    param([string]$Uretici, [string]$Seri)
    $u = ([string]$Uretici).ToUpperInvariant()
    if ($u -match 'LENOVO')                 { return 'https://pcsupport.lenovo.com/' }
    if ($u -match 'DELL|ALIENWARE')         { return 'https://www.dell.com/support/home/' }
    if ($u -match '^HP|HEWLETT')            { return 'https://support.hp.com/checkwarranty' }
    if ($u -match 'ASUS')                   { return 'https://www.asus.com/support/warranty-status-inquiry/' }
    if ($u -match 'ACER')                   { return 'https://www.acer.com/support/' }
    if ($u -match 'MICRO-STAR|MSI')         { return 'https://www.msi.com/support/' }
    if ($u -match 'APPLE')                  { return 'https://checkcoverage.apple.com/' }
    if ($u -match 'MICROSOFT')              { return 'https://mybusinessservice.surface.com/' }
    if ($u -match 'SAMSUNG')                { return 'https://www.samsung.com/tr/support/' }
    if ($u -match 'TOSHIBA|DYNABOOK')       { return 'https://support.dynabook.com/' }
    if ($u -match 'HUAWEI')                 { return 'https://consumer.huawei.com/tr/support/warranty-query/' }
    if ($u -match 'CASPER')                 { return 'https://www.casper.com.tr/' }
    if ($u -match 'MONSTER')                { return 'https://www.monsternotebook.com.tr/' }
    if ($u -match 'GIGABYTE|AORUS')         { return 'https://www.gigabyte.com/Support' }
    if ($u -match 'RAZER')                  { return 'https://mysupport.razer.com/' }
    if ($u -match 'LG ')                    { return 'https://www.lg.com/tr/destek' }
    return ''
}

function Get-BellekTipi {
    param([int]$Kod)
    switch ($Kod) {
        20 { 'DDR' } 21 { 'DDR2' } 24 { 'DDR3' } 26 { 'DDR4' } 27 { 'LPDDR' } 28 { 'LPDDR2' }
        29 { 'LPDDR3' } 30 { 'LPDDR4' } 34 { 'DDR5' } 35 { 'LPDDR5' } default { '' }
    }
}

function Format-SbTarih {
    # WMI tarihini etkin dilin bicim ve kulturuyle yazar (TR: gg.aa.yyyy). Olmazsa ''.
    param($Deger)
    try { if ($Deger) { return ([datetime]$Deger).ToString((T 'sistem_bilgisi.tarih_bicimi'), $global:TT_Kultur) } } catch { }
    return ''
}

function Invoke-SistemBilgisi {
    $adim = T 'sistem_bilgisi.adim'
    $okunamadi = '(' + (T 'sistem_bilgisi.okunamadi') + ')'

    $cs   = Get-CimGuvenli 'Win32_ComputerSystem' | Select-Object -First 1
    $csp  = Get-CimGuvenli 'Win32_ComputerSystemProduct' | Select-Object -First 1
    $bios = Get-CimGuvenli 'Win32_BIOS' | Select-Object -First 1
    if (-not $cs -and -not $bios) { throw (T 'sistem_bilgisi.hata_wmi') }

    # --- Uretici / model / seri ---
    $uretici = ''; $model = ''; $surum = ''
    if ($cs)  { $uretici = Get-Temiz $cs.Manufacturer; $model = Get-Temiz $cs.Model }
    if ($csp) { $surum = Get-Temiz $csp.Version }
    $modelGoster = $model
    if ($surum -and $surum -ne $model -and $surum -notmatch '^\d+(\.\d+)*$') { $modelGoster = "$surum ($model)" }
    if (-not $modelGoster) { $modelGoster = $okunamadi }

    $seri = ''
    if ($bios) { $seri = Get-Temiz $bios.SerialNumber }
    if (-not $seri -and $csp) { $seri = Get-Temiz $csp.IdentifyingNumber }
    $global:TT.SeriNo = $seri
    $global:TT.Uretici = $uretici

    $etSeri = T 'sistem_bilgisi.seri_no'
    Write-Bolum (T 'sistem_bilgisi.cihaz')
    Write-Satir (T 'sistem_bilgisi.uretici') ($(if ($uretici) { $uretici } else { $okunamadi }))
    Write-Satir 'Model' $modelGoster
    Write-Satir $etSeri ($(if ($seri) { $seri } else { T 'sistem_bilgisi.seri_biosta_yok' })) 'Yellow'
    Set-Cihaz (T 'sistem_bilgisi.uretici') $uretici
    Set-Cihaz 'Model' $modelGoster
    Set-Cihaz $etSeri $seri

    # --- BIOS ---
    try {
        if ($bios) {
            $bt = Format-SbTarih $bios.ReleaseDate
            $bs = ([string]$bios.SMBIOSBIOSVersion).Trim()
            $btxt = $bs; if ($bt) { $btxt = "$bs  ·  $bt" }
            Write-Satir 'BIOS' $btxt
            Set-Cihaz 'BIOS' $btxt
        }
    } catch { }

    # --- Islemci ---
    Write-Bolum (T 'sistem_bilgisi.bolum_islemci')
    try {
        $cpular = Get-CimGuvenli 'Win32_Processor'
        foreach ($c in $cpular) {
            $ad = (([string]$c.Name) -replace '\s+', ' ').Trim()
            $det = T 'sistem_bilgisi.cekirdek' ([string]$c.NumberOfCores) ([string]$c.NumberOfLogicalProcessors)
            if ([double]$c.MaxClockSpeed -gt 0) { $det += ' · ' + (Format-Sayi ([double]$c.MaxClockSpeed / 1000.0) 2) + ' GHz' }
            Write-Satir (T 'sistem_bilgisi.islemci') $ad
            Write-Not ("                          " + $det)
            Set-Cihaz (T 'sistem_bilgisi.islemci') "$ad ($det)"
        }
    } catch { }

    # --- RAM ---
    try {
        $moduller = Get-CimGuvenli 'Win32_PhysicalMemory'
        $toplam = 0.0
        foreach ($m in $moduller) { $toplam += [double]$m.Capacity }
        if ($toplam -le 0 -and $cs) { $toplam = [double]$cs.TotalPhysicalMemory }
        $toplamGb = [Math]::Round($toplam / 1GB, 0)
        Write-Satir (T 'sistem_bilgisi.toplam_ram') "$toplamGb GB"
        Set-Cihaz (T 'sistem_bilgisi.toplam_ram') "$toplamGb GB"

        # Modul bilgileri. Lehimli tespiti: LPDDR turu (her zaman lehimli) veya lehimli yonga
        # bicim faktoru (Win32 FormFactor 9 = TSOP, 10 = "row of chips", 15 = kalip). 8 = DIMM, 12 = SODIMM takilabilir.
        $moduller = @($moduller)
        $kayitlar = @()
        foreach ($m in $moduller) {
            $kapB = 0.0; try { $kapB = [double]$m.Capacity } catch { }
            $hiz = 0; try { $hiz = [int]$m.ConfiguredClockSpeed } catch { }
            $azHiz = 0; try { $azHiz = [int]$m.Speed } catch { }
            if ($hiz -le 0) { $hiz = $azHiz }
            $tip = ''
            try { $tip = Get-BellekTipi ([int]$m.SMBIOSMemoryType) } catch { }
            $ff = -1; try { if ($null -ne $m.FormFactor) { $ff = [int]$m.FormFactor } } catch { }
            $lehimli = ($tip -like 'LP*') -or ($ff -in 9, 10, 15)
            $yuva = (([string]$m.DeviceLocator).Trim() + ' ' + ([string]$m.BankLabel).Trim()).Trim()
            if (-not $yuva) { $yuva = T 'sistem_bilgisi.yuva_bilinmiyor' }
            $uret = (Get-Temiz $m.Manufacturer)
            $parca = (Get-Temiz $m.PartNumber)
            $ozet = $(if ($kapB -ge 1GB) { "$([Math]::Round($kapB / 1GB, 0)) GB" } elseif ($kapB -gt 0) { "$([Math]::Round($kapB / 1MB, 0)) MB" } else { "? GB" })
            if ($tip) { $ozet += " $tip" }
            if ($hiz -gt 0) {
                $ozet += " · $hiz MT/s"
                if ($azHiz -gt $hiz) { $ozet += ' (' + (T 'sistem_bilgisi.modul_destegi' ([string]$azHiz)) + ')' }
            }
            if ($uret -or $parca) { $ozet += (" · $uret $parca" -replace '\s+', ' ').TrimEnd() }
            if ($lehimli) { $ozet += ' · ' + (T 'sistem_bilgisi.lehimli') }
            $kayitlar += [pscustomobject]@{ Yuva = $yuva; Ozet = $ozet; Lehimli = $lehimli; Lp = ($tip -like 'LP*') }
        }
        $modulMetin = @()
        $esGruplar = @($kayitlar | Group-Object Ozet)
        foreach ($g in $esGruplar) {
            if ($g.Count -gt 2) {
                # Ayni ozellikte cok sayida birim (lehimli LPDDR kanallari vb.): tek satir
                $satirlar = @("$($g.Count) x $($g.Name)")
            } else {
                $satirlar = @($g.Group | ForEach-Object { "$($_.Yuva) : $($_.Ozet)" })
            }
            foreach ($s in $satirlar) {
                $modulMetin += $s
                Write-Not ("    • " + $s)
            }
        }
        $lp = (@($kayitlar | Where-Object { $_.Lp }).Count -gt 0)
        $lehimliSayi = @($kayitlar | Where-Object { $_.Lehimli }).Count
        $takilabilirSayi = $kayitlar.Count - $lehimliSayi
        $tumuLehimli = ($kayitlar.Count -gt 0 -and $lehimliSayi -eq $kayitlar.Count)

        # Yuva sayisi ve azami kapasite (BIOS / SMBIOS bildirimi; bazi laptoplarda hatali olabilir)
        $yuvaSayisi = 0
        $azamiKb = 0.0
        foreach ($d in (Get-CimGuvenli 'Win32_PhysicalMemoryArray')) {
            if ($d.Use -eq 3 -or $null -eq $d.Use) {
                try { $yuvaSayisi += [int]$d.MemoryDevices } catch { }
                $kb = 0.0
                try { if ($null -ne $d.MaxCapacityEx) { $kb = [double]$d.MaxCapacityEx } } catch { }
                if ($kb -le 0) { try { if ($null -ne $d.MaxCapacity) { $kb = [double]$d.MaxCapacity } } catch { } }
                if ($kb -gt 0) { $azamiKb += $kb }
            }
        }
        $dolu = $kayitlar.Count
        $yuvaTxt = ''; $bos = $null
        if ($tumuLehimli) {
            $yuvaTxt = T 'sistem_bilgisi.yuva_yok_lehimli'
        } elseif ($yuvaSayisi -gt 0 -and $dolu -le $yuvaSayisi) {
            $bos = $yuvaSayisi - $dolu
            $yuvaTxt = T 'sistem_bilgisi.yuva_ozet' $yuvaSayisi $dolu $bos
            if ($lehimliSayi -gt 0) { $yuvaTxt += ' (' + (T 'sistem_bilgisi.yuva_lehimli_birim' ([string]$lehimliSayi)) + ')' }
        } else {
            # Yuva sayisi bildirilmiyor veya tutarsiz (dolu > toplam): yalnizca dolu sayisi
            $yuvaTxt = T 'sistem_bilgisi.yuva_guvenilmez' ([string]$dolu)
        }
        Write-Satir (T 'sistem_bilgisi.ram_yuvalari') $yuvaTxt

        $azamiTxt = ''
        $azamiB = $azamiKb * 1KB
        if ($azamiB -ge 1GB -and $azamiB -le 16TB -and $azamiB -ge ($toplam * 0.99)) {
            $azamiTxt = Format-Boyut $azamiB
            Write-Satir (T 'sistem_bilgisi.desteklenen_en_cok') ($azamiTxt + ' (' + (T 'sistem_bilgisi.bios_bildirimi') + ')')
        }

        $notlar = @()
        if ($tumuLehimli -and $lp) { $notlar += T 'sistem_bilgisi.not_lpddr_lehimli' }
        elseif ($tumuLehimli) { $notlar += T 'sistem_bilgisi.not_lehimli' }
        elseif ($null -ne $bos -and $bos -gt 0) { $notlar += T 'sistem_bilgisi.not_bos_yuva' $yuvaSayisi $bos }
        elseif ($null -ne $bos -and $bos -eq 0 -and $takilabilirSayi -gt 0) { $notlar += T 'sistem_bilgisi.not_yuvalar_dolu' }
        if ($azamiTxt -and -not $tumuLehimli) { $notlar += T 'sistem_bilgisi.not_azami' $azamiTxt }
        if (-not $tumuLehimli) { $notlar += T 'sistem_bilgisi.not_yuva_bios' }
        $not = ($notlar -join ' · ')

        Set-Cihaz (T 'sistem_bilgisi.ram_modulleri') ($modulMetin -join ' | ')
        Set-Cihaz (T 'sistem_bilgisi.ram_yuvalari') $yuvaTxt
        $tipler = @($moduller | ForEach-Object { try { Get-BellekTipi ([int]$_.SMBIOSMemoryType) } catch { '' } } | Where-Object { $_ } | Select-Object -Unique)
        $ramDeger = "RAM $toplamGb GB"
        if ($tipler.Count -gt 0) { $ramDeger += ' ' + ($tipler -join '/') }
        if ($tumuLehimli) { $ramDeger += ' (' + (T 'sistem_bilgisi.anakarta_lehimli') + ')' }
        else {
            $ramDeger += ' · ' + (T 'sistem_bilgisi.ram_modul_sayisi' ([string]$dolu))
            if ($null -ne $bos) {
                if ($bos -gt 0) { $ramDeger += ' · ' + (T 'sistem_bilgisi.ram_bos_yuva' $yuvaSayisi $bos) } else { $ramDeger += ' · ' + (T 'sistem_bilgisi.ram_yuvalar_dolu' ([string]$yuvaSayisi)) }
            }
        }
        Add-Sonuc -Adim (T 'sistem_bilgisi.adim_ram') -Durum 'BILGI' -Deger $ramDeger -Not $not
    } catch { }

    # --- Ekran karti / ekran ---
    Write-Bolum (T 'sistem_bilgisi.bolum_ekran')
    try {
        $gpular = Get-CimGuvenli 'Win32_VideoController'
        $gpuAd = @()
        $cozunurluk = @()
        foreach ($g in $gpular) {
            $ad = ([string]$g.Name).Trim()
            if (-not $ad) { continue }
            $gpuAd += $ad
            Write-Satir (T 'sistem_bilgisi.ekran_karti') $ad
            if ($g.DriverVersion) { Write-Not ("                          " + (T 'sistem_bilgisi.surucu' ([string]$g.DriverVersion))) }
            if ($g.CurrentHorizontalResolution) {
                $r = "$($g.CurrentHorizontalResolution) x $($g.CurrentVerticalResolution)"
                if ($g.CurrentRefreshRate) { $r += " @ $($g.CurrentRefreshRate) Hz" }
                $cozunurluk += $r
            }
        }
        Set-Cihaz (T 'sistem_bilgisi.ekran_karti') ($gpuAd -join ' | ')
        if ($cozunurluk.Count -gt 0) {
            Write-Satir (T 'sistem_bilgisi.cozunurluk') ($cozunurluk -join ' | ')
            Set-Cihaz (T 'sistem_bilgisi.ekran_cozunurlugu') ($cozunurluk -join ' | ')
        }
    } catch { }

    try {
        $monitorler = Get-CimGuvenli 'WmiMonitorID' 'root\wmi'
        $boyutlar = Get-CimGuvenli 'WmiMonitorBasicDisplayParams' 'root\wmi'
        $panel = @()
        foreach ($mon in $monitorler) {
            $ad = ''; $ur = ''
            try { $ad = (-join ($mon.UserFriendlyName | Where-Object { $_ -gt 0 } | ForEach-Object { [char]$_ })).Trim() } catch { }
            try { $ur = (-join ($mon.ManufacturerName | Where-Object { $_ -gt 0 } | ForEach-Object { [char]$_ })).Trim() } catch { }
            $inc = ''
            try {
                $b = $boyutlar | Where-Object { $_.InstanceName -eq $mon.InstanceName } | Select-Object -First 1
                if ($b -and $b.MaxHorizontalImageSize -gt 0) {
                    $d = [Math]::Sqrt([Math]::Pow($b.MaxHorizontalImageSize, 2) + [Math]::Pow($b.MaxVerticalImageSize, 2)) / 2.54
                    $inc = (Format-Sayi $d 1) + '"'
                }
            } catch { }
            $t = (($ur + ' ' + $ad).Trim() + ' ' + $inc).Trim()
            if ($t) { $panel += $t }
        }
        if ($panel.Count -gt 0) {
            Write-Satir (T 'sistem_bilgisi.ekran_paneli') ($panel -join ' | ')
            Set-Cihaz (T 'sistem_bilgisi.ekran_paneli') ($panel -join ' | ')
        }
    } catch { }

    # --- Diskler (ozet) ---
    Write-Bolum (T 'sistem_bilgisi.diskler')
    try {
        $diskOzet = @()
        foreach ($d in @(Get-DepolamaDiskleri)) {
            $t = "$($d.Ad) · $(Format-Boyut $d.Boyut) · $(Get-DiskTuru $d) · $(Get-BusAdi $d.Bus)"
            if (Get-DiskHaricSebebi $d) { $t += ' (' + (T 'sistem_bilgisi.harici_cikarilabilir') + ')' }
            $diskOzet += $t
            Write-Satir 'Disk' $t
        }
        if ($diskOzet.Count -eq 0) { Write-Satir 'Disk' $okunamadi }
        Set-Cihaz (T 'sistem_bilgisi.diskler') ($diskOzet -join ' | ')
    } catch { }

    # --- Windows ---
    Write-Bolum 'Windows'
    try {
        $os = Get-CimGuvenli 'Win32_OperatingSystem' | Select-Object -First 1
        $w = "$($global:TT.WinAd) $($global:TT.WinSurum)"
        if ($os -and $os.Caption) { $w = "$($os.Caption) $($global:TT.WinSurum)" }
        $w = ((T 'sistem_bilgisi.windows_surum' $w ([string]$global:TT.Derleme) ([string]$global:TT.Mimari)) -replace '\s+', ' ').Trim()
        Write-Satir (T 'sistem_bilgisi.surum') $w
        Set-Cihaz 'Windows' $w
        if ($os) {
            $kur = Format-SbTarih $os.InstallDate
            if ($kur) {
                Write-Satir (T 'sistem_bilgisi.kurulum_tarihi') $kur
                Set-Cihaz (T 'sistem_bilgisi.windows_kurulum_tarihi') $kur
            }
        }
    } catch { }

    # Etkinlestirme durumu
    try {
        $adimEtk = T 'sistem_bilgisi.adim_etkinlestirme'
        $etEtk = T 'sistem_bilgisi.etkinlestirme'
        Write-Renkli ('    ' + (T 'sistem_bilgisi.etkinlestirme_sorgu')) 'DarkGray'
        $lis = Get-CimGuvenli 'SoftwareLicensingProduct' 'root\cimv2' "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ZamanAsimiSn 45
        $lis = @($lis | Where-Object { $_.Name -match 'Windows' })
        if ($lis.Count -eq 0) {
            Add-Sonuc -Adim $adimEtk -Durum 'BILGI' -Deger (T 'sistem_bilgisi.etkinlestirme_okunamadi')
            Set-Cihaz $etEtk (T 'sistem_bilgisi.okunamadi')
        } else {
            $l = $lis | Sort-Object LicenseStatus | Select-Object -First 1
            $ls = [int]$l.LicenseStatus
            $txt = ''
            if ($ls -ge 0 -and $ls -le 6) { $txt = T ('sistem_bilgisi.lisans_' + $ls) }
            if (-not $txt) { $txt = T 'sistem_bilgisi.lisans_durum' ([string]$ls) }
            $kanal = ''
            try { if ($l.ProductKeyChannel) { $kanal = ' · ' + (T 'sistem_bilgisi.kanal' ([string]$l.ProductKeyChannel)) } } catch { }
            if ($ls -eq 1) { Add-Sonuc -Adim $adimEtk -Durum 'IYI' -Deger (T 'sistem_bilgisi.windows_etkin' "$txt$kanal") }
            else           { Add-Sonuc -Adim $adimEtk -Durum 'DIKKAT' -Deger ($adimEtk + ': ' + "$txt$kanal") }
            Set-Cihaz $etEtk "$txt$kanal"
        }
        $svc = Get-CimGuvenli 'SoftwareLicensingService' | Select-Object -First 1
        if ($svc -and $svc.OA3xOriginalProductKey) {
            $ac = ''
            if ($svc.OA3xOriginalProductKeyDescription) { $ac = " ($($svc.OA3xOriginalProductKeyDescription))" }
            Write-Not ((T 'sistem_bilgisi.oem_anahtar') + $ac)
            Set-Cihaz (T 'sistem_bilgisi.bios_oem_lisansi') ((T 'sistem_bilgisi.mevcut') + $ac)
        }
    } catch { }

    # Kurumsal yonetim (Azure AD / domain): yalnizca cihaz bilgisi alanina yazilir.
    # Degerlendirme (sonuc satiri) guvenlik.ps1'deki 'Kurumsal kayıt' kontrolundedir.
    try {
        # dsregcmd anahtarlari (AzureAdJoined : YES/NO) dile gore degismez; yine de satirlar
        # bulunamazsa cikti "okunamadi" sayilir ve yalnizca WMI'daki domain bilgisi kullanilir.
        $ds = @(Invoke-Yerel -Komut 'dsregcmd.exe' -Argumanlar @('/status') -ZamanAsimiSn 20)
        $dsGecerli = (@($ds -match '^\s*AzureAdJoined\s*:\s*(YES|NO)\s*$').Count -gt 0)
        if (-not $dsGecerli) { $ds = @() }
        $aad = ($ds -match '^\s*AzureAdJoined\s*:\s*YES').Count -gt 0
        $dom = ($ds -match '^\s*DomainJoined\s*:\s*YES').Count -gt 0
        $ent = ($ds -match '^\s*EnterpriseJoined\s*:\s*YES').Count -gt 0
        if ($cs -and $cs.PartOfDomain -eq $true) { $dom = $true }
        $adimKurumsal = T 'guvenlik.adim_kurumsal'
        $etKurumsal = T 'sistem_bilgisi.kurumsal_yonetim'
        $bag = @()
        if ($aad) { $bag += 'Azure AD (Entra ID)' }
        if ($dom) { $bag += T 'sistem_bilgisi.etki_alani' }
        if ($ent) { $bag += $adimKurumsal }
        if ($bag.Count -gt 0) {
            Write-Satir $etKurumsal ($bag -join ', ')
            Set-Cihaz $etKurumsal ($bag -join ', ')
        } elseif ($ds.Count -gt 0) {
            Set-Cihaz $etKurumsal (T 'sistem_bilgisi.bagli_degil')
        } else {
            Set-Cihaz $etKurumsal (T 'sistem_bilgisi.okunamadi')
        }
        # Guvenlik modulu yuklenemediyse eski degerlendirme satiri korunur (tek kaynak olsun diye yalnizca bu durumda)
        if (-not (Get-Command Invoke-GuvenlikKontrolu -ErrorAction SilentlyContinue)) {
            if ($bag.Count -gt 0) {
                Add-Sonuc -Adim $adimKurumsal -Durum 'DIKKAT' -Deger (T 'sistem_bilgisi.kurumsal_bagli' ($bag -join ', ')) -Not (T 'sistem_bilgisi.kurumsal_not')
            } elseif ($ds.Count -gt 0) {
                Add-Sonuc -Adim $adimKurumsal -Durum 'IYI' -Deger (T 'sistem_bilgisi.kurumsal_yok')
            }
        }
    } catch { }

    # --- Seri / genel sonuc ---
    if ($seri) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'sistem_bilgisi.ozet_seri' $uretici $modelGoster $seri)
    } else {
        Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger (T 'sistem_bilgisi.ozet_seri_yok' $uretici $modelGoster) -Not (T 'sistem_bilgisi.seri_yok_not')
    }

    # --- Garanti ---
    try {
        $url = Get-GarantiAdresi -Uretici $uretici -Seri $seri
        if ($url) {
            $etAdres = T 'sistem_bilgisi.garanti_adresi'
            Write-Bolum (T 'sistem_bilgisi.bolum_garanti') 'Cyan'
            Write-Satir (T 'sistem_bilgisi.sorgu_adresi') $url 'Cyan'
            Write-Satir $etSeri ($(if ($seri) { $seri } else { '(' + (T 'sistem_bilgisi.yok') + ')' })) 'Yellow'
            Add-Sonuc -Adim (T 'sistem_bilgisi.adim_garanti') -Durum 'BILGI' -Deger ($etAdres + ': ' + $url) -Not ((T 'sistem_bilgisi.garanti_seri') + ': ' + $seri) -Sessiz
            Set-Cihaz $etAdres $url
            $c = Read-EH (T 'sistem_bilgisi.garanti_soru')
            if ($c -eq 'E') {
                try { if ($seri) { Set-Clipboard -Value $seri -ErrorAction Stop; Write-Not (T 'sistem_bilgisi.pano') } } catch { }
                try { Open-Sayfa $url } catch { Write-Rozet 'ATLANDI' (T 'sistem_bilgisi.tarayici_acilamadi' (Get-KisaHata $_)) }
            }
        } else {
            Write-Not (T 'sistem_bilgisi.garanti_yok')
        }
    } catch { }
}
