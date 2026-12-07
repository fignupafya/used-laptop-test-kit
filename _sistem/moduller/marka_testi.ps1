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
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
#  Not: $global:TT_MarkaDeneme = $true ise yeniden baslatma komutu
#       CALISTIRILMAZ, yalnizca ekrana yazilir (gelistirme / test icin).
# =====================================================================

Set-StrictMode -Off

$script:MarkaAdim = 'Marka donanım testi'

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
#               'Yok' (bilinen arac yok), 'Bilinmiyor' (genel yedek)
#   FwYararli : "dogrudan BIOS/UEFI ekranina yeniden baslat" bu markada ise yarar mi
#   Durum     : 'dogrulandi' | 'kismen' | 'dogrulanamadi'  (ic kayit; ekranda temkinli dil)
#   Kaynak    : arastirmada kullanilan resmi sayfa
# ---------------------------------------------------------------------
function Get-MarkaTanilamaTablosu {
    $t = New-Object System.Collections.ArrayList

    [void]$t.Add(@{
        Anahtar = 'LENOVO_THINK'; Desen = 'LENOVO'; ModelDesen = 'THINKPAD|THINKCENTRE|THINKSTATION'
        Marka = 'Lenovo (ThinkPad / ThinkCentre)'; Arac = 'Lenovo UEFI Diagnostics (yerleşik)'
        Tus = 'F10'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'https://download.lenovo.com/manual/p16v_g2/ug/html_en/en/UEFI_Diagnostics_tool_(task).html'
        Adimlar = @(
            'Şarj adaptörünü tak.',
            'Bilgisayar açılırken (işletim sistemi yüklenmeden) hemen F10 tuşuna art arda bas.',
            'Lenovo UEFI Diagnostics ekranı açılır; ekrandaki yönergelerle tüm cihazlar için hızlı testi başlat.',
            'Zaman varsa kapsamlı (extended) testi de seçebilirsin.',
            'Sonuç ekranını telefonla fotoğrafla; hata kodu varsa not et.',
            'Esc ile çık; bilgisayar kendiliğinden yeniden başlar.')
        Oneri = 'Önce hızlı test; vakit varsa kapsamlı test.'
        Notlar = @('F10 açmazsa açılışta F12 (Boot Menu) içinde "Diagnostics" seçeneğine bak.')
    })
    [void]$t.Add(@{
        Anahtar = 'LENOVO_IDEA'; Desen = 'LENOVO'; ModelDesen = ''
        Marka = 'Lenovo (IdeaPad / Legion / Yoga / ThinkBook)'; Arac = 'Lenovo UEFI Diagnostics (modele göre)'
        Tus = 'F11 (genellikle)'; Tur = 'UEFI'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'https://download.lenovo.com/pccbbs/thinkvantage_en/userguide_uefi_v04.08.000.pdf'
        Adimlar = @(
            'Şarj adaptörünü tak.',
            'Bilgisayar açılırken hemen F11 tuşuna art arda bas (Lenovo belgelerine göre Idea ailesinde tanılama tuşu genellikle F11).',
            'Tanılama ekranı açılırsa tüm cihazlar için hızlı testi başlat.',
            'Sonuç ekranını telefonla fotoğrafla; hata kodu varsa not et.')
        Oneri = 'Hızlı test yeterli; vakit varsa kapsamlı test.'
        Notlar = @(
            'Bazı modellerde F11 çalışmayabilir; o durumda F10 dene.',
            'Yerleşik tanılama yoksa Windows''ta Lenovo Vantage uygulamasındaki donanım taraması kullanılabilir.',
            'Novo düğmesi menüsü (küçük delik/düğme) BIOS ve kurtarma içindir; "System Recovery" seçme.')
    })
    [void]$t.Add(@{
        Anahtar = 'HP'; Desen = '^HP|HEWLETT'; ModelDesen = ''
        Marka = 'HP'; Arac = 'HP PC Hardware Diagnostics UEFI'
        Tus = 'Esc > F2'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'HP dizüstü kullanıcı kılavuzları – "Using HP PC Hardware Diagnostics (UEFI)" (ör. https://www.manualslib.com/manual/959570/Hp-350-G2.html?page=90)'
        Adimlar = @(
            'Bilgisayar açılırken Esc tuşuna art arda bas; Başlangıç Menüsü (Startup Menu) açılır.',
            'F2 ile "System Diagnostics" (HP PC Hardware Diagnostics UEFI) seç.',
            'Bileşen testleri veya sistem testleri altından hızlı testi (Quick Test) başlat; vakit varsa kapsamlı testi seç.',
            'Hata bulunursa 24 haneli bir arıza kimliği (Failure ID) gösterilir; telefonla fotoğrafla.',
            'Testi durdurmak için Esc.')
        Oneri = 'Sistem testleri > hızlı test.'
        Notlar = @()
    })
    [void]$t.Add(@{
        Anahtar = 'DELL'; Desen = 'DELL|ALIENWARE'; ModelDesen = ''
        Marka = 'Dell / Alienware'; Arac = 'SupportAssist ön yükleme tanılaması (ePSA)'
        Tus = 'F12 > Diagnostics'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'https://www.dell.com/support/kbdoc/en-us/000181163'
        Adimlar = @(
            'Dell logosu görünürken F12 tuşuna art arda bas (tek seferlik önyükleme menüsü).',
            'Listeden "Diagnostics" seç; hızlı test kendiliğinden başlar.',
            'Ekrandaki soruları (ekran, fan vb.) yanıtla; isterseniz gelişmiş (Advanced) testlere geçebilirsin.',
            'Hata olursa hata kodunu (error code) ve doğrulama kodunu (validation code) telefonla fotoğrafla.')
        Oneri = 'Hızlı test (otomatik başlar).'
        Notlar = @('Bazı Latitude modellerinde tanılama güç düğmesi kombinasyonuyla da açılabiliyor; en genel yol F12.')
    })
    [void]$t.Add(@{
        Anahtar = 'ASUS'; Desen = 'ASUS'; ModelDesen = ''
        Marka = 'ASUS'; Arac = 'ASUS System Diagnostics (UEFI BIOS içinde) / MyASUS'
        Tus = 'F2 (veya Esc > Enter Setup)'; Tur = 'UEFI'; FwYararli = $true; Durum = 'dogrulandi'
        Kaynak = 'https://www.asus.com/us/support/FAQ/1048490 ; https://www.asus.com/support/FAQ/1045716'
        Adimlar = @(
            'Açılışta F2''ye art arda bas (veya Esc > "Enter Setup") ve UEFI BIOS ekranına gir.',
            'Tüketici modellerinde "System Diagnostics"; kurumsal modellerde F5 / "ADT"; oyun modellerinde F7 > Advanced > "ASUS System Diagnostics" seç.',
            'Önce hızlı testleri (SSD, bellek, fan, güç) çalıştır.',
            'Sonuç ekranını telefonla fotoğrafla.')
        Oneri = 'Hızlı testler (SSD, bellek, fan, güç).'
        Notlar = @(
            'Bu menü genellikle Intel 12. nesil / AMD Ryzen 6000 ve sonrası modellerde bulunur.',
            'Yoksa yeniden başlatma gerekmez: Windows''ta MyASUS > Sistem Tanılama > Donanım Kontrolü (tek tıkla tanılama).')
    })
    [void]$t.Add(@{
        Anahtar = 'HUAWEI'; Desen = 'HUAWEI'; ModelDesen = ''
        Marka = 'Huawei (MateBook)'; Arac = 'HUAWEI yerleşik tanılama (F10 kurtarma ekranı > Diagnosis)'
        Tus = 'F10 > Diagnosis'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulandi'
        Kaynak = 'https://consumer.huawei.com/jp/support/content/ja-jp15900429/'
        Adimlar = @(
            'Yalnızca şarj adaptörü takılı kalsın (diğer çevre birimlerini çıkar).',
            'Güç düğmesine bas ve hemen F10''u basılı tut; HUAWEI kurtarma ekranı açılır.',
            'Kısa ön kontrolden sonra "Diagnosis" (Tanılama) seçeneği etkinleşir; ona tıkla, sonra sağ üstte "Start"a bas.',
            'Sol üstteki sayaç 100''e ulaşınca sağ üstte "Complete" = sorun bulunmadı, "Error" = olası donanım arızası.',
            'Sonucu telefonla fotoğrafla; "Back" > "Continue" ile Windows''a dön.')
        Oneri = 'Diagnosis > Start (tek test).'
        Notlar = @('ÖNEMLİ: "Recovery" (Kurtarma) seçeneğine BASMA – fabrika ayarlarına döner ve cihazdaki veriler silinir.')
    })
    [void]$t.Add(@{
        Anahtar = 'HONOR'; Desen = 'HONOR'; ModelDesen = ''
        Marka = 'Honor (MagicBook)'; Arac = 'Yerleşik tanılama (Huawei''ye benzer, modele göre)'
        Tus = 'F10 (genellikle)'; Tur = 'UEFI'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(resmi kaynak bulunamadı; Huawei ile ortak altyapıya dayanarak)'
        Adimlar = @(
            'Yalnızca şarj adaptörü takılı kalsın.',
            'Güç düğmesine bas ve hemen F10''u basılı tut; kurtarma/tanılama ekranı açılabilir.',
            'Ekranda "Diagnosis" / tanılama seçeneği varsa onu seç ve testi başlat.',
            'Sonucu telefonla fotoğrafla.')
        Oneri = 'Tanılama seçeneği varsa tek test.'
        Notlar = @(
            'ÖNEMLİ: "Recovery" / fabrika ayarlarına dönüş seçeneklerine BASMA – veriler silinir.',
            'Açılmazsa Windows''taki Honor PC Manager uygulamasında donanım kontrolü olabilir.')
    })
    [void]$t.Add(@{
        Anahtar = 'SAMSUNG'; Desen = 'SAMSUNG'; ModelDesen = ''
        Marka = 'Samsung (Galaxy Book)'; Arac = 'Samsung PC Diagnostics (UEFI)'
        Tus = 'F5 (veya F2 > Advanced > PC UEFI Diagnostics)'; Tur = 'UEFI'; FwYararli = $true; Durum = 'dogrulandi'
        Kaynak = 'https://www.samsung.com/uk/support/computing/how-to-use-pc-diagnostics-on-your-samsung-galaxy-book6/'
        Adimlar = @(
            'Güç düğmesine bastıktan sonra Samsung logosu çıkmadan F5''e art arda bas; PC Diagnostics açılır.',
            'Açılmazsa F2 ile BIOS''a gir > Advanced > "PC UEFI Diagnostics".',
            '"Test all" (tümünü test et) seç; başarısız öğeler turuncu işaretlenir.',
            'Sonuç ekranını telefonla fotoğrafla.')
        Oneri = 'Test all.'
        Notlar = @('Eski modellerde bu menü olmayabilir; Windows''taki Samsung PC Diagnostics uygulaması kullanılabilir.')
    })
    [void]$t.Add(@{
        Anahtar = 'SURFACE'; Desen = 'MICROSOFT'; ModelDesen = ''
        Marka = 'Microsoft Surface'; Arac = 'Surface Diagnostic Toolkit (Windows uygulaması)'
        Tus = '(UEFI: kapalıyken Ses Açma + Güç)'; Tur = 'Windows'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'https://learn.microsoft.com/surface/manage-surface-uefi-settings'
        Adimlar = @(
            'Surface UEFI ekranı (kapalıyken Ses Açma tuşunu basılı tutup Güç''e bas) genellikle yalnızca ayarları ve donanım bilgisini gösterir; yerleşik donanım testi yoktur.',
            'Donanım testi için Microsoft''un "Surface Diagnostic Toolkit" uygulaması kullanılır (indirme gerektirir).',
            'Windows''taki "Surface" uygulamasından cihaz bilgisine ve garanti durumuna bakılabilir.')
        Oneri = 'Surface Diagnostic Toolkit (varsa).'
        Notlar = @()
    })
    [void]$t.Add(@{
        Anahtar = 'APPLE'; Desen = 'APPLE'; ModelDesen = ''
        Marka = 'Apple (Boot Camp ile Windows)'; Arac = 'Apple Diagnostics'
        Tus = 'D (basılı tut)'; Tur = 'UEFI'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'Apple Destek – Apple Diagnostics (Intel Mac); bu oturumda sayfa açılmadı'
        Adimlar = @(
            'Yalnızca Intel işlemcili Mac donanımında: yeniden başlarken D tuşunu basılı tut.',
            'Apple Diagnostics kendiliğinden çalışır; sonunda bir referans kodu gösterir.',
            'Referans kodunu telefonla fotoğrafla.')
        Oneri = 'Apple Diagnostics (otomatik).'
        Notlar = @('Windows açılışta seçiliyse Option tuşuyla diskin seçilmesi gerekebilir.')
    })
    [void]$t.Add(@{
        Anahtar = 'FUJITSU'; Desen = 'FUJITSU'; ModelDesen = ''
        Marka = 'Fujitsu (LIFEBOOK)'; Arac = 'Fujitsu tanılama programı (Boot Menu)'
        Tus = 'F12 > Diagnostic Program'; Tur = 'UEFI'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'https://www.fmworld.net/biz/fmv/support/fmvmanual/0904-0909/1621d/08_c_trouble5.html'
        Adimlar = @(
            'FUJITSU logosu görünürken F12''ye art arda bas; önyükleme menüsü (Boot Menu) açılır.',
            'Listeden tanılama programını (Diagnostic Program) seç.',
            'Donanım kontrolü çalışır; bittiğinde sonucu telefonla fotoğrafla, hata kodu varsa not et.')
        Oneri = 'Tanılama programı (tek test).'
        Notlar = @('Menü ilk denemede çıkmazsa yeniden başlatıp F12''ye birkaç kez bas.')
    })
    [void]$t.Add(@{
        Anahtar = 'DYNABOOK'; Desen = 'TOSHIBA|DYNABOOK'; ModelDesen = ''
        Marka = 'Toshiba / Dynabook'; Arac = 'PC Diagnostic Tool (Windows uygulaması)'
        Tus = '(yerleşik UEFI testi bilinmiyor)'; Tur = 'Windows'; FwYararli = $false; Durum = 'kismen'
        Kaynak = 'Toshiba kullanıcı kılavuzları – "PC Diagnostic Tool Utility" (ör. https://www.manualsdir.com/manuals/211106/toshiba-a205.html?page=143)'
        Adimlar = @(
            'Başlat menüsünde "PC Diagnostic Tool" ara (yüklüyse).',
            'Test edilecek bileşenleri seç ve testi başlat (Start Diagnostic).',
            'Sonucu telefonla fotoğrafla.')
        Oneri = 'Tüm bileşenler.'
        Notlar = @('Yeni Dynabook modellerinde bu uygulama yüklü olmayabilir.')
    })
    [void]$t.Add(@{
        Anahtar = 'ACER'; Desen = 'ACER'; ModelDesen = ''
        Marka = 'Acer'; Arac = 'Acer Care Center (Windows uygulaması)'
        Tus = '(yerleşik UEFI testi genellikle yok)'; Tur = 'Windows'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(resmi kaynak bulunamadı)'
        Adimlar = @(
            'Acer''ın çoğu modelinde açılışta çalışan yerleşik bir donanım testi bulunmuyor gibi görünüyor.',
            'Windows''ta Acer Care Center (yeni modellerde AcerSense) uygulaması varsa "Checkup" / kontrol bölümünü çalıştır.',
            'Sonucu telefonla fotoğrafla.')
        Oneri = 'Care Center > Checkup (varsa).'
        Notlar = @()
    })
    [void]$t.Add(@{
        Anahtar = 'MSI'; Desen = 'MICRO-STAR|MSI'; ModelDesen = ''
        Marka = 'MSI'; Arac = 'MSI Center (Windows uygulaması)'
        Tus = '(yerleşik UEFI testi genellikle yok)'; Tur = 'Windows'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(resmi kaynak bulunamadı)'
        Adimlar = @(
            'MSI dizüstülerinde açılışta çalışan yerleşik donanım testi genellikle bulunmuyor.',
            'Windows''ta MSI Center (eski modellerde Dragon Center) varsa destek (Support) bölümündeki tanılama araçlarına bak.')
        Oneri = 'MSI Center > Support (varsa).'
        Notlar = @()
    })
    foreach ($m in @(
            @{ A = 'MEDION';  D = 'MEDION';           M = 'Medion' },
            @{ A = 'XIAOMI';  D = 'XIAOMI|TIMI|REDMI'; M = 'Xiaomi / RedmiBook' },
            @{ A = 'CASPER';  D = 'CASPER';           M = 'Casper' },
            @{ A = 'MONSTER'; D = 'MONSTER';          M = 'Monster' })) {
        [void]$t.Add(@{
            Anahtar = $m.A; Desen = $m.D; ModelDesen = ''
            Marka = $m.M; Arac = '(bilinen yerleşik tanılama aracı yok)'
            Tus = '-'; Tur = 'Yok'; FwYararli = $false; Durum = 'dogrulanamadi'
            Kaynak = '(resmi kaynak bulunamadı)'
            Adimlar = @(
                'Bu marka için yerleşik bir donanım tanılama aracı bilinmiyor.',
                'Bu araç setinin kendi testleri (disk, batarya, RAM, yük testi) bu boşluğu büyük ölçüde kapatır.')
            Oneri = 'Araç setinin kendi testleri.'
            Notlar = @('İstersen BIOS''a girip (genelde F2 veya Del) disk, bellek ve bataryanın tanındığını kontrol edebilirsin.')
        })
    }
    return $t
}

