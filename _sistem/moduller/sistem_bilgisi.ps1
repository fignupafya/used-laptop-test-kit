# =====================================================================
#  sistem_bilgisi.ps1  -  Donanim / Windows / garanti bilgileri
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
    if (-not $uretici) { $uretici = 'Bilinmeyen' }
    if (-not $model) { $model = 'Cihaz' }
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

function Invoke-SistemBilgisi {
    $adim = 'Sistem Bilgisi'

    $cs   = Get-CimGuvenli 'Win32_ComputerSystem' | Select-Object -First 1
    $csp  = Get-CimGuvenli 'Win32_ComputerSystemProduct' | Select-Object -First 1
    $bios = Get-CimGuvenli 'Win32_BIOS' | Select-Object -First 1
    if (-not $cs -and -not $bios) { throw 'WMI bilgisi okunamadı' }

    # --- Uretici / model / seri ---
    $uretici = ''; $model = ''; $surum = ''
    if ($cs)  { $uretici = Get-Temiz $cs.Manufacturer; $model = Get-Temiz $cs.Model }
    if ($csp) { $surum = Get-Temiz $csp.Version }
    $modelGoster = $model
    if ($surum -and $surum -ne $model -and $surum -notmatch '^\d+(\.\d+)*$') { $modelGoster = "$surum ($model)" }
    if (-not $modelGoster) { $modelGoster = '(okunamadı)' }

    $seri = ''
    if ($bios) { $seri = Get-Temiz $bios.SerialNumber }
    if (-not $seri -and $csp) { $seri = Get-Temiz $csp.IdentifyingNumber }
    $global:TT.SeriNo = $seri
    $global:TT.Uretici = $uretici

    Write-Bolum 'Cihaz'
    Write-Satir 'Üretici' ($(if ($uretici) { $uretici } else { '(okunamadı)' }))
    Write-Satir 'Model' $modelGoster
    Write-Satir 'Seri numarası' ($(if ($seri) { $seri } else { '(BIOS''ta kayıtlı değil)' })) 'Yellow'
    Set-Cihaz 'Üretici' $uretici
    Set-Cihaz 'Model' $modelGoster
    Set-Cihaz 'Seri numarası' $seri

    # --- BIOS ---
    try {
        if ($bios) {
            $bt = ''
            try { if ($bios.ReleaseDate) { $bt = ([datetime]$bios.ReleaseDate).ToString('dd.MM.yyyy') } } catch { }
            $bs = ([string]$bios.SMBIOSBIOSVersion).Trim()
            $btxt = $bs; if ($bt) { $btxt = "$bs  ·  $bt" }
            Write-Satir 'BIOS' $btxt
            Set-Cihaz 'BIOS' $btxt
        }
    } catch { }

    # --- Islemci ---
    Write-Bolum 'İşlemci ve Bellek'
    try {
        $cpular = Get-CimGuvenli 'Win32_Processor'
        foreach ($c in $cpular) {
            $ad = (([string]$c.Name) -replace '\s+', ' ').Trim()
            $det = "$($c.NumberOfCores) çekirdek / $($c.NumberOfLogicalProcessors) iş parçacığı"
            if ([double]$c.MaxClockSpeed -gt 0) { $det += ' · ' + (Format-Sayi ([double]$c.MaxClockSpeed / 1000.0) 2) + ' GHz' }
            Write-Satir 'İşlemci' $ad
            Write-Not ("                          " + $det)
            Set-Cihaz 'İşlemci' "$ad ($det)"
        }
    } catch { }

    # --- RAM ---
    try {
        $moduller = Get-CimGuvenli 'Win32_PhysicalMemory'
        $toplam = 0.0
        foreach ($m in $moduller) { $toplam += [double]$m.Capacity }
        if ($toplam -le 0 -and $cs) { $toplam = [double]$cs.TotalPhysicalMemory }
        $toplamGb = [Math]::Round($toplam / 1GB, 0)
        Write-Satir 'Toplam RAM' "$toplamGb GB"
        Set-Cihaz 'Toplam RAM' "$toplamGb GB"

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
            if (-not $yuva) { $yuva = 'Yuva ?' }
            $uret = (Get-Temiz $m.Manufacturer)
            $parca = (Get-Temiz $m.PartNumber)
            $ozet = $(if ($kapB -ge 1GB) { "$([Math]::Round($kapB / 1GB, 0)) GB" } elseif ($kapB -gt 0) { "$([Math]::Round($kapB / 1MB, 0)) MB" } else { "? GB" })
            if ($tip) { $ozet += " $tip" }
            if ($hiz -gt 0) {
                $ozet += " · $hiz MT/s"
                if ($azHiz -gt $hiz) { $ozet += " (modül desteği $azHiz MT/s)" }
            }
            if ($uret -or $parca) { $ozet += (" · $uret $parca" -replace '\s+', ' ').TrimEnd() }
            if ($lehimli) { $ozet += ' · lehimli' }
            $kayitlar += [pscustomobject]@{ Yuva = $yuva; Ozet = $ozet; Lehimli = $lehimli; Lp = ($tip -like 'LP*') }
        }
        $modulMetin = @()
        $esGruplar = @($kayitlar | Group-Object Ozet)
        foreach ($g in $esGruplar) {
            if ($g.Count -gt 2) {
                # Ayni ozellikte cok sayida birim (lehimli LPDDR kanallari vb.): tek satir
                $s = "$($g.Count) x $($g.Name)"
                $modulMetin += $s
                Write-Not ("    • " + $s)
            } else {
                foreach ($k in $g.Group) {
                    $s = "$($k.Yuva) : $($k.Ozet)"
                    $modulMetin += $s
                    Write-Not ("    • " + $s)
                }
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
            $yuvaTxt = 'takılabilir yuva yok (tüm bellek anakarta lehimli)'
        } elseif ($yuvaSayisi -gt 0 -and $dolu -le $yuvaSayisi) {
            $bos = $yuvaSayisi - $dolu
            $yuvaTxt = "toplam $yuvaSayisi · dolu $dolu · boş $bos"
            if ($lehimliSayi -gt 0) { $yuvaTxt += " ($lehimliSayi birim lehimli)" }
        } else {
            # Yuva sayisi bildirilmiyor veya tutarsiz (dolu > toplam): yalnizca dolu sayisi
            $yuvaTxt = "dolu $dolu (toplam yuva sayısı güvenilir okunamadı)"
        }
        Write-Satir 'RAM yuvaları' $yuvaTxt

        $azamiTxt = ''
        $azamiB = $azamiKb * 1KB
        if ($azamiB -ge 1GB -and $azamiB -le 16TB -and $azamiB -ge ($toplam * 0.99)) {
            $azamiTxt = Format-Boyut $azamiB
            Write-Satir 'Desteklenen en çok' ($azamiTxt + ' (BIOS bildirimi)')
        }

        $notlar = @()
        if ($tumuLehimli -and $lp) { $notlar += 'LPDDR bellek anakarta lehimlidir; sonradan yükseltilemez.' }
        elseif ($tumuLehimli) { $notlar += 'Bellek anakarta lehimli görünüyor; sonradan yükseltilemez.' }
        elseif ($null -ne $bos -and $bos -gt 0) { $notlar += "Boş yuva var: RAM yükseltilebilir (BIOS'un bildirdiği $yuvaSayisi yuvadan $bos tanesi boş)." }
        elseif ($null -ne $bos -and $bos -eq 0 -and $takilabilirSayi -gt 0) { $notlar += 'Tüm yuvalar dolu; yükseltme için mevcut modül değiştirilmeli.' }
        if ($azamiTxt -and -not $tumuLehimli) { $notlar += "BIOS'un bildirdiği en yüksek kapasite: $azamiTxt" }
        if (-not $tumuLehimli) { $notlar += 'Yuva sayısı BIOS kaydından okunur; bazı laptoplarda hatalı olabilir ve bir kısım RAM anakarta lehimli olabilir.' }
        $not = ($notlar -join ' · ')

        Set-Cihaz 'RAM modülleri' ($modulMetin -join ' | ')
        Set-Cihaz 'RAM yuvaları' $yuvaTxt
        $tipler = @($moduller | ForEach-Object { try { Get-BellekTipi ([int]$_.SMBIOSMemoryType) } catch { '' } } | Where-Object { $_ } | Select-Object -Unique)
        $ramDeger = "RAM $toplamGb GB"
        if ($tipler.Count -gt 0) { $ramDeger += ' ' + ($tipler -join '/') }
        if ($tumuLehimli) { $ramDeger += ' (anakarta lehimli)' }
        else {
            $ramDeger += ' · ' + $dolu + ' modül'
            if ($null -ne $bos) {
                if ($bos -gt 0) { $ramDeger += " · $yuvaSayisi yuvadan $bos boş (yükseltilebilir)" } else { $ramDeger += " · $yuvaSayisi yuvanın tamamı dolu" }
            }
        }
        Add-Sonuc -Adim 'RAM' -Durum 'BILGI' -Deger $ramDeger -Not $not
    } catch { }

    # --- Ekran karti / ekran ---
    Write-Bolum 'Ekran Kartı ve Ekran'
    try {
        $gpular = Get-CimGuvenli 'Win32_VideoController'
        $gpuAd = @()
        $cozunurluk = @()
        foreach ($g in $gpular) {
            $ad = ([string]$g.Name).Trim()
            if (-not $ad) { continue }
            $gpuAd += $ad
            Write-Satir 'Ekran kartı' $ad
            if ($g.DriverVersion) { Write-Not ("                          sürücü: " + $g.DriverVersion) }
            if ($g.CurrentHorizontalResolution) {
                $r = "$($g.CurrentHorizontalResolution) x $($g.CurrentVerticalResolution)"
                if ($g.CurrentRefreshRate) { $r += " @ $($g.CurrentRefreshRate) Hz" }
                $cozunurluk += $r
            }
        }
        Set-Cihaz 'Ekran kartı' ($gpuAd -join ' | ')
        if ($cozunurluk.Count -gt 0) {
            Write-Satir 'Çözünürlük' ($cozunurluk -join ' | ')
            Set-Cihaz 'Ekran çözünürlüğü' ($cozunurluk -join ' | ')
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
            Write-Satir 'Ekran paneli' ($panel -join ' | ')
            Set-Cihaz 'Ekran paneli' ($panel -join ' | ')
        }
    } catch { }

    # --- Diskler (ozet) ---
    Write-Bolum 'Diskler'
    try {
        $diskOzet = @()
        foreach ($d in @(Get-DepolamaDiskleri)) {
            $t = "$($d.Ad) · $(Format-Boyut $d.Boyut) · $(Get-DiskTuru $d) · $(Get-BusAdi $d.Bus)"
            if (Get-DiskHaricSebebi $d) { $t += ' (harici / çıkarılabilir)' }
            $diskOzet += $t
            Write-Satir 'Disk' $t
        }
        if ($diskOzet.Count -eq 0) { Write-Satir 'Disk' '(okunamadı)' }
        Set-Cihaz 'Diskler' ($diskOzet -join ' | ')
    } catch { }

    # --- Windows ---
    Write-Bolum 'Windows'
    try {
        $os = Get-CimGuvenli 'Win32_OperatingSystem' | Select-Object -First 1
        $w = "$($global:TT.WinAd) $($global:TT.WinSurum)"
        if ($os -and $os.Caption) { $w = "$($os.Caption) $($global:TT.WinSurum)" }
        $w = ("$w (derleme $($global:TT.Derleme), $($global:TT.Mimari))" -replace '\s+', ' ').Trim()
        Write-Satir 'Sürüm' $w
        Set-Cihaz 'Windows' $w
        if ($os) {
            try {
                $kur = ([datetime]$os.InstallDate).ToString('dd.MM.yyyy')
                Write-Satir 'Kurulum tarihi' $kur
                Set-Cihaz 'Windows kurulum tarihi' $kur
            } catch { }
        }
    } catch { }

    # Etkinlestirme durumu
    try {
        Write-Renkli '    Etkinleştirme durumu sorgulanıyor...' 'DarkGray'
        $lis = Get-CimGuvenli 'SoftwareLicensingProduct' 'root\cimv2' "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ZamanAsimiSn 45
        $lis = @($lis | Where-Object { $_.Name -match 'Windows' })
        if ($lis.Count -eq 0) {
            Add-Sonuc -Adim 'Windows etkinleştirme' -Durum 'BILGI' -Deger 'Etkinleştirme durumu okunamadı'
            Set-Cihaz 'Etkinleştirme' 'okunamadı'
        } else {
            $l = $lis | Sort-Object LicenseStatus | Select-Object -First 1
            $durumlar = @{ 0 = 'Lisanssız'; 1 = 'Lisanslı (etkin)'; 2 = 'İlk kullanım süresi'; 3 = 'Ek süre'; 4 = 'Orijinal olmayan ek süre'; 5 = 'Bildirim modu'; 6 = 'Uzatılmış süre' }
            $ls = [int]$l.LicenseStatus
            $txt = $durumlar[$ls]; if (-not $txt) { $txt = "durum $ls" }
            $kanal = ''
            try { if ($l.ProductKeyChannel) { $kanal = " · kanal: $($l.ProductKeyChannel)" } } catch { }
            if ($ls -eq 1) { Add-Sonuc -Adim 'Windows etkinleştirme' -Durum 'IYI' -Deger "Windows etkin: $txt$kanal" }
            else           { Add-Sonuc -Adim 'Windows etkinleştirme' -Durum 'DIKKAT' -Deger "Windows etkinleştirme: $txt$kanal" }
            Set-Cihaz 'Etkinleştirme' "$txt$kanal"
        }
        $svc = Get-CimGuvenli 'SoftwareLicensingService' | Select-Object -First 1
        if ($svc -and $svc.OA3xOriginalProductKey) {
            $ac = ''
            if ($svc.OA3xOriginalProductKeyDescription) { $ac = " ($($svc.OA3xOriginalProductKeyDescription))" }
            Write-Not ("BIOS'ta gömülü Windows lisans anahtarı mevcut" + $ac)
            Set-Cihaz 'BIOS OEM lisansı' ("mevcut" + $ac)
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
        $bag = @()
        if ($aad) { $bag += 'Azure AD (Entra ID)' }
        if ($dom) { $bag += 'Etki alanı (domain)' }
        if ($ent) { $bag += 'Kurumsal kayıt' }
        if ($bag.Count -gt 0) {
            Write-Satir 'Kurumsal yönetim' ($bag -join ', ')
            Set-Cihaz 'Kurumsal yönetim' ($bag -join ', ')
        } elseif ($ds.Count -gt 0) {
            Set-Cihaz 'Kurumsal yönetim' 'bağlı değil'
        } else {
            Set-Cihaz 'Kurumsal yönetim' 'okunamadı'
        }
        # Guvenlik modulu yuklenemediyse eski degerlendirme satiri korunur (tek kaynak olsun diye yalnizca bu durumda)
        if (-not (Get-Command Invoke-GuvenlikKontrolu -ErrorAction SilentlyContinue)) {
            if ($bag.Count -gt 0) {
                Add-Sonuc -Adim 'Kurumsal kayıt' -Durum 'DIKKAT' -Deger ('Cihaz kurumsal dizine bağlı: ' + ($bag -join ', ')) -Not 'Kurumsal kayıtlı cihazlar sıfırlamadan sonra kuruluş hesabı isteyebilir.'
            } elseif ($ds.Count -gt 0) {
                Add-Sonuc -Adim 'Kurumsal kayıt' -Durum 'IYI' -Deger 'Cihaz bir kuruluş dizinine bağlı görünmüyor'
            }
        }
    } catch { }

    # --- Seri / genel sonuc ---
    if ($seri) {
        Add-Sonuc -Adim 'Sistem Bilgisi' -Durum 'BILGI' -Deger "$uretici $modelGoster · seri: $seri"
    } else {
        Add-Sonuc -Adim 'Sistem Bilgisi' -Durum 'DIKKAT' -Deger "$uretici $modelGoster · BIOS'ta seri numarası kayıtlı değil" -Not 'Anakart değişimi sonrasında seri alanı boş kalabilir.'
    }

    # --- Garanti ---
    try {
        $url = Get-GarantiAdresi -Uretici $uretici -Seri $seri
        if ($url) {
            Write-Bolum 'Garanti Sorgusu' 'Cyan'
            Write-Satir 'Sorgu adresi' $url 'Cyan'
            Write-Satir 'Seri numarası' ($(if ($seri) { $seri } else { '(yok)' })) 'Yellow'
            Add-Sonuc -Adim 'Garanti sorgusu' -Durum 'BILGI' -Deger "Garanti sorgu adresi: $url" -Not "Seri: $seri" -Sessiz
            Set-Cihaz 'Garanti sorgu adresi' $url
            $c = Read-EH 'Garanti sayfasını tarayıcıda açayım mı? (seri no panoya kopyalanır)'
            if ($c -eq 'E') {
                try { if ($seri) { Set-Clipboard -Value $seri -ErrorAction Stop; Write-Not 'Seri numarası panoya kopyalandı — sayfada Ctrl+V ile yapıştırabilirsin.' } } catch { }
                try { Open-Sayfa $url } catch { Write-Rozet 'ATLANDI' ('Tarayıcı açılamadı – ' + (Get-KisaHata $_)) }
            }
        } else {
            Write-Not 'Bu üretici için hazır garanti sorgu adresi yok; üreticinin destek sitesinde seri numarasıyla sorgulanabilir.'
        }
    } catch { }
}
