# =====================================================================
#  marka_testi.ps1  -  Marka donanim testi (istege bagli)
#  Ureticinin kendi on yukleme (UEFI) donanim tanilama aracini bulur,
#  adim adim talimat verir, istenirse yeniden baslatir ve sonucu elle
#  kaydetmeye yardim eder.
#  Disari acilan fonksiyonlar:
#     Invoke-MarkaTesti        - etkilesimli rehberli akis
#     Add-MarkaTestiSonucu     - marka testi sonucunu elle kaydetme
#  Yardimci: Get-MarkaCihaz, Get-MarkaTanilama, Test-UefiAygitYazilimi,
#            Show-MarkaTalimati, Read-MarkaSecim, Invoke-MarkaYenidenBaslat
#  Metinler: _sistem\dil\marka_testi.<dil>.psd1 (T 'marka_testi.<anahtar>')
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
#  Not: $global:TT_MarkaDeneme = $true ise yeniden baslatma komutu
#       CALISTIRILMAZ, yalnizca ekrana yazilir (gelistirme / test icin).
# =====================================================================

Set-StrictMode -Off

# ---------------------------------------------------------------------
#  Metin yardimcilari
# ---------------------------------------------------------------------
function Get-MarkaMetin {
    # Kisa anahtar listesi -> metin dizisi ('marka_testi.' oneki eklenir).
    # '!' ile baslayan anahtar uyari notudur: metnin basina '! ' konur (ekranda sari gosterilir).
    param([string[]]$Anahtarlar)
    $l = @()
    foreach ($a in $Anahtarlar) {
        if ($a.StartsWith('!')) { $l += ('! ' + (T ('marka_testi.' + $a.Substring(1)))) }
        else { $l += (T ('marka_testi.' + $a)) }
    }
    return , $l
}

function Add-MarkaSonuc {
    # Marka testi adimina sonuc satiri ekler
    param([string]$Durum, [string]$Deger, [string]$Not = '')
    Add-Sonuc -Adim (T 'marka_testi.adim') -Durum $Durum -Deger $Deger -Not $Not
}

# ---------------------------------------------------------------------
#  Cihaz kimligi (uretici + model), CIM zaman asimli
# ---------------------------------------------------------------------
function Get-MarkaCihaz {
    $uretici = ''; $model = ''; $surum = ''
    try {
        $cs  = @(Get-CimGuvenli 'Win32_ComputerSystem' -ZamanAsimiSn 15) | Select-Object -First 1
        $csp = @(Get-CimGuvenli 'Win32_ComputerSystemProduct' -ZamanAsimiSn 15) | Select-Object -First 1
        if ($cs) { $uretici = Get-Temiz $cs.Manufacturer; $model = Get-Temiz $cs.Model }
        if ($csp) {
            if (-not $uretici) { $uretici = Get-Temiz $csp.Vendor }
            if (-not $model) { $model = Get-Temiz $csp.Name }
            $surum = Get-Temiz $csp.Version
        }
    } catch { }
    # Lenovo'da asil urun adi (ThinkPad T14 Gen 2 vb.) "Version" alanindadir; Model alani makine tipidir.
    $goster = $model
    if ($surum -and $uretici -match '(?i)LENOVO') {
        if ($model) { $goster = "$surum ($model)" } else { $goster = $surum }
    }
    if (-not $uretici -and $global:TT -and $global:TT.Uretici) { $uretici = [string]$global:TT.Uretici }
    return [pscustomobject]@{
        Uretici = $uretici
        Model   = $model
        Surum   = $surum
        Goster  = $goster
        Aile    = ("$model $surum").Trim()
    }
}