function Get-MarkaGenelTalimat {
    return @{
        Anahtar = 'GENEL'; Desen = ''; ModelDesen = ''
        Marka = 'Bilinmeyen marka'; Arac = 'Üreticinin yerleşik tanılaması (varsa)'
        Tus = 'genelde F2 / F10 / F12 / Esc'; Tur = 'Bilinmiyor'; FwYararli = $false; Durum = 'dogrulanamadi'
        Kaynak = '(genel yönerge)'
        Adimlar = @(
            'Açılışta ekranda yazan tuşlara bak; genelde F2 / F10 / F12 / Esc.',
            'Önyükleme menüsünde (genelde F12 veya Esc) "Diagnostics" / "Tanılama" seçeneği varsa onu seç.',
            'Yoksa BIOS''ta (genelde F2 veya Del) "Diagnostics" adlı bir bölüm olup olmadığına bak.',
            'Test sonucu ekranını telefonla fotoğrafla.')
        Oneri = 'Varsa hızlı test.'
        Notlar = @('"Recovery", "Reset" veya fabrika ayarlarına dönüş seçeneklerine BASMA – veriler silinebilir.')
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
    Write-Bolum 'Marka Donanım Testi' 'Magenta'
    $u = $(if ($Cihaz.Uretici) { $Cihaz.Uretici } else { '(okunamadı)' })
    $m = $(if ($Cihaz.Goster) { $Cihaz.Goster } else { '(okunamadı)' })
    Write-Satir 'Üretici' $u
    Write-Satir 'Model' $m
    Write-Satir 'Tanılama aracı' ([string]$Bilgi.Arac) 'Cyan'
    if ($Bilgi.Tur -eq 'UEFI' -or $Bilgi.Tur -eq 'Bilinmiyor') { Write-Satir 'Açılış tuşu' ([string]$Bilgi.Tus) 'Yellow' }
    if ($Bilgi.Oneri) { Write-Satir 'Önerilen test' ([string]$Bilgi.Oneri) }
    Write-Host ''
    Write-Talimat -Satirlar @($Bilgi.Adimlar) -Baslik ('Adımlar – ' + $Bilgi.Marka)
    foreach ($n in @($Bilgi.Notlar)) {
        if (-not $n) { continue }
        if ($n -match 'BASMA') { Write-Renkli ('    ! ' + $n) 'Yellow' } else { Write-Not $n }
    }
    if ($Bilgi.Durum -ne 'dogrulandi') {
        Write-Not 'Bu bilgi modele göre değişebilir; ekranda farklı bir tuş yazıyorsa ona göre davran.'
    }
    if ($Bilgi.Anahtar -ne 'GENEL') {
        Write-Not 'Ekranda başka tuş görünürse genel kural: genelde F2 / F10 / F12 / Esc.'
    }
}

function Get-MarkaOzet {
    param($Cihaz, $Bilgi)
    $kim = ("$($Cihaz.Uretici) $($Cihaz.Goster)").Trim()
    if (-not $kim) { $kim = 'Cihaz' }
    if ($Bilgi.Tur -eq 'Yok') { return "${kim}: bilinen yerleşik marka tanılama aracı yok" }
    if ($Bilgi.Tur -eq 'Windows') { return "${kim}: marka tanılaması Windows uygulamasıyla – $($Bilgi.Arac)" }
    return "${kim}: açılışta $($Bilgi.Tus) – $($Bilgi.Arac)"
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
        if ($c -match '^(?i)(A|ATLA)$') { return $null }
        Write-Renkli ('    Lütfen ' + ($Gecerli -join ', ') + ' yazıp Enter''a bas.') 'DarkYellow'
    }
    return $null
}

# ---------------------------------------------------------------------
#  Sonucu elle kaydetme
# ---------------------------------------------------------------------
function Add-MarkaTestiSonucu {
    param([string]$AracAd = '')
    if ($global:TT.Otomatik) { return }
    $on = $(if ($AracAd) { "$AracAd" } else { 'Marka testi' })
    Write-Host ''
    Write-Renkli '  Marka testi sonucu:' 'Yellow'
    Write-Renkli '   [1] ' 'Yellow' -AyniSatir; Write-Renkli 'Tümü geçti (hata yok)' 'White'
    Write-Renkli '   [2] ' 'Yellow' -AyniSatir; Write-Renkli 'Hata kodu / hata mesajı verdi' 'White'
    Write-Renkli '   [3] ' 'Yellow' -AyniSatir; Write-Renkli 'Yapılmadı' 'White'
    $s = Read-MarkaSecim 'Seçimin' @('1', '2', '3')
    switch ($s) {
        '1' { Add-Sonuc -Adim $script:MarkaAdim -Durum 'IYI' -Deger "${on}: tüm testler geçti" }
        '2' {
            $kod = Read-Metin 'Hata kodu / mesajı (fotoğraftaki gibi)'
            $d = "${on}: hata kodu verdi"
            if ($kod) { $d += " ($kod)" }
            Add-Sonuc -Adim $script:MarkaAdim -Durum 'UYARI' -Deger $d -Not 'Hata kodunun anlamı üreticinin destek sayfasından veya servisten öğrenilebilir; ekran fotoğrafını sakla.'
        }
        default { Add-Sonuc -Adim $script:MarkaAdim -Durum 'ATLANDI' -Deger "${on}: yapılmadı" }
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
            Write-Rozet 'BILGI' 'Rapor kaydedildi.'
            return $true
        }
        Write-Rozet 'BILGI' 'Rapor modülü yüklü değil; rapor kaydedilemedi.'
    } catch {
        Write-Rozet 'ATLANDI' ('Rapor yazılamadı – ' + (Get-KisaHata $_))
    }
    return $false
}