# ---------------------------------------------------------------------
#  UEFI mi? ($true / $false / $null = bilinmiyor)
# ---------------------------------------------------------------------
function Test-UefiAygitYazilimi {
    try {
        $f = [string]$env:firmware_type
        if ($f -match '(?i)^UEFI$') { return $true }
        if ($f -match '(?i)^(Legacy|BIOS)$') { return $false }
    } catch { }
    try {
        if (Test-Path -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State') { return $true }
    } catch { }
    return $null
}

# ---------------------------------------------------------------------
#  Marka -> yerlesik donanim tanilama tablosu
#   Tur       : 'UEFI' (acilista tusla), 'Windows' (yalnizca Windows uygulamasi),
#               'Yok' (bilinen arac yok), 'Bilinmiyor' (genel yedek)   [ic belirtec, cevrilmez]
#   FwYararli : "dogrudan BIOS/UEFI ekranina yeniden baslat" bu markada ise yarar mi
#   Durum     : 'dogrulandi' | 'kismen' | 'dogrulanamadi'  (ic kayit; ekranda temkinli dil)
#   Kaynak    : arastirmada kullanilan resmi sayfa (ic kayit; ekranda gosterilmez, cevrilmez)
#   Gorunen metinler (Marka/Arac/Tus/Adimlar/Oneri/Notlar) dil tablosundan okunur.
# ---------------------------------------------------------------------
function Get-MarkaTanilamaTablosu {
    $t = New-Object System.Collections.ArrayList

    [void]$t.Add(@{
        Anahtar = 'LENOVO_THINK'; Desen = 'LENOVO'; ModelDesen = 'THINKPAD|THINKCENTRE|THINKSTATION'
        Marka = 'Lenovo (ThinkPad / ThinkCentre)'; Arac = (T 'marka_testi.lenovo_think_arac')
        Tus = 'F10'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'https://download.lenovo.com/manual/p16v_g2/ug/html_en/en/UEFI_Diagnostics_tool_(task).html'
        Adimlar = (Get-MarkaMetin 'sarj_tak', 'lenovo_think_adim2', 'lenovo_think_adim3', 'lenovo_think_adim4', 'foto_kod', 'lenovo_think_adim6')
        Oneri = (T 'marka_testi.lenovo_think_oneri')
        Notlar = (Get-MarkaMetin 'lenovo_think_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'LENOVO_IDEA'; Desen = 'LENOVO'; ModelDesen = ''
        Marka = 'Lenovo (IdeaPad / Legion / Yoga / ThinkBook)'; Arac = (T 'marka_testi.lenovo_idea_arac')
        Tus = (T 'marka_testi.lenovo_idea_tus'); Tur = 'UEFI'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'https://download.lenovo.com/pccbbs/thinkvantage_en/userguide_uefi_v04.08.000.pdf'
        Adimlar = (Get-MarkaMetin 'sarj_tak', 'lenovo_idea_adim2', 'lenovo_idea_adim3', 'foto_kod')
        Oneri = (T 'marka_testi.lenovo_idea_oneri')
        Notlar = (Get-MarkaMetin 'lenovo_idea_not1', 'lenovo_idea_not2', 'lenovo_idea_not3')
    })
    [void]$t.Add(@{
        Anahtar = 'HP'; Desen = '^HP|HEWLETT'; ModelDesen = ''
        Marka = 'HP'; Arac = 'HP PC Hardware Diagnostics UEFI'
        Tus = 'Esc > F2'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'HP dizüstü kullanıcı kılavuzları – "Using HP PC Hardware Diagnostics (UEFI)" (ör. https://www.manualslib.com/manual/959570/Hp-350-G2.html?page=90)'
        Adimlar = (Get-MarkaMetin 'hp_adim1', 'hp_adim2', 'hp_adim3', 'hp_adim4', 'hp_adim5')
        Oneri = (T 'marka_testi.hp_oneri')
        Notlar = @()
    })
    [void]$t.Add(@{
        Anahtar = 'DELL'; Desen = 'DELL|ALIENWARE'; ModelDesen = ''
        Marka = 'Dell / Alienware'; Arac = (T 'marka_testi.dell_arac')
        Tus = 'F12 > Diagnostics'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'https://www.dell.com/support/kbdoc/en-us/000181163'
        Adimlar = (Get-MarkaMetin 'dell_adim1', 'dell_adim2', 'dell_adim3', 'dell_adim4')
        Oneri = (T 'marka_testi.dell_oneri')
        Notlar = (Get-MarkaMetin 'dell_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'ASUS'; Desen = 'ASUS'; ModelDesen = ''
        Marka = 'ASUS'; Arac = (T 'marka_testi.asus_arac')
        Tus = (T 'marka_testi.asus_tus'); Tur = 'UEFI'; FwYararli = $true; Durum = 'dogrulandi'
        Kaynak = 'https://www.asus.com/us/support/FAQ/1048490 ; https://www.asus.com/support/FAQ/1045716'
        Adimlar = (Get-MarkaMetin 'asus_adim1', 'asus_adim2', 'asus_adim3', 'foto_ekran')
        Oneri = (T 'marka_testi.asus_oneri')
        Notlar = (Get-MarkaMetin 'asus_not1', 'asus_not2')
    })
    [void]$t.Add(@{
        Anahtar = 'HUAWEI'; Desen = 'HUAWEI'; ModelDesen = ''
        Marka = 'Huawei (MateBook)'; Arac = (T 'marka_testi.huawei_arac')
        Tus = 'F10 > Diagnosis'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'https://consumer.huawei.com/jp/support/content/ja-jp15900429/'
        Adimlar = (Get-MarkaMetin 'huawei_adim1', 'huawei_adim2', 'huawei_adim3', 'huawei_adim4', 'huawei_adim5')
        Oneri = (T 'marka_testi.huawei_oneri')
        Notlar = (Get-MarkaMetin '!huawei_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'HONOR'; Desen = 'HONOR'; ModelDesen = ''
        Marka = 'Honor (MagicBook)'; Arac = (T 'marka_testi.honor_arac')
        Tus = (T 'marka_testi.honor_tus'); Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(resmi kaynak bulunamadı; Huawei ile ortak altyapıya dayanarak)'
        Adimlar = (Get-MarkaMetin 'honor_adim1', 'honor_adim2', 'honor_adim3', 'foto_sonuc')
        Oneri = (T 'marka_testi.honor_oneri')
        Notlar = (Get-MarkaMetin '!honor_not1', 'honor_not2')
    })
    [void]$t.Add(@{
        Anahtar = 'SAMSUNG'; Desen = 'SAMSUNG'; ModelDesen = ''
        Marka = 'Samsung (Galaxy Book)'; Arac = 'Samsung PC Diagnostics (UEFI)'
        Tus = (T 'marka_testi.samsung_tus'); Tur = 'UEFI'; FwYararli = $true; Durum = 'dogrulandi'
        Kaynak = 'https://www.samsung.com/uk/support/computing/how-to-use-pc-diagnostics-on-your-samsung-galaxy-book6/'
        Adimlar = (Get-MarkaMetin 'samsung_adim1', 'samsung_adim2', 'samsung_adim3', 'foto_ekran')
        Oneri = 'Test all.'
        Notlar = (Get-MarkaMetin 'samsung_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'SURFACE'; Desen = 'MICROSOFT'; ModelDesen = ''
        Marka = 'Microsoft Surface'; Arac = (T 'marka_testi.arac_windows' 'Surface Diagnostic Toolkit')
        Tus = (T 'marka_testi.surface_tus'); Tur = 'Windows'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'https://learn.microsoft.com/surface/manage-surface-uefi-settings'
        Adimlar = (Get-MarkaMetin 'surface_adim1', 'surface_adim2', 'surface_adim3')
        Oneri = (T 'marka_testi.oneri_varsa' 'Surface Diagnostic Toolkit')
        Notlar = @()
    })
    [void]$t.Add(@{
        Anahtar = 'APPLE'; Desen = 'APPLE'; ModelDesen = ''
        Marka = (T 'marka_testi.apple_marka'); Arac = 'Apple Diagnostics'
        Tus = (T 'marka_testi.apple_tus'); Tur = 'UEFI'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'Apple Destek – Apple Diagnostics (Intel Mac); bu oturumda sayfa açılmadı'
        Adimlar = (Get-MarkaMetin 'apple_adim1', 'apple_adim2', 'apple_adim3')
        Oneri = (T 'marka_testi.apple_oneri')
        Notlar = (Get-MarkaMetin 'apple_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'FUJITSU'; Desen = 'FUJITSU'; ModelDesen = ''
        Marka = 'Fujitsu (LIFEBOOK)'; Arac = (T 'marka_testi.fujitsu_arac')
        Tus = 'F12 > Diagnostic Program'; Tur = 'UEFI'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'https://www.fmworld.net/biz/fmv/support/fmvmanual/0904-0909/1621d/08_c_trouble5.html'
        Adimlar = (Get-MarkaMetin 'fujitsu_adim1', 'fujitsu_adim2', 'fujitsu_adim3')
        Oneri = (T 'marka_testi.fujitsu_oneri')
        Notlar = (Get-MarkaMetin 'fujitsu_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'DYNABOOK'; Desen = 'TOSHIBA|DYNABOOK'; ModelDesen = ''
        Marka = 'Toshiba / Dynabook'; Arac = (T 'marka_testi.arac_windows' 'PC Diagnostic Tool')
        Tus = (T 'marka_testi.tus_uefi_bilinmiyor'); Tur = 'Windows'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'Toshiba kullanıcı kılavuzları – "PC Diagnostic Tool Utility" (ör. https://www.manualsdir.com/manuals/211106/toshiba-a205.html?page=143)'
        Adimlar = (Get-MarkaMetin 'dynabook_adim1', 'dynabook_adim2', 'foto_sonuc')
        Oneri = (T 'marka_testi.dynabook_oneri')
        Notlar = (Get-MarkaMetin 'dynabook_not1')
    })
    [void]$t.Add(@{
        Anahtar = 'ACER'; Desen = 'ACER'; ModelDesen = ''
        Marka = 'Acer'; Arac = (T 'marka_testi.arac_windows' 'Acer Care Center')
        Tus = (T 'marka_testi.tus_uefi_genelde_yok'); Tur = 'Windows'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(resmi kaynak bulunamadı)'
        Adimlar = (Get-MarkaMetin 'acer_adim1', 'acer_adim2', 'foto_sonuc')
        Oneri = (T 'marka_testi.oneri_varsa' 'Care Center > Checkup')
        Notlar = @()
    })
    [void]$t.Add(@{
        Anahtar = 'MSI'; Desen = 'MICRO-STAR|MSI'; ModelDesen = ''
        Marka = 'MSI'; Arac = (T 'marka_testi.arac_windows' 'MSI Center')
        Tus = (T 'marka_testi.tus_uefi_genelde_yok'); Tur = 'Windows'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(resmi kaynak bulunamadı)'
        Adimlar = (Get-MarkaMetin 'msi_adim1', 'msi_adim2')
        Oneri = (T 'marka_testi.oneri_varsa' 'MSI Center > Support')
        Notlar = @()
    })
    foreach ($m in @(
            @{ A = 'MEDION';  D = 'MEDION';           M = 'Medion' },
            @{ A = 'XIAOMI';  D = 'XIAOMI|TIMI|REDMI'; M = 'Xiaomi / RedmiBook' },
            @{ A = 'CASPER';  D = 'CASPER';           M = 'Casper' },
            @{ A = 'MONSTER'; D = 'MONSTER';          M = 'Monster' })) {
        [void]$t.Add(@{
            Anahtar = $m.A; Desen = $m.D; ModelDesen = ''
            Marka = $m.M; Arac = (T 'marka_testi.yok_arac')
            Tus = '-'; Tur = 'Yok'; FwYararli = $false; Durum = 'dogrulanamadi'
            Kaynak = '(resmi kaynak bulunamadı)'
            Adimlar = (Get-MarkaMetin 'yok_adim1', 'yok_adim2')
            Oneri = (T 'marka_testi.yok_oneri')
            Notlar = (Get-MarkaMetin 'yok_not1')
        })
    }
    return $t
}

function Get-MarkaGenelTalimat {
    return @{
        Anahtar = 'GENEL'; Desen = ''; ModelDesen = ''
        Marka = (T 'marka_testi.genel_marka'); Arac = (T 'marka_testi.genel_arac')
        Tus = (T 'marka_testi.tus_genel'); Tur = 'Bilinmiyor'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(genel yönerge)'
        Adimlar = @((T 'marka_testi.genel_adim1' (T 'marka_testi.tus_genel'))) + (Get-MarkaMetin 'genel_adim2', 'genel_adim3', 'genel_adim4')
        Oneri = (T 'marka_testi.genel_oneri')
        Notlar = (Get-MarkaMetin '!genel_not1')
    }
}

function Get-MarkaTanilama {
    param([string]$Uretici, [string]$Aile = '')
    $u = ([string]$Uretici).ToUpperInvariant()
    $a = ([string]$Aile).ToUpperInvariant()
    if ($u) {
        foreach ($k in (Get-MarkaTanilamaTablosu)) {
            if (-not $k.Desen) { continue }
            if ($u -notmatch $k.Desen) { continue }
            if ($k.ModelDesen -and $a -notmatch $k.ModelDesen) { continue }
            return $k
        }
    }
    return (Get-MarkaGenelTalimat)
}

# ---------------------------------------------------------------------
#  Ekranda gosterim
# ---------------------------------------------------------------------
function Show-MarkaTalimati {
    param($Cihaz, $Bilgi)
    Write-Bolum (T 'marka_testi.bolum') 'Magenta'
    $u = $(if ($Cihaz.Uretici) { $Cihaz.Uretici } else { T 'marka_testi.okunamadi' })
    $m = $(if ($Cihaz.Goster) { $Cihaz.Goster } else { T 'marka_testi.okunamadi' })
    Write-Satir (T 'marka_testi.etiket_uretici') $u
    Write-Satir (T 'marka_testi.etiket_model') $m
    Write-Satir (T 'marka_testi.etiket_arac') ([string]$Bilgi.Arac) 'Cyan'
    if ($Bilgi.Tur -eq 'UEFI' -or $Bilgi.Tur -eq 'Bilinmiyor') { Write-Satir (T 'marka_testi.etiket_tus') ([string]$Bilgi.Tus) 'Yellow' }
    if ($Bilgi.Oneri) { Write-Satir (T 'marka_testi.etiket_oneri') ([string]$Bilgi.Oneri) }
    Write-Host ''
    Write-Talimat -Satirlar @($Bilgi.Adimlar) -Baslik (T 'marka_testi.adimlar_baslik' $Bilgi.Marka)
    foreach ($n in @($Bilgi.Notlar)) {
        if (-not $n) { continue }
        # '! ' onekli notlar uyaridir (veri silme riski vb.)
        if (([string]$n).StartsWith('! ')) { Write-Renkli ('    ' + $n) 'Yellow' } else { Write-Not $n }
    }
    if ($Bilgi.Durum -ne 'dogrulandi') {
        Write-Not (T 'marka_testi.not_modele_gore')
    }
    if ($Bilgi.Anahtar -ne 'GENEL') {
        Write-Not (T 'marka_testi.not_genel_kural' (T 'marka_testi.tus_genel'))
    }
}

function Get-MarkaOzet {
    param($Cihaz, $Bilgi)
    $kim = ("$($Cihaz.Uretici) $($Cihaz.Goster)").Trim()
    if (-not $kim) { $kim = T 'marka_testi.cihaz' }
    if ($Bilgi.Tur -eq 'Yok') { return (T 'marka_testi.ozet_yok' $kim) }
    if ($Bilgi.Tur -eq 'Windows') { return (T 'marka_testi.ozet_windows' $kim $Bilgi.Arac) }
    return (T 'marka_testi.ozet_uefi' $kim $Bilgi.Tus $Bilgi.Arac)
}

# ---------------------------------------------------------------------
#  Secim okuma (1..n); $null = cevap yok / atla
# ---------------------------------------------------------------------
function Read-MarkaSecim {
    param([string]$Soru, [string[]]$Gecerli)
    if ($global:TT.Otomatik) { return $null }
    for ($deneme = 1; $deneme -le 6; $deneme++) {
        Write-Renkli '  ? ' 'Magenta' -AyniSatir
        Write-Renkli $Soru 'White' -AyniSatir
        Write-Renkli (' [' + ($Gecerli -join '/') + ']: ') 'Yellow' -AyniSatir
        $c = Read-Guvenli
        if ($null -eq $c) { return $null }
        $c = $c.Trim()
        if ($Gecerli -contains $c) { return $c }
        # Atla belirteci: A / ATLA; Ingilizce arayuzde ayrica S / SKIP (Read-EH'deki "S = skip" ile tutarli)
        if ($c -match '^(?i)(A|ATLA)$' -or ($global:TT_Dil -eq 'en' -and $c -match '^(?i)(S|SKIP)$')) { return $null }
        Write-Renkli ('    ' + (T 'marka_testi.secim_tekrar' ($Gecerli -join ', '))) 'DarkYellow'
    }
    return $null
}

# ---------------------------------------------------------------------
#  Sonucu elle kaydetme
# ---------------------------------------------------------------------
function Write-MarkaSecenek {
    # "   [n] metin" bicimli secenek satiri
    param([string]$No, [string]$Metin)
    Write-Renkli ('   [' + $No + '] ') 'Yellow' -AyniSatir; Write-Renkli $Metin 'White'
}

function Add-MarkaTestiSonucu {
    param([string]$AracAd = '')
    if ($global:TT.Otomatik) { return }
    $on = $(if ($AracAd) { "$AracAd" } else { T 'marka_testi.marka_testi' })
    Write-Host ''
    Write-Renkli ('  ' + (T 'marka_testi.sonuc_baslik')) 'Yellow'
    Write-MarkaSecenek '1' (T 'marka_testi.secenek_gecti')
    Write-MarkaSecenek '2' (T 'marka_testi.secenek_hata')
    Write-MarkaSecenek '3' (T 'marka_testi.secenek_yapilmadi')
    $s = Read-MarkaSecim (T 'marka_testi.secimin') @('1', '2', '3')
    switch ($s) {
        '1' { Add-MarkaSonuc -Durum 'IYI' -Deger (T 'marka_testi.sonuc_gecti' $on) }
        '2' {
            $kod = Read-Metin (T 'marka_testi.hata_kodu_soru')
            $d = T 'marka_testi.sonuc_hata' $on
            if ($kod) { $d += " ($kod)" }
            Add-MarkaSonuc -Durum 'UYARI' -Deger $d -Not (T 'marka_testi.sonuc_hata_not')
        }
        default { Add-MarkaSonuc -Durum 'ATLANDI' -Deger (T 'marka_testi.sonuc_yapilmadi' $on) }
    }
}

# ---------------------------------------------------------------------
#  Raporu kaydet (yeniden baslatmadan once)
# ---------------------------------------------------------------------
function Save-MarkaRaporu {
    try {
        if (Get-Command Write-RaporKaydi -ErrorAction SilentlyContinue) { $null = Write-RaporKaydi; return $true }
        if (Get-Command Save-Rapor -ErrorAction SilentlyContinue) {
            $null = Save-Rapor
            Write-Rozet 'BILGI' (T 'marka_testi.rapor_kaydedildi')
            return $true
        }
        Write-Rozet 'BILGI' (T 'marka_testi.rapor_modul_yok')
    } catch {
        Write-Rozet 'ATLANDI' (T 'marka_testi.rapor_yazilamadi' (Get-KisaHata $_))
    }
    return $false
}

function Remove-SonMarkaKaydi {
    # Yeniden baslatma basarisiz olursa "baslatildi" kaydini geri al.
    # Kayit, ayni oturumda ayni dil anahtarindan uretildigi icin metin karsilastirmasi her dilde tutarlidir.
    try {
        $adim = T 'marka_testi.adim'
        $deger = T 'marka_testi.deger_basladi'
        $l = $global:TT.Sonuclar
        for ($i = $l.Count - 1; $i -ge 0; $i--) {
            if ($l[$i].Adim -eq $adim -and $l[$i].Deger -eq $deger) { $l.RemoveAt($i); return }
        }
    } catch { }
}

# ---------------------------------------------------------------------
#  Yeniden baslatma (yalnizca acik E onayiyla)
#  Doner: $true = komut verildi, $false = yapilmadi
# ---------------------------------------------------------------------
function Invoke-MarkaKapatmaKomutu {
    param([switch]$Aygit)
    $arg = @('/r')
    if ($Aygit) { $arg += '/fw' }
    $arg += @('/t', '5')
    if ($global:TT_MarkaDeneme) {
        Write-Rozet 'BILGI' (T 'marka_testi.deneme_modu' ($arg -join ' '))
        $global:TT_SonCikisKodu = 0
        return $true
    }
    $null = Invoke-Yerel -Komut 'shutdown.exe' -Argumanlar $arg -ZamanAsimiSn 15
    return ($global:TT_SonCikisKodu -eq 0)
}

function Invoke-MarkaYenidenBaslat {
    param($Cihaz, $Bilgi)
    if ($global:TT.Otomatik) { return $false }
    $uefi = Test-UefiAygitYazilimi

    Write-Host ''
    Write-Renkli ('  ' + (T 'marka_testi.yb_secenekler')) 'Yellow'
    Write-Renkli '   [1] ' 'Yellow' -AyniSatir
    if ($uefi -eq $false) {
        Write-Renkli ((T 'marka_testi.yb_fw') + ' ') 'DarkGray' -AyniSatir
        Write-Renkli (T 'marka_testi.yb_fw_yok') 'DarkGray'
    } else {
        Write-Renkli (T 'marka_testi.yb_fw') 'White'
    }
    Write-MarkaSecenek '2' (T 'marka_testi.yb_normal' $Bilgi.Tus)
    Write-MarkaSecenek '3' (T 'marka_testi.yb_iptal')
    if ($Bilgi.FwYararli) {
        Write-Not (T 'marka_testi.yb_not_fw')
    } else {
        Write-Not (T 'marka_testi.yb_not_tus' $Bilgi.Tus)
    }
    $s = Read-MarkaSecim (T 'marka_testi.secimin') @('1', '2', '3')
    if ($s -eq '1' -and $uefi -eq $false) {
        Write-Rozet 'BILGI' (T 'marka_testi.yb_eski_bios')
        $s = Read-MarkaSecim (T 'marka_testi.yb_secim_2_3') @('2', '3')
    }
    if ($s -ne '1' -and $s -ne '2') {
        Add-MarkaSonuc -Durum 'BILGI' -Deger (T 'marka_testi.deger_iptal') -Not (Get-MarkaOzet $Cihaz $Bilgi)
        return $false
    }

    Write-Host ''
    Write-Rozet 'DIKKAT' (T 'marka_testi.yb_uyari')
    $onay = Read-EH (T 'marka_testi.yb_onay')
    if ($onay -ne 'E') {
        Add-MarkaSonuc -Durum 'BILGI' -Deger (T 'marka_testi.deger_onaylanmadi') -Not (Get-MarkaOzet $Cihaz $Bilgi)
        return $false
    }

    # Oturum bitecegi icin sonucu once kaydet, raporu yaz
    $yol = T $(if ($s -eq '1') { 'marka_testi.yol_fw' } else { 'marka_testi.yol_normal' })
    Add-MarkaSonuc -Durum 'BILGI' -Deger (T 'marka_testi.deger_basladi') -Not ((Get-MarkaOzet $Cihaz $Bilgi) + (T 'marka_testi.not_yol' $yol))
    $null = Save-MarkaRaporu

    $tamam = Invoke-MarkaKapatmaKomutu -Aygit:($s -eq '1')
    if (-not $tamam -and $s -eq '1') {
        Write-Rozet 'BILGI' (T 'marka_testi.fw_basarisiz')
        $c = Read-EH (T 'marka_testi.normal_soru' $Bilgi.Tus)
        if ($c -eq 'E') {
            $s = '2'
            $tamam = Invoke-MarkaKapatmaKomutu
        }
    }
    if (-not $tamam) {
        Remove-SonMarkaKaydi
        Add-MarkaSonuc -Durum 'BILGI' -Deger (T 'marka_testi.deger_yapilmadi') -Not (Get-MarkaOzet $Cihaz $Bilgi)
        Write-Not (T 'marka_testi.not_kendin')
        $null = Save-MarkaRaporu
        return $false
    }

    Write-Host ''
    Write-Rozet 'BILGI' (T 'marka_testi.birazdan')
    if ($s -eq '2') {
        Write-Renkli ('    ' + (T 'marka_testi.ekran_karardiginda' $Bilgi.Tus)) 'Yellow'
    } else {
        Write-Renkli ('    ' + (T 'marka_testi.bios_acilinca')) 'Yellow'
    }
    Write-Not (T 'marka_testi.test_bitince' (T 'marka_testi.bolum'))
    return $true
}

# ---------------------------------------------------------------------
#  Ana akis
# ---------------------------------------------------------------------
function Invoke-MarkaTesti {
    try {
        if (-not $global:TT) { return }
        if (-not $global:TT.AktifTur) { $global:TT.AktifTur = T 'marka_testi.bolum' }

        $cihaz = Get-MarkaCihaz
        $bilgi = Get-MarkaTanilama -Uretici $cihaz.Uretici -Aile $cihaz.Aile

        # Otomatik mod: hicbir soru yok, asla yeniden baslatma yok
        if ($global:TT.Otomatik) {
            Show-MarkaTalimati -Cihaz $cihaz -Bilgi $bilgi
            Write-Host ''
            Add-MarkaSonuc -Durum 'BILGI' -Deger (Get-MarkaOzet $cihaz $bilgi) -Not (T 'marka_testi.oto_talimat' ((@($bilgi.Adimlar) | Select-Object -First 3) -join ' / '))
            return
        }

        Write-Bolum (T 'marka_testi.bolum_istege') 'Magenta'
        Write-Not (T 'marka_testi.giris_not')
        $once = Read-EH (T 'marka_testi.once_soru')
        if ($once -eq 'E') {
            Add-MarkaTestiSonucu -AracAd (T 'marka_testi.tanilamasi' $bilgi.Marka)
            return
        }

        Show-MarkaTalimati -Cihaz $cihaz -Bilgi $bilgi
        Write-Host ''

        if ($bilgi.Tur -eq 'Windows') {
            Write-Not (T 'marka_testi.windows_not')
            $c = Read-EH (T 'marka_testi.uygulama_soru')
            if ($c -eq 'E') {
                Wait-Enter (T 'marka_testi.test_bitince_enter')
                Add-MarkaTestiSonucu -AracAd (T 'marka_testi.tanilamasi' $bilgi.Marka)
            } elseif ($c -eq 'H') {
                Add-MarkaSonuc -Durum 'BILGI' -Deger (T 'marka_testi.deger_gosterildi') -Not (Get-MarkaOzet $cihaz $bilgi)
            } else {
                Add-MarkaSonuc -Durum 'ATLANDI' -Deger (T 'marka_testi.deger_atlandi')
            }
            return
        }
        if ($bilgi.Tur -eq 'Yok') {
            Add-MarkaSonuc -Durum 'BILGI' -Deger (Get-MarkaOzet $cihaz $bilgi)
            return
        }

        Write-Talimat -Baslik (T 'marka_testi.bilmen_gerekenler') -Satirlar (Get-MarkaMetin 'bilgi1', 'bilgi2', 'bilgi3', 'bilgi4')
        Write-Host ''
        $c = Read-EH (T 'marka_testi.yb_soru')
        switch ($c) {
            'E' { $null = Invoke-MarkaYenidenBaslat -Cihaz $cihaz -Bilgi $bilgi }
            'H' { Add-MarkaSonuc -Durum 'BILGI' -Deger (T 'marka_testi.deger_gosterildi') -Not (Get-MarkaOzet $cihaz $bilgi) }
            default { Add-MarkaSonuc -Durum 'ATLANDI' -Deger (T 'marka_testi.deger_atlandi') }
        }
    } catch [System.Management.Automation.PipelineStoppedException] {
        throw
    } catch {
        try { Add-MarkaSonuc -Durum 'ATLANDI' -Deger (T 'marka_testi.hata_on' (Get-KisaHata $_)) } catch { }
    }
}