function Remove-SonMarkaKaydi {
    # Yeniden baslatma basarisiz olursa "baslatildi" kaydini geri al
    try {
        $l = $global:TT.Sonuclar
        for ($i = $l.Count - 1; $i -ge 0; $i--) {
            if ($l[$i].Adim -eq $script:MarkaAdim -and $l[$i].Deger -like 'Marka testi yeniden başlatma ile başlatıldı*') { $l.RemoveAt($i); return }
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
        Write-Rozet 'BILGI' ('[deneme modu] çalıştırılmadı: shutdown ' + ($arg -join ' '))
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
    Write-Renkli '  Yeniden başlatma seçenekleri:' 'Yellow'
    Write-Renkli '   [1] ' 'Yellow' -AyniSatir
    if ($uefi -eq $false) {
        Write-Renkli 'BIOS/UEFI ekranına yeniden başlat ' 'DarkGray' -AyniSatir
        Write-Renkli '(bu cihazda kullanılamıyor: eski BIOS modu)' 'DarkGray'
    } else {
        Write-Renkli 'BIOS/UEFI ekranına yeniden başlat' 'White'
    }
    Write-Renkli '   [2] ' 'Yellow' -AyniSatir; Write-Renkli ('Normal yeniden başlat (tuşa kendim basacağım: ' + $Bilgi.Tus + ')') 'White'
    Write-Renkli '   [3] ' 'Yellow' -AyniSatir; Write-Renkli 'İptal' 'White'
    if ($Bilgi.FwYararli) {
        Write-Not 'Bu markada tanılama BIOS/UEFI ekranının içinde: [1] uygun.'
    } else {
        Write-Not ('Bu markada tanılama açılış tuşuyla açılıyor: [2] önerilir; yeniden başlarken ' + $Bilgi.Tus + ' tuşuna bas.')
    }
    $s = Read-MarkaSecim 'Seçimin' @('1', '2', '3')
    if ($s -eq '1' -and $uefi -eq $false) {
        Write-Rozet 'BILGI' 'Bu cihaz eski BIOS modunda; doğrudan BIOS ekranına başlatma desteklenmiyor. Normal yeniden başlatma kullanılabilir.'
        $s = Read-MarkaSecim 'Normal yeniden başlatma için 2, iptal için 3' @('2', '3')
    }
    if ($s -ne '1' -and $s -ne '2') {
        Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger 'Marka testi talimatları gösterildi (yeniden başlatma iptal edildi)' -Not (Get-MarkaOzet $Cihaz $Bilgi)
        return $false
    }

    Write-Host ''
    Write-Rozet 'DIKKAT' 'Açık tüm programlar kapanacak; kaydedilmemiş işler kaybolur. Bu pencere de kapanacak.'
    $onay = Read-EH 'Şimdi yeniden başlatılsın mı?'
    if ($onay -ne 'E') {
        Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger 'Marka testi talimatları gösterildi (yeniden başlatma onaylanmadı)' -Not (Get-MarkaOzet $Cihaz $Bilgi)
        return $false
    }

    # Oturum bitecegi icin sonucu once kaydet, raporu yaz
    $yol = $(if ($s -eq '1') { 'BIOS/UEFI ekranına' } else { 'normal' })
    Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger 'Marka testi yeniden başlatma ile başlatıldı; sonuç cihaz ekranında' -Not ((Get-MarkaOzet $Cihaz $Bilgi) + " · yeniden başlatma: $yol")
    $null = Save-MarkaRaporu

    $tamam = Invoke-MarkaKapatmaKomutu -Aygit:($s -eq '1')
    if (-not $tamam -and $s -eq '1') {
        Write-Rozet 'BILGI' 'Doğrudan BIOS/UEFI ekranına yeniden başlatılamadı (cihaz desteklemiyor veya yetki gerekli).'
        $c = Read-EH ('Normal yeniden başlatma yapılsın mı? (açılışta ' + $Bilgi.Tus + ' tuşuna sen basacaksın)')
        if ($c -eq 'E') {
            $s = '2'
            $tamam = Invoke-MarkaKapatmaKomutu
        }
    }
    if (-not $tamam) {
        Remove-SonMarkaKaydi
        Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger 'Marka testi talimatları gösterildi (yeniden başlatma yapılmadı)' -Not (Get-MarkaOzet $Cihaz $Bilgi)
        Write-Not 'İstersen Windows''u kendin yeniden başlatıp açılışta yukarıdaki tuşa basabilirsin.'
        $null = Save-MarkaRaporu
        return $false
    }

    Write-Host ''
    Write-Rozet 'BILGI' 'Bilgisayar birkaç saniye içinde yeniden başlayacak.'
    if ($s -eq '2') {
        Write-Renkli ('    Ekran karardığı anda ' + $Bilgi.Tus + ' tuşuna art arda basmaya başla.') 'Yellow'
    } else {
        Write-Renkli '    BIOS/UEFI ekranı açılınca yukarıdaki adımları izle.' 'Yellow'
    }
    Write-Not 'Test bitince Windows açıldığında aracı yeniden başlatıp "Marka Donanım Testi" bölümünde sonucu girebilirsin.'
    return $true
}

# ---------------------------------------------------------------------
#  Ana akis
# ---------------------------------------------------------------------
function Invoke-MarkaTesti {
    try {
        if (-not $global:TT) { return }
        if (-not $global:TT.AktifTur) { $global:TT.AktifTur = 'Marka Donanım Testi' }

        $cihaz = Get-MarkaCihaz
        $bilgi = Get-MarkaTanilama -Uretici $cihaz.Uretici -Aile $cihaz.Aile

        # Otomatik mod: hicbir soru yok, asla yeniden baslatma yok
        if ($global:TT.Otomatik) {
            Show-MarkaTalimati -Cihaz $cihaz -Bilgi $bilgi
            Write-Host ''
            Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger (Get-MarkaOzet $cihaz $bilgi) -Not ('Talimat: ' + ((@($bilgi.Adimlar) | Select-Object -First 3) -join ' / ') + ' (otomatik modda yeniden başlatma yapılmaz)')
            return
        }

        Write-Bolum 'Marka Donanım Testi (isteğe bağlı)' 'Magenta'
        Write-Not 'Üreticinin kendi donanım testi, Windows dışında çalışır ve bazı arızaları daha net gösterir.'
        $once = Read-EH 'Marka testini zaten yaptın mı?'
        if ($once -eq 'E') {
            Add-MarkaTestiSonucu -AracAd ($bilgi.Marka + ' tanılaması')
            return
        }

        Show-MarkaTalimati -Cihaz $cihaz -Bilgi $bilgi
        Write-Host ''

        if ($bilgi.Tur -eq 'Windows') {
            Write-Not 'Bu markada test Windows içinden yapılır; yeniden başlatma gerekmez.'
            $c = Read-EH 'Testi şimdi uygulamayla yapacak mısın?'
            if ($c -eq 'E') {
                Wait-Enter 'Test bitince buraya dönüp Enter''a bas...'
                Add-MarkaTestiSonucu -AracAd ($bilgi.Marka + ' tanılaması')
            } elseif ($c -eq 'H') {
                Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger 'Marka testi talimatları gösterildi' -Not (Get-MarkaOzet $cihaz $bilgi)
            } else {
                Add-Sonuc -Adim $script:MarkaAdim -Durum 'ATLANDI' -Deger 'Marka testi – kullanıcı tarafından atlandı'
            }
            return
        }
        if ($bilgi.Tur -eq 'Yok') {
            Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger (Get-MarkaOzet $cihaz $bilgi)
            return
        }

        Write-Talimat -Baslik 'Bilmen gerekenler' -Satirlar @(
            'Bu test için bilgisayarın yeniden başlatılması gerekir; önce satıcının iznini al.',
            'Yeniden başlatınca bu pencere ve açık tüm programlar kapanır.',
            'Test sonucu laptopun kendi ekranında görünür; sonucu telefonla fotoğrafla.',
            'Windows tekrar açılınca aracı yeniden başlatıp bu bölümde "zaten yaptım" diyerek sonucu girebilirsin.')
        Write-Host ''
        $c = Read-EH 'Yeniden başlatmak istiyor musun?'
        switch ($c) {
            'E' { $null = Invoke-MarkaYenidenBaslat -Cihaz $cihaz -Bilgi $bilgi }
            'H' { Add-Sonuc -Adim $script:MarkaAdim -Durum 'BILGI' -Deger 'Marka testi talimatları gösterildi' -Not (Get-MarkaOzet $cihaz $bilgi) }
            default { Add-Sonuc -Adim $script:MarkaAdim -Durum 'ATLANDI' -Deger 'Marka testi – kullanıcı tarafından atlandı' }
        }
    } catch [System.Management.Automation.PipelineStoppedException] {
        throw
    } catch {
        try { Add-Sonuc -Adim $script:MarkaAdim -Durum 'ATLANDI' -Deger ('Marka testi – ' + (Get-KisaHata $_)) } catch { }
    }
}
