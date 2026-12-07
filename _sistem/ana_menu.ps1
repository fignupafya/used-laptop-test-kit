# =====================================================================
#  ana_menu.ps1  -  Ikinci el laptop test araci (ana menu)
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
#  Kullanim:  powershell -NoProfile -ExecutionPolicy Bypass -File ana_menu.ps1 [-OtoTest]
#     -OtoTest : yalnizca otomatik adimlari (sistem, guvenlik, batarya, disk, hata gecmisi,
#                aygit yoneticisi, ag; parlaklik yalnizca bilgi olarak) soru sormadan
#                calistirir, rapor yazar ve cikar.
#  (Test* parametreleri yalnizca gelistirme amaclidir; normal kullanimda gerekmez.)
# =====================================================================
param(
    [switch]$OtoTest,
    [string]$TestKultur = '',
    [switch]$TestAscii,
    [string]$TestMimari = '',
    [string]$TestEksikArac = '',
    [switch]$TestSaltOkunur
)

$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference    = 'SilentlyContinue'
Set-StrictMode -Off

# ---------------------------------------------------------------------
#  Kultur: ayristirma ve buyuk/kucuk harf karsilastirmalari kulturden
#  bagimsiz olmali (Turkce 'i'/'I' sorunu, virgullu ondalik vb.).
#  Gosterilen sayilar ortak.ps1'de acikca tr-TR ile bicimlenir.
# ---------------------------------------------------------------------
if ($TestKultur) {
    try {
        $tk = [Globalization.CultureInfo]::GetCultureInfo($TestKultur)
        [Threading.Thread]::CurrentThread.CurrentCulture = $tk
        [Threading.Thread]::CurrentThread.CurrentUICulture = $tk
    } catch { }
}
try { [Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture } catch { }

try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

$SistemDizini = $PSScriptRoot
if (-not $SistemDizini) { $SistemDizini = Split-Path -Parent $MyInvocation.MyCommand.Path }
$KokDizin = Split-Path -Parent $SistemDizini

function Write-SadeceSayfalar {
    # Program calisamadiginda kullanicinin yine de kullanabilecegi tarayici sayfalari
    param([string]$Sebep)
    Write-Host ''
    Write-Host ('  [ BİLGİ   ] ' + $Sebep) -ForegroundColor Cyan
    Write-Host '  Otomatik testler bu bilgisayarda çalıştırılamıyor. Tarayıcı sayfaları yine de kullanılabilir:' -ForegroundColor Gray
    Write-Host ('    ' + (Join-Path $KokDizin 'KONTROL_LISTESI.html')) -ForegroundColor White
    foreach ($s in @('ekran.html', 'klavye_touchpad.html', 'ses.html', 'kamera_mikrofon.html')) {
        Write-Host ('    ' + (Join-Path (Join-Path $SistemDizini 'test_sayfalari') $s)) -ForegroundColor White
    }
    Write-Host ''
    if (-not $OtoTest) {
        try { Invoke-Item -LiteralPath (Join-Path $KokDizin 'KONTROL_LISTESI.html') -ErrorAction Stop } catch { }
        try { $null = Read-Host '  Çıkmak için Enter' } catch { }
    }
}

# ---------------------------------------------------------------------
#  On kontroller: PowerShell surumu, 64-bit, dil modu
# ---------------------------------------------------------------------
if ($PSVersionTable.PSVersion.Major -lt 5) {
    Write-SadeceSayfalar ('PowerShell ' + $PSVersionTable.PSVersion.ToString() + ' bulundu; en az 5.1 gerekir (Windows 10 / 11).')
    exit 3
}

# 32-bit PowerShell (SysWOW64) ile acildiysa 64-bit PowerShell ile yeniden baslat
try {
    if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess -and $env:TT_64BIT_DENENDI -ne '1') {
        $ps64 = Join-Path $env:SystemRoot 'Sysnative\WindowsPowerShell\v1.0\powershell.exe'
        if (Test-Path -LiteralPath $ps64) {
            $env:TT_64BIT_DENENDI = '1'
            $arg = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $MyInvocation.MyCommand.Path)
            foreach ($k in @($PSBoundParameters.Keys)) {
                $v = $PSBoundParameters[$k]
                if ($v -is [System.Management.Automation.SwitchParameter]) { if ($v.IsPresent) { $arg += "-$k" } }
                else { $arg += "-$k"; $arg += [string]$v }
            }
            & $ps64 @arg
            exit $LASTEXITCODE
        }
    }
} catch { }

if ([string]$ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') {
    Write-SadeceSayfalar 'PowerShell bu bilgisayarda kısıtlı modda çalışıyor (kurumsal güvenlik ilkesi).'
    exit 4
}

# ---------------------------------------------------------------------
#  Moduller
# ---------------------------------------------------------------------
$ModulDizini = Join-Path $SistemDizini 'moduller'
$modulYuklemeHatasi = @()
# Zorunlu moduller: biri eksikse program calismaz.
foreach ($m in @('ortak.ps1', 'rapor.ps1', 'sistem_bilgisi.ps1', 'batarya.ps1', 'disk.ps1', 'ag.ps1')) {
    $yol = Join-Path $ModulDizini $m
    try {
        if (-not (Test-Path -LiteralPath $yol)) { throw "dosya yok" }
        . $yol
    } catch {
        $modulYuklemeHatasi += "$m ($($_.Exception.Message))"
    }
}
# Ek moduller: biri eksik / bozuksa yalnizca ilgili adimlar atlanir.
$global:TT_EksikModul = @()
foreach ($m in @('guvenlik.ps1', 'saglik_gecmisi.ps1', 'parlaklik.ps1', 'marka_testi.ps1')) {
    $yol = Join-Path $ModulDizini $m
    try {
        if (-not (Test-Path -LiteralPath $yol)) { throw "dosya yok" }
        . $yol
    } catch {
        $global:TT_EksikModul += $m
    }
}
if ($modulYuklemeHatasi.Count -gt 0 -or -not (Get-Command Initialize-TT -ErrorAction SilentlyContinue)) {
    Write-Host ''
    Write-Host '  [ UYARI   ] Program dosyaları eksik veya bozuk:' -ForegroundColor Red
    foreach ($h in $modulYuklemeHatasi) { Write-Host "              $h" -ForegroundColor Yellow }
    Write-Host '  USB bellekteki _sistem\moduller klasörünü kontrol et.' -ForegroundColor Gray
    if (-not $OtoTest) { try { $null = Read-Host '  Çıkmak için Enter' } catch { } }
    exit 1
}

Initialize-TT -Kok $KokDizin -Otomatik:$OtoTest
Initialize-Konsol -ZorlaUyumlu:$TestAscii
try { $OutputEncoding = [Console]::OutputEncoding } catch { }
Initialize-Ortam -TestMimari $TestMimari
$global:TT.Yonetici = Test-Yonetici
$global:TT.SModu = Get-SModu
if ($TestEksikArac) { $global:TT.TestEksik = @($TestEksikArac -split '[,;]' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
$global:TT.TestSaltOkunur = [bool]$TestSaltOkunur
$global:TT_Job = $null

if ($global:TT.WinMajor -lt 10) {
    Write-SadeceSayfalar ("Bu araç Windows 10 veya 11 gerektirir (bulunan: $($global:TT.WinAd), derleme $($global:TT.Derleme)).")
    exit 2
}

try { $Host.UI.RawUI.WindowTitle = 'İkinci El Laptop Test Aracı' } catch { }
if (-not $OtoTest) {
    try {
        $raw = $Host.UI.RawUI
        if ($raw.WindowSize.Width -lt 100) {
            $buf = $raw.BufferSize
            if ($buf.Width -lt 110) { $buf.Width = 110; $raw.BufferSize = $buf }
            $ws = $raw.WindowSize; $ws.Width = [Math]::Min(110, $raw.MaxPhysicalWindowSize.Width); $raw.WindowSize = $ws
        }
    } catch { }
}

# Internetten gelen dosyalarin engelini sessizce kaldir (salt okunur bellekte sessizce basarisiz olur)
try {
    if (Get-Command Unblock-File -ErrorAction SilentlyContinue) {
        foreach ($d in @('araclar', '_sistem')) {
            Get-ChildItem -LiteralPath (Join-Path $KokDizin $d) -Recurse -File -ErrorAction SilentlyContinue |
                Unblock-File -ErrorAction SilentlyContinue
        }
    }
} catch { }

# ---------------------------------------------------------------------
#  Uyumluluk ozeti
# ---------------------------------------------------------------------
function Write-Uyumluluk {
    Write-Bolum 'Uyumluluk' 'DarkCyan'
    $psS = "$($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)"
    $w = $global:TT.WinAd
    if ($global:TT.WinSurum) { $w += " $($global:TT.WinSurum)" }
    $w += " (derleme $($global:TT.Derleme)) · $($global:TT.Mimari) · PowerShell $psS"
    if ($global:TT.Derleme -gt 0 -and $global:TT.Derleme -lt 17763) {
        Write-Rozet 'DIKKAT' ($w + ' · eski Windows 10 sürümü; bazı ölçümler eksik kalabilir')
    } else {
        Write-Rozet 'IYI' $w
    }
    if ($global:TT.Mimari -eq 'ARM64') {
        Write-Rozet 'BILGI' 'ARM64 işlemci: donanım sürücüsü gerektiren araçlar bu cihazda çalışmaz; ilgili adımlar atlanır.'
    }

    $y = 'Yönetici: ' + $(if ($global:TT.Yonetici) { 'evet' } else { 'hayır' }) + ' · S modu: ' + $(if ($global:TT.SModu) { 'açık' } else { 'kapalı' })
    if ($global:TT.SModu) {
        Write-Rozet 'UYARI' ($y + ' — .exe araçlar çalışmaz; tarayıcı sayfaları ve Windows ölçümleri kullanılır')
    } elseif (-not $global:TT.Yonetici) {
        Write-Rozet 'DIKKAT' ($y + ' — disk S.M.A.R.T. ve bazı ölçümler sınırlı kalır')
        Write-Not 'Tam ölçüm için BASLAT.bat ile başlatıp yönetici izni sorusuna "Evet" demen önerilir.'
    } else {
        Write-Rozet 'IYI' $y
    }

    $g = @{ hazir = @(); yonetici = @(); uyumsuz = @(); yok = @(); smodu = @() }
    foreach ($k in @($global:TT_AracTanim.Keys)) {
        $b = Get-AracBilgi $k
        $g[$b.Durum] += $b.Ad
    }
    if ($g.hazir.Count -gt 0)    { Write-Rozet 'IYI' ('Hazır araçlar: ' + ($g.hazir -join ', ')) }
    if ($g.yonetici.Count -gt 0) { Write-Rozet 'DIKKAT' ('Yönetici yetkisi isteyen: ' + ($g.yonetici -join ', ') + ' (yerine Windows bilgisi kullanılır)') }
    if ($g.uyumsuz.Count -gt 0)  { Write-Rozet 'BILGI' ('Bu cihazda çalışmayan: ' + ($g.uyumsuz -join ', ') + ' (adımları atlanır)') }
    if ($g.yok.Count -gt 0)      { Write-Rozet 'ATLANDI' ('Bulunamayan: ' + ($g.yok -join ', ') + ' (araclar klasörü eksik olabilir)') }
    if ($global:TT_Ascii)        { Write-Rozet 'BILGI' 'Konsol sınırlı karakter modunda; bazı semboller sade gösterilir.' }
    $eksikM = @($global:TT_EksikModul)
    if ($eksikM.Count -gt 0) {
        Write-Rozet 'ATLANDI' ('Yüklenemeyen program dosyası: ' + ($eksikM -join ', ') + ' (ilgili adımlar atlanır; _sistem\moduller klasörünü kontrol et)')
    }

    $ozet = "$w · yönetici: " + $(if ($global:TT.Yonetici) { 'evet' } else { 'hayır' })
    if ($g.uyumsuz.Count -gt 0) { $ozet += ' · çalışmayan: ' + ($g.uyumsuz -join ', ') }
    if ($g.yok.Count -gt 0) { $ozet += ' · bulunamayan: ' + ($g.yok -join ', ') }
    if ($eksikM.Count -gt 0) { $ozet += ' · yüklenemeyen modül: ' + ($eksikM -join ', ') }
    Set-Cihaz 'Uyumluluk' $ozet
}

# ---------------------------------------------------------------------
#  Ozet tablosu
# ---------------------------------------------------------------------
function Write-Ozet {
    param([string]$Tur)
    $liste = @($global:TT.Sonuclar | Where-Object { $_.Tur -eq $Tur })
    Write-Host ''
    Write-Cizgi -Renk 'Green' -Karakter '═'
    Write-Renkli '  ' -AyniSatir
    Write-Renkli (" $Tur · ÖZET ") 'Black' -AyniSatir -Arka 'Green'
    Write-Renkli ''
    Write-Cizgi -Renk 'Green' -Karakter '═'
    if ($liste.Count -eq 0) { Write-Not 'Kayıtlı sonuç yok.'; return }
    $gen = Get-KonsolGenislik
    $adG = 23
    if ($gen -lt 70) { $adG = 16 }
    $degerG = $gen - 2 - $adG - 11 - 2
    if ($degerG -lt 10) { $degerG = 10 }
    foreach ($r in $liste) {
        $rb = Get-RozetBilgi $r.Durum
        $ad = [string]$r.Adim
        if ($ad.Length -gt ($adG - 1)) { $ad = $ad.Substring(0, $adG - 2) + '…' }
        $d = [string]$r.Deger
        if ($d.Length -gt $degerG) { $d = $d.Substring(0, $degerG - 1) + '…' }
        Write-Renkli ('  ' + $ad.PadRight($adG)) 'Gray' -AyniSatir
        Write-Renkli ('[ ' + ([string]$rb.Metin).PadRight(7) + ' ]') $rb.Renk -AyniSatir
        Write-Renkli (' ' + $d) 'White'
    }
    $s = Get-DurumSayilari $liste
    Write-Cizgi -Renk 'DarkGray'
    Write-Renkli '  Toplam:  ' 'Gray' -AyniSatir
    foreach ($k in $s.Keys) {
        $rb = Get-RozetBilgi $k
        Write-Renkli ($rb.Metin + ' ' + $s[$k] + '   ') $rb.Renk -AyniSatir
    }
    Write-Renkli ''

    # One cikanlar: bu turdaki tum UYARI ve DIKKAT satirlari
    Write-Host ''
    Write-Renkli '  Öne çıkanlar' 'White'
    $one = Get-OneCikanlar $liste
    if ($one.Count -eq 0) {
        Write-Renkli ('    ' + $script:TT_OneCikanYok) 'Green'
        return
    }
    $genis = $gen - 2 - 11 - 2
    if ($genis -lt 20) { $genis = 20 }
    foreach ($r in $one) {
        $rb = Get-RozetBilgi $r.Durum
        $m = [string]$r.Adim + ': ' + [string]$r.Deger
        if ($m.Length -gt $genis) { $m = $m.Substring(0, $genis - 1) + '…' }
        Write-Renkli '  ' -AyniSatir
        Write-Renkli ('[ ' + ([string]$rb.Metin).PadRight(7) + ' ]') $rb.Renk -AyniSatir
        Write-Renkli (' ' + $m) 'White'
    }
}

function Invoke-ModulKomutu {
    # Ek modul fonksiyonunu cagirir; modul yuklenemediyse anlasilir bir sebeple adim atlanir.
    param([string]$Komut, [string]$Modul)
    if (-not (Get-Command $Komut -CommandType Function -ErrorAction SilentlyContinue)) {
        throw "program dosyası yüklenemedi ($Modul)"
    }
    & $Komut
}

function Write-RaporKaydi {
    try {
        $y = Save-Rapor
        Write-Host ''
        Write-Rozet 'BILGI' 'Rapor kaydedildi:'
        Write-Renkli ('    ' + $global:TT.RaporDizini) 'Cyan'
        return $y
    } catch {
        Write-Rozet 'ATLANDI' ('Rapor yazılamadı – ' + (Get-KisaHata $_))
        return $null
    }
}

function Reset-TurSonuclari {
    param([string]$Tur)
    $kalan = New-Object System.Collections.ArrayList
    foreach ($r in $global:TT.Sonuclar) { if ($r.Tur -ne $Tur) { [void]$kalan.Add($r) } }
    $global:TT.Sonuclar = $kalan
}

# ---------------------------------------------------------------------
#  Etkilesimli sayfa testleri
# ---------------------------------------------------------------------
function Invoke-SayfaTesti {
    param([string]$Ad, [string]$Sayfa, [string[]]$Talimat, [string]$Soru = 'Sorun var mı?', [scriptblock]$Ek = $null)
    $yol = $Sayfa
    if (-not [IO.Path]::IsPathRooted($Sayfa)) { $yol = Join-Path $global:TT.SayfaDizini $Sayfa }
    Open-Sayfa $yol
    Write-Rozet 'BILGI' ('Test sayfası tarayıcıda açıldı: ' + (Split-Path -Leaf $yol))
    Write-Host ''
    Write-Talimat $Talimat
    Write-Host ''
    if ($Ek) { try { & $Ek } catch { } }
    $c = Read-EH $Soru
    switch ($c) {
        'H' { Add-Sonuc -Adim $Ad -Durum 'IYI' -Deger "${Ad}: sorun gözlenmedi" }
        'E' {
            $not = Read-Metin 'Kısa not (ne gözlendi?)'
            $d = "${Ad}: kullanıcı sorun bildirdi"
            Add-Sonuc -Adim $Ad -Durum 'UYARI' -Deger $d -Not $not
        }
        default { Add-Sonuc -Adim $Ad -Durum 'ATLANDI' -Deger "$Ad – kullanıcı tarafından atlandı" }
    }
}

# ---------------------------------------------------------------------
#  HIZLI TUR
# ---------------------------------------------------------------------
function Start-HizliTur {
    $tur = 'Hızlı Tur'
    $global:TT.AktifTur = $tur
    Reset-TurSonuclari $tur
    try { $null = Initialize-RaporDizini } catch { Write-Rozet 'ATLANDI' ('Rapor klasörü oluşturulamadı – ' + (Get-KisaHata $_)) }

    $adimlar = @(
        @{ Ad = 'Sistem Bilgisi'; Grup = 'Cihaz bilgisi'; Blok = { Invoke-SistemBilgisi } },
        @{ Ad = 'Güvenlik'; Grup = 'Güvenlik'; Blok = { Invoke-ModulKomutu 'Invoke-GuvenlikKontrolu' 'guvenlik.ps1' } },
        @{ Ad = 'Batarya'; Grup = 'Donanım sağlığı'; Blok = { Invoke-Batarya } },
        @{ Ad = 'Disk Sağlığı'; Grup = 'Donanım sağlığı'; Blok = { Invoke-Disk } },
        @{ Ad = 'Donanım Hata Geçmişi'; Grup = 'Donanım sağlığı'; Blok = { Invoke-ModulKomutu 'Invoke-DonanimHataGecmisi' 'saglik_gecmisi.ps1' } },
        @{ Ad = 'Aygıt Yöneticisi'; Grup = 'Donanım sağlığı'; Blok = { Invoke-ModulKomutu 'Invoke-AygitHatalari' 'saglik_gecmisi.ps1' } },
        @{ Ad = 'Wi-Fi ve Bluetooth'; Grup = 'Donanım sağlığı'; Blok = { Invoke-Ag } },
        @{ Ad = 'Ekran'; Grup = 'Etkileşimli testler'; Blok = {
                Invoke-SayfaTesti -Ad 'Ekran' -Sayfa 'ekran.html' -Talimat @(
                    'Tarayıcıda F11 ile tam ekran yap.',
                    'Tıklayarak veya boşluk tuşuyla renkleri değiştir.',
                    'Her renkte ölü/takılı piksel, leke, renk bozulması ve kenarlarda ışık sızması ara.',
                    'Bitince F11 ile tam ekrandan çık ve bu pencereye dön.')
            } },
        @{ Ad = 'Ekran Parlaklığı'; Grup = 'Etkileşimli testler'; Blok = { Invoke-ModulKomutu 'Invoke-ParlaklikTesti' 'parlaklik.ps1' } },
        @{ Ad = 'Klavye ve Touchpad'; Grup = 'Etkileşimli testler'; Blok = {
                Invoke-SayfaTesti -Ad 'Klavye ve Touchpad' -Sayfa 'klavye_touchpad.html' -Talimat @(
                    'Tüm tuşlara tek tek bas; sayfada basılan tuşlar işaretlenir.',
                    'Fn kombinasyonlarını (ses, parlaklık, klavye ışığı) dene.',
                    'Touchpad ile imleci her köşeye götür; sol/sağ tık ve iki parmak kaydırmayı dene.',
                    'Bitince bu pencereye dön.')
            } },
        @{ Ad = 'Ses'; Grup = 'Etkileşimli testler'; Blok = {
                Invoke-SayfaTesti -Ad 'Ses' -Sayfa 'ses.html' -Talimat @(
                    'Sol ve sağ hoparlör testlerini çal; sesin doğru taraftan geldiğini kontrol et.',
                    'Sesi yükselterek cızırtı/titreşim olup olmadığını dinle.',
                    'Varsa kulaklık girişini de dene.',
                    'Bitince bu pencereye dön.')
            } },
        @{ Ad = 'Kamera ve Mikrofon'; Grup = 'Etkileşimli testler'; Blok = {
                Invoke-SayfaTesti -Ad 'Kamera ve Mikrofon' -Sayfa 'kamera_mikrofon.html' -Talimat @(
                    'Tarayıcı kamera/mikrofon izni isterse "İzin ver" de.',
                    'Görüntünün net olduğunu ve mikrofon seviyesinin konuşunca hareket ettiğini kontrol et.',
                    'Bitince bu pencereye dön.') -Ek {
                    $k = Read-EH 'Sayfada kamera açılmadıysa Windows Kamera uygulamasını açayım mı?'
                    if ($k -eq 'E') { try { Open-Sayfa 'microsoft.windows.camera:' } catch { Write-Rozet 'ATLANDI' 'Kamera uygulaması açılamadı (bu cihazda kamera veya Kamera uygulaması olmayabilir)' } }
                }
            } },
        @{ Ad = 'Şarj Testi (adaptör tak/çıkar)'; Grup = 'Etkileşimli testler'; Blok = { Invoke-SarjTesti } },
        @{ Ad = 'Fiziksel Kontrol'; Grup = 'Etkileşimli testler'; Blok = {
                Invoke-SayfaTesti -Ad 'Fiziksel Kontrol' -Sayfa (Join-Path $global:TT.Kok 'KONTROL_LISTESI.html') -Talimat @(
                    'Açılan kontrol listesindeki maddeleri sırayla gözden geçir.',
                    'Kasa, menteşe, portlar, şarj girişi, vidalar ve etiketlere bak.',
                    'Bitince bu pencereye dön.') -Soru 'Kontrol listesinde sorun görülen madde var mı?'
            } }
    )

    Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    Write-Ozet $tur
    $null = Write-RaporKaydi
}

function Invoke-Adimlar {
    # Adim listesini sirayla, her adimi guvenli sekilde calistirir. Her sonuc adimin rapor bolumuyle (Grup) kaydedilir.
    param($Adimlar, [string]$Tur)
    $toplam = @($Adimlar).Count
    try {
        for ($i = 0; $i -lt $toplam; $i++) {
            $a = $Adimlar[$i]
            $global:TT.AktifGrup = [string]$a.Grup
            Write-AdimBaslik -No ($i + 1) -Toplam $toplam -Ad $a.Ad -Tur $Tur
            Invoke-GuvenliAdim -Ad $a.Ad -Blok $a.Blok
        }
    } finally {
        $global:TT.AktifGrup = ''
    }
}

# ---------------------------------------------------------------------
#  STRES TURU
# ---------------------------------------------------------------------
function Start-SicaklikKaydi {
    param([string]$Csv)
    Stop-SicaklikKaydi
    $global:TT_Job = Start-Job -ArgumentList $Csv, $PID -ScriptBlock {
        param($csv, $ebeveyn)
        $ErrorActionPreference = 'SilentlyContinue'
        $inv = [Globalization.CultureInfo]::InvariantCulture
        if (-not (Test-Path -LiteralPath $csv)) {
            Add-Content -LiteralPath $csv -Value 'Zaman;CPU_Yuk_Yuzde;CPU_Hiz_Yuzde;CPU_MHz;GPU_Yuk_Yuzde;ACPI_Sicaklik_C;Sarj_Yuzde;Adaptor' -Encoding UTF8
        }
        while ($true) {
            # Ana program kapandiysa (pencere kapatildi vb.) kayit da biter
            if (-not (Get-Process -Id $ebeveyn -ErrorAction SilentlyContinue)) { break }
            $yuk = ''; $hiz = ''; $mhz = ''; $gpu = ''; $t = ''; $sarj = ''; $ac = ''
            try { $yuk = [Math]::Round((Get-CimInstance Win32_Processor -OperationTimeoutSec 10 -ErrorAction Stop | Measure-Object -Property LoadPercentage -Average).Average, 0) } catch { }
            try {
                # Islemci hizi: taban frekansa gore yuzde (100 = taban hiz, >100 turbo). Dil bagimsiz CIM sinifi.
                $pi = Get-CimInstance Win32_PerfFormattedData_Counters_ProcessorInformation -Filter "Name='_Total'" -OperationTimeoutSec 10 -ErrorAction Stop
                if ($pi -and $pi.PercentProcessorPerformance -gt 0) {
                    $hiz = [int]$pi.PercentProcessorPerformance
                    if ($pi.ProcessorFrequency -gt 0) { $mhz = [int][Math]::Round($pi.ProcessorFrequency * $pi.PercentProcessorPerformance / 100.0) }
                }
            } catch { }
            try {
                $g = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -OperationTimeoutSec 10 -ErrorAction Stop | Where-Object { $_.Name -like '*engtype_3D*' })
                if ($g.Count -gt 0) {
                    $s = ($g | Measure-Object -Property UtilizationPercentage -Sum).Sum
                    if ($s -gt 100) { $s = 100 }
                    $gpu = [int]$s
                }
            } catch { }
            try {
                $z = @(Get-CimInstance -Namespace 'root\wmi' -ClassName 'MSAcpi_ThermalZoneTemperature' -OperationTimeoutSec 10 -ErrorAction Stop)
                $mx = ($z | ForEach-Object { ($_.CurrentTemperature / 10.0) - 273.15 } | Measure-Object -Maximum).Maximum
                if ($mx -gt 0 -and $mx -lt 150) { $t = [Math]::Round($mx, 1) }
            } catch { }
            try {
                $b = Get-CimInstance Win32_Battery -OperationTimeoutSec 10 -ErrorAction Stop | Select-Object -First 1
                if ($b) {
                    $sarj = $b.EstimatedChargeRemaining
                    if ($b.BatteryStatus -eq 1) { $ac = 'Hayir' } else { $ac = 'Evet' }
                }
            } catch { }
            try {
                $satir = [string]::Format($inv, '{0};{1};{2};{3};{4};{5};{6};{7}', (Get-Date).ToString('yyyy-MM-dd HH:mm:ss', $inv), $yuk, $hiz, $mhz, $gpu, $t, $sarj, $ac)
                Add-Content -LiteralPath $csv -Value $satir -Encoding UTF8
            } catch { }
            Start-Sleep -Seconds 5
        }
    }
}

function Stop-SicaklikKaydi {
    try {
        if ($global:TT_Job) {
            Stop-Job -Job $global:TT_Job -ErrorAction SilentlyContinue
            Remove-Job -Job $global:TT_Job -Force -ErrorAction SilentlyContinue
        }
    } catch { }
    $global:TT_Job = $null
}

function Write-SicaklikOzeti {
    param([string]$Csv)
    try {
        if (-not (Test-Path -LiteralPath $Csv)) { return }
        $v = @(Import-Csv -LiteralPath $Csv -Delimiter ';' -ErrorAction Stop)
        if ($v.Count -eq 0) { return }
        $yukler = @($v | ForEach-Object { ConvertTo-Sayi $_.CPU_Yuk_Yuzde } | Where-Object { $null -ne $_ })
        $gpuler = @($v | ForEach-Object { ConvertTo-Sayi $_.GPU_Yuk_Yuzde } | Where-Object { $null -ne $_ })
        $isilar = @($v | ForEach-Object { ConvertTo-Sayi $_.ACPI_Sicaklik_C } | Where-Object { $null -ne $_ })
        $notlar = @()
        $m = "Kayıt: $($v.Count) ölçüm"
        if ($yukler.Count -gt 0) { $m += " · en yüksek CPU yükü %" + (Format-Sayi ($yukler | Measure-Object -Maximum).Maximum) }
        if ($gpuler.Count -gt 0) { $m += " · en yüksek GPU yükü %" + (Format-Sayi ($gpuler | Measure-Object -Maximum).Maximum) }

        # Yuk altindaki islemci hizi (CPU yuku >= 80 olan olcumler)
        $durum = 'BILGI'
        $yukluHiz = @($v | Where-Object { (ConvertTo-Sayi $_.CPU_Yuk_Yuzde) -ge 80 -and $null -ne (ConvertTo-Sayi $_.CPU_Hiz_Yuzde) })
        if ($yukluHiz.Count -ge 6) {
            # Ilk olcumler turbo etkisi tasir; kalici hiz icin son yarinin ortancasi kullanilir
            $son = @($yukluHiz | Select-Object -Last ([Math]::Max(3, [int]($yukluHiz.Count / 2))))
            $yuzdeler = @($son | ForEach-Object { ConvertTo-Sayi $_.CPU_Hiz_Yuzde } | Sort-Object)
            $ortanca = $yuzdeler[[int][Math]::Floor($yuzdeler.Count / 2)]
            $mhzler = @($son | ForEach-Object { ConvertTo-Sayi $_.CPU_MHz } | Where-Object { $null -ne $_ -and $_ -gt 0 } | Sort-Object)
            $mhzMetin = ''
            if ($mhzler.Count -gt 0) { $mhzMetin = ' (~' + (Format-Sayi $mhzler[[int][Math]::Floor($mhzler.Count / 2)]) + ' MHz)' }
            if ($ortanca -lt 80) {
                $durum = 'DIKKAT'
                $m += " · yük altında işlemci hızı taban hızın %" + (Format-Sayi $ortanca) + "'ine düştü$mhzMetin"
                $notlar += 'Uzun yükte işlemci taban hızının belirgin altına indi; ısınma kaynaklı yavaşlama (throttling) olabilir. Fan ve hava kanalları kontrol edilmeli.'
            } else {
                $durum = 'IYI'
                $m += " · yük altında işlemci hızı taban hızın %" + (Format-Sayi $ortanca) + "'i$mhzMetin"
                $notlar += 'Uzun yükte işlemci taban hızının altına düşmedi (100 = taban hız, üstü turbo).'
            }
        } elseif ($yukler.Count -gt 0) {
            $notlar += 'Yük altında yeterli ölçüm yok; işlemci hızı değerlendirilemedi.'
        }

        # ACPI sicaklik: bircok laptopta sabit/sahte deger verir -> degismiyorsa gosterme
        if ($isilar.Count -ge 6) {
            $fark = ($isilar | Measure-Object -Maximum).Maximum - ($isilar | Measure-Object -Minimum).Minimum
            if ($fark -lt 0.5) {
                $notlar += 'Bu cihazın ACPI sıcaklık sensörü sabit değer veriyor (gerçek CPU sıcaklığı değil); dikkate alınmadı. Sıcaklık için OCCT/HWiNFO değerleri esas alınır.'
            } else {
                $notlar += 'ACPI bölge sıcaklığı en yüksek ' + (Format-Sayi ($isilar | Measure-Object -Maximum).Maximum 1) + ' °C (yaklaşık; çoğu cihazda CPU çekirdek sıcaklığından düşüktür).'
            }
        }
        $notlar += 'Ayrıntı: sicaklik_log.csv'
        Add-Sonuc -Adim 'Yük kaydı' -Durum $durum -Deger $m -Not ($notlar -join ' ')
    } catch { }
}

function Close-StresAraclari {
    $adlar = @('OCCT*', 'FurMark*', 'furmark*')
    foreach ($ad in $adlar) {
        try {
            Get-Process -Name $ad -ErrorAction SilentlyContinue | ForEach-Object {
                try { [void]$_.CloseMainWindow() } catch { }
            }
        } catch { }
    }
    Start-Sleep -Seconds 2
    foreach ($ad in $adlar) {
        try { Get-Process -Name $ad -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue } catch { }
    }
}

function Start-StresTuru {
    $tur = 'Stres Turu'
    $global:TT.AktifTur = $tur
    Reset-TurSonuclari $tur
    try { $null = Initialize-RaporDizini } catch { Write-Rozet 'ATLANDI' ('Rapor klasörü oluşturulamadı – ' + (Get-KisaHata $_)) }
    $csv = $null
    if ($global:TT.RaporDizini) { $csv = Join-Path $global:TT.RaporDizini 'sicaklik_log.csv' }

    $adimlar = @(
        @{ Ad = 'Sıcaklık İzleme (HWiNFO)'; Blok = {
                $ac = Get-AdaptorDurumu
                if ($ac -eq $false) { Write-Rozet 'DIKKAT' 'Adaptör takılı değil; yük testleri için şarj adaptörünü takmak önerilir.' }
                if ($csv) {
                    try {
                        Start-SicaklikKaydi -Csv $csv
                        Add-Ek 'Sıcaklık / yük kaydı (5 sn aralıklı)' 'sicaklik_log.csv'
                        Write-Rozet 'BILGI' 'Arka planda CPU yükü / sıcaklık kaydı başladı (sicaklik_log.csv).'
                    } catch { Write-Rozet 'ATLANDI' ('Sıcaklık kaydı başlatılamadı – ' + (Get-KisaHata $_)) }
                }
                $global:TT.HwinfoVar = $false
                $occtVar = ((Get-AracBilgi 'OCCT').Durum -eq 'hazir')
                $yedekNot = $(if ($occtVar) { 'Sıcaklıkları yük testi adımında OCCT''nin kendi izleme panelinden okuyacaksın.' } else { 'Bu turda sıcaklıklar arka plandaki kayıtla sınırlı kalacak.' })

                $b = Get-AracAdim 'HWiNFO' 'HWiNFO'
                if (-not $b) { Write-Not $yedekNot; return }
                try {
                    $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                } catch {
                    Add-Sonuc -Adim 'HWiNFO' -Durum 'ATLANDI' -Deger ('HWiNFO – ' + (Get-KisaHata $_))
                    Write-Not $yedekNot
                    return
                }
                Write-Host ''
                Write-Talimat @(
                    'Küçük bir HWiNFO penceresi çıkarsa "Sensors-only" kutusunu işaretle ve "Start"a bas.',
                    'Ardından sıcaklık tablosu (sensör penceresi) açılır; bu birkaç saniye sürebilir.',
                    'Sensör tablosu, satır satır sıcaklık / voltaj / fan değerlerinin aktığı büyük penceredir; değerler her saniye güncellenir.',
                    'Tablo açıldıktan SONRA buraya dönüp Enter''a bas. Tablo tur boyunca açık kalsın.')
                $s = Wait-AracEnter 'Sensör tablosu açıldıysa Enter''a bas...' -Adlar $b.Adlar -AracAd 'HWiNFO' -ErkenSn 0
                Start-Sleep -Seconds 2
                if (-not $s.Kapandi -and (Test-AracCalisiyor -Adlar $b.Adlar)) {
                    $global:TT.HwinfoVar = $true
                    Add-Sonuc -Adim 'HWiNFO' -Durum 'BILGI' -Deger 'HWiNFO sensör izleme açıldı'
                } else {
                    $global:TT.HwinfoVar = $false
                    Write-Rozet 'BILGI' 'HWiNFO açık değil (bazı ekran kartı sürücüleriyle kapanabiliyor). Sorun değil.'
                    Write-Not $yedekNot
                    if ($occtVar) {
                        Add-Sonuc -Adim 'HWiNFO' -Durum 'BILGI' -Deger 'HWiNFO açılmadı; sıcaklıklar OCCT izleme panelinden okunacak'
                    } else {
                        Add-Sonuc -Adim 'HWiNFO' -Durum 'BILGI' -Deger 'HWiNFO açılmadı; sıcaklık izleme arka plandaki kayıtla sınırlı'
                    }
                }
            } },
        @{ Ad = 'Disk Hızı (CrystalDiskMark)'; Blok = {
                $b = Get-AracAdim 'CrystalDiskMark' 'Disk hızı'
                if (-not $b) { return }
                $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                Write-Host ''
                Write-Talimat @(
                    'Üst soldaki sayıyı 1, boyutu 1GiB yap; sağ üstteki listeden Windows diskini (C:) seç.',
                    'Sol üstteki "All" düğmesine bas ve tüm testlerin bitmesini bekle.',
                    'Test bitince 4 satırın hepsi dolar ve sol üstteki düğme tekrar ''All'' yazar (test sürerken ''Stop'' yazar).',
                    'İlk satırdaki (SEQ1M Q8T1) Read ve Write değerlerini gir.',
                    'Test bitince (düğme tekrar ''All'' yazınca) buraya dönüp Enter''a bas; değerleri sonra soracağım.')
                $s = Wait-AracEnter 'Test bitince Enter''a bas...' -Adlar $b.Adlar -AracAd 'CrystalDiskMark' -ErkenSn 20
                if ($s.Erken) {
                    Add-Sonuc -Adim 'Disk hızı' -Durum 'ATLANDI' -Deger 'Disk hızı – CrystalDiskMark beklenmedik şekilde kapandı'
                    return
                }
                if ($s.Kapandi) { Write-Not 'CrystalDiskMark kapandı; değerleri not ettiysen girebilirsin, etmediysen boş geçebilirsin.' }
                Write-Not 'İlk satırdaki (SEQ1M Q8T1) Read ve Write değerlerini gir.'
                $oku = Read-Sayi 'SEQ1M Q8T1 okuma / Read (MB/s)'
                $yaz = Read-Sayi 'SEQ1M Q8T1 yazma / Write (MB/s)'
                $ref = 'Kaba referans: NVMe SSD genelde 1500 MB/s üzeri · SATA SSD ~500 MB/s · HDD ~100 MB/s'
                if ($null -eq $oku -and $null -eq $yaz) {
                    Add-Sonuc -Adim 'Disk hızı' -Durum 'BILGI' -Deger 'Disk hızı değeri girilmedi' -Not $ref
                } else {
                    $o = $(if ($null -ne $oku) { (Format-Sayi $oku 0) + ' MB/s' } else { '?' })
                    $y = $(if ($null -ne $yaz) { (Format-Sayi $yaz 0) + ' MB/s' } else { '?' })
                    Add-Sonuc -Adim 'Disk hızı' -Durum 'BILGI' -Deger "SEQ1M Q8T1 okuma $o · yazma $y" -Not $ref
                }
            } },
        @{ Ad = 'RAM Testi (TestMem5)'; Blok = {
                $b = Get-AracAdim 'TestMem5' 'RAM testi'
                if (-not $b) { return }
                $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                Write-Host ''
                Write-Talimat @(
                    'Diğer programları (özellikle tarayıcıyı) kapat; HWiNFO açık kalabilir.',
                    'TestMem5 varsayılan ayarlarla kendiliğinden başlar; başlamazsa "Start" düğmesine bas.',
                    'Test sürerken pencerede test numarası ilerler ve zaman sayacı artar; "Errors" (hata) sayacını izle.',
                    'Test bittiğinde zaman sayacı durur ve testin tamamlandığı bildirilir. Bu, cihaza göre uzun sürebilir; daha önce bitirmek istersen pencereyi kapatabilirsin.',
                    'Hata sayısını not et, TestMem5 penceresini kapat, sonra buraya dönüp Enter''a bas.')
                $s = Wait-AracEnter 'Test bitince Enter''a bas...' -Adlar $b.Adlar -AracAd 'TestMem5' -ErkenSn 30
                if ($s.Erken) {
                    Add-Sonuc -Adim 'RAM testi' -Durum 'ATLANDI' -Deger 'RAM testi – TestMem5 beklenmedik şekilde kapandı'
                    return
                }
                $c = Read-EH 'Hata sayısı 0 mı?'
                switch ($c) {
                    'E' { Add-Sonuc -Adim 'RAM testi' -Durum 'IYI' -Deger 'RAM testinde hata görülmedi (TestMem5)' }
                    'H' {
                        $n = Read-Metin 'Hata sayısı / not'
                        Add-Sonuc -Adim 'RAM testi' -Durum 'UYARI' -Deger 'RAM testinde hata görüldü (TestMem5)' -Not $n
                    }
                    default { Add-Sonuc -Adim 'RAM testi' -Durum 'ATLANDI' -Deger 'RAM testi – kullanıcı tarafından atlandı' }
                }
            } },
        @{ Ad = 'HDD Yüzey Taraması (Victoria)'; Blok = {
                if (-not (Test-HddVar)) {
                    Add-Sonuc -Adim 'HDD yüzey taraması' -Durum 'BILGI' -Deger 'Dahili HDD yok, atlandı (yalnızca SSD / eMMC algılandı)'
                    return
                }
                $b = Get-AracAdim 'Victoria' 'HDD yüzey taraması'
                if (-not $b) { return }
                $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                Write-Host ''
                Write-Talimat @(
                    'Sağ üstteki listeden dahili HDD''yi seç.',
                    '"Tests" sekmesine geç, "Scan" (okuma) ile taramayı başlat; birkaç dakika çalıştır.',
                    'Kırmızı / mavi (çok yavaş veya okunamayan) blok sayılarını izle, sonra "Stop" ile durdur.',
                    'Tarama sürerken düğme "Stop" yazar; durdurduğunda tekrar "Scan" yazar — bu, taramanın durduğunu gösterir.',
                    'Yazma/silme (Write, Erase, Refresh) seçeneklerini KULLANMA.',
                    'Tarama durduktan sonra buraya dönüp Enter''a bas.')
                $s = Wait-AracEnter 'Taramayı durdurunca Enter''a bas...' -Adlar $b.Adlar -AracAd 'Victoria' -ErkenSn 20
                if ($s.Erken) {
                    Add-Sonuc -Adim 'HDD yüzey taraması' -Durum 'ATLANDI' -Deger 'HDD taraması – Victoria beklenmedik şekilde kapandı'
                    return
                }
                $c = Read-EH 'Kırmızı veya mavi blok görüldü mü?'
                switch ($c) {
                    'H' { Add-Sonuc -Adim 'HDD yüzey taraması' -Durum 'IYI' -Deger 'Taranan bölümde kırmızı/mavi blok görülmedi' }
                    'E' {
                        $n = Read-Metin 'Kaç blok / not'
                        Add-Sonuc -Adim 'HDD yüzey taraması' -Durum 'UYARI' -Deger 'Taranan bölümde kırmızı/mavi blok görüldü' -Not $n
                    }
                    default { Add-Sonuc -Adim 'HDD yüzey taraması' -Durum 'ATLANDI' -Deger 'HDD taraması – kullanıcı tarafından atlandı' }
                }
            } },
        @{ Ad = 'CPU + GPU Yük Testi (OCCT + FurMark)'; Blok = {
                $occt = Get-AracBilgi 'OCCT'
                $fm = Get-AracBilgi 'FurMark'
                $tal = @()
                $adlar = @()
                $calisan = @()
                $uyumsuz = 0
                foreach ($b in @($occt, $fm)) {
                    if ($b.Durum -ne 'hazir') {
                        if ($b.Durum -eq 'uyumsuz') { $uyumsuz++; Write-Rozet 'BILGI' $b.Sebep } else { Write-Rozet 'ATLANDI' ("$($b.Ad) – " + $b.Sebep) }
                        continue
                    }
                    try {
                        $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                        $adlar += $b.Adlar
                        $calisan += $b.Ad
                        if ($b.Anahtar -eq 'OCCT') { $tal += 'OCCT: "CPU" testini seç ve başlat (Start / oynat düğmesi). Test sürerken düğme durdurma (Stop) düğmesine dönüşür.' }
                        else { $tal += 'FurMark: pencereli modda (tam ekran kapalı) bir stres testi başlat; dönen halkalı görüntü penceresi açılır.' }
                    } catch {
                        Write-Rozet 'ATLANDI' ("$($b.Ad) – " + (Get-KisaHata $_))
                    }
                }
                if ($calisan.Count -eq 0) {
                    if ($uyumsuz -eq 2) {
                        Add-Sonuc -Adim 'Yük testi' -Durum 'BILGI' -Deger 'Yük testi araçları bu cihazda çalışmıyor; adım atlandı'
                        return
                    }
                    throw 'yük testi araçları başlatılamadı'
                }
                if ($calisan.Count -ge 2) {
                    $tal = @('İki test AYNI ANDA çalışacak: önce OCCT''yi başlat, hemen ardından FurMark''ı başlat (birini bitirmeyi bekleme).') + $tal
                }
                if ($global:TT.HwinfoVar -eq $true) {
                    $tal += 'Birlikte yaklaşık 5 dakika çalıştır; HWiNFO''da CPU ve GPU "Maximum" sıcaklıklarını izle.'
                } elseif ($calisan -contains 'OCCT') {
                    $tal += 'Birlikte yaklaşık 5 dakika çalıştır; CPU ve GPU en yüksek sıcaklıklarını OCCT''nin sağdaki izleme (Monitoring) panelinden izle.'
                } else {
                    $tal += 'Yaklaşık 5 dakika çalıştır; sıcaklık değeri görebildiğin bir yer varsa en yüksek değeri not et.'
                }
                $tal += 'Fan sesi, ani performans düşüşü (throttling), donma, kapanma veya mavi ekran olup olmadığını gözle.'
                $tal += 'Süre dolunca testleri durdur: OCCT''de Stop düğmesine bas (düğme tekrar başlat simgesine döner), FurMark''ın görüntü penceresini kapat.'
                $tal += 'Testler durduktan sonra buraya dönüp Enter''a bas.'
                Write-Host ''
                Write-Talimat $tal
                $s = Wait-AracEnter 'Testi durdurunca Enter''a bas...' -Adlar $adlar -AracAd ($calisan -join ' ve ') -ErkenSn 0
                if ($s.Kapandi) { Write-Not 'Araçlar senin dışında kapandıysa, aşağıdaki "donma, çökme veya kapanma" sorusuna "E" diyebilirsin.' }

                $cpu = Read-Sayi 'En yüksek CPU sıcaklığı (°C)'
                $gpu = Read-Sayi 'En yüksek GPU sıcaklığı (°C)'
                $c = Read-EH 'Test sırasında donma, çökme veya kapanma oldu mu?'
                if ($c -eq 'E') {
                    $n = Read-Metin 'Ne oldu?'
                    Add-Sonuc -Adim 'Yük testi kararlılık' -Durum 'UYARI' -Deger 'Yük testinde donma/çökme/kapanma bildirildi' -Not $n
                } elseif ($c -eq 'H') {
                    Add-Sonuc -Adim 'Yük testi kararlılık' -Durum 'IYI' -Deger 'Yük testinde donma/çökme görülmedi'
                } else {
                    Add-Sonuc -Adim 'Yük testi kararlılık' -Durum 'ATLANDI' -Deger 'Kararlılık sorusu atlandı'
                }
                if ($null -ne $cpu) {
                    $d = 'IYI'; $e = '90 °C'
                    if ($cpu -ge 98) { $d = 'UYARI'; $e = '98 °C' } elseif ($cpu -ge 90) { $d = 'DIKKAT'; $e = '90 °C' }
                    Add-Sonuc -Adim 'CPU sıcaklığı' -Durum $d -Deger "Yük altında en yüksek CPU sıcaklığı $(Format-Sayi $cpu 0) °C (eşik: $e)"
                } else { Add-Sonuc -Adim 'CPU sıcaklığı' -Durum 'BILGI' -Deger 'CPU sıcaklığı girilmedi' }
                if ($null -ne $gpu) {
                    $d = 'IYI'; $e = '87 °C'
                    if ($gpu -ge 95) { $d = 'UYARI'; $e = '95 °C' } elseif ($gpu -ge 87) { $d = 'DIKKAT'; $e = '87 °C' }
                    Add-Sonuc -Adim 'GPU sıcaklığı' -Durum $d -Deger "Yük altında en yüksek GPU sıcaklığı $(Format-Sayi $gpu 0) °C (eşik: $e)"
                } else { Add-Sonuc -Adim 'GPU sıcaklığı' -Durum 'BILGI' -Deger 'GPU sıcaklığı girilmedi' }

                if (Test-AracCalisiyor -Adlar $adlar) {
                    $k = Read-EH 'OCCT ve FurMark pencerelerini kapatayım mı?'
                    if ($k -eq 'E') { Close-StresAraclari; Write-Rozet 'BILGI' 'Yük testi araçları kapatıldı.' }
                    else { Write-Not 'OCCT ve FurMark''ı elle kapatmayı unutma.' }
                }
            } }
    )

    try {
        $toplam = $adimlar.Count
        for ($i = 0; $i -lt $toplam; $i++) {
            $a = $adimlar[$i]
            Write-AdimBaslik -No ($i + 1) -Toplam $toplam -Ad $a.Ad -Tur $tur
            Invoke-GuvenliAdim -Ad $a.Ad -Blok $a.Blok
        }
    } finally {
        Stop-SicaklikKaydi
    }
    if ($csv) { Write-SicaklikOzeti -Csv $csv }
    if ($global:TT.HwinfoVar -eq $true) { Write-Not 'HWiNFO penceresini artık kapatabilirsin.' }
    Write-Ozet $tur
    $null = Write-RaporKaydi
}

# ---------------------------------------------------------------------
#  MARKA DONANIM TESTI (istege bagli)
#  Ayni oturumun rapor klasorunu kullanir; sonuc ayni RAPOR'a yazilir.
# ---------------------------------------------------------------------
function Start-MarkaTuru {
    $tur = 'Marka Donanım Testi'
    $global:TT.AktifTur = $tur
    Reset-TurSonuclari $tur
    try { $null = Initialize-RaporDizini } catch { Write-Rozet 'ATLANDI' ('Rapor klasörü oluşturulamadı – ' + (Get-KisaHata $_)) }
    $adimlar = @(
        @{ Ad = 'Marka Donanım Testi'; Grup = 'Marka testi'; Blok = { Invoke-ModulKomutu 'Invoke-MarkaTesti' 'marka_testi.ps1' } }
    )
    # Yeniden baslatmadan once marka_testi.ps1 raporu kendisi kaydeder (Write-RaporKaydi);
    # AktifGrup o anda da 'Marka testi' oldugu icin satir dogru bolume yazilir.
    Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    Write-Ozet $tur
    $null = Write-RaporKaydi
}

# ---------------------------------------------------------------------
#  OTOMATIK TEST (-OtoTest)
# ---------------------------------------------------------------------
function Start-OtoTest {
    $tur = 'Otomatik Test'
    $global:TT.AktifTur = $tur
    try { $null = Initialize-RaporDizini } catch { Write-Rozet 'ATLANDI' ('Rapor klasörü oluşturulamadı – ' + (Get-KisaHata $_)) }
    # Hizli Tur'un otomatik adimlari (ayni sira). Etkilesimli sayfa testleri, sarj testi ve marka
    # testi otomatik modda yapilmaz; parlaklik yalnizca BILGI olarak okunur.
    $adimlar = @(
        @{ Ad = 'Sistem Bilgisi'; Grup = 'Cihaz bilgisi'; Blok = { Invoke-SistemBilgisi } },
        @{ Ad = 'Güvenlik'; Grup = 'Güvenlik'; Blok = { Invoke-ModulKomutu 'Invoke-GuvenlikKontrolu' 'guvenlik.ps1' } },
        @{ Ad = 'Batarya'; Grup = 'Donanım sağlığı'; Blok = { Invoke-Batarya } },
        @{ Ad = 'Disk Sağlığı'; Grup = 'Donanım sağlığı'; Blok = { Invoke-Disk } },
        @{ Ad = 'Donanım Hata Geçmişi'; Grup = 'Donanım sağlığı'; Blok = { Invoke-ModulKomutu 'Invoke-DonanimHataGecmisi' 'saglik_gecmisi.ps1' } },
        @{ Ad = 'Aygıt Yöneticisi'; Grup = 'Donanım sağlığı'; Blok = { Invoke-ModulKomutu 'Invoke-AygitHatalari' 'saglik_gecmisi.ps1' } },
        @{ Ad = 'Wi-Fi ve Bluetooth'; Grup = 'Donanım sağlığı'; Blok = { Invoke-Ag } },
        @{ Ad = 'Ekran Parlaklığı'; Grup = 'Etkileşimli testler'; Blok = { Invoke-ModulKomutu 'Invoke-ParlaklikTesti' 'parlaklik.ps1' } }
    )
    Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    Write-Ozet $tur
    $null = Write-RaporKaydi
}

# ---------------------------------------------------------------------
#  MENU
# ---------------------------------------------------------------------
function Show-Menu {
    try { Clear-Host } catch { }
    Write-Banner
    $kim = $global:TT.UreticiModel
    if (-not $kim) { try { $k = Get-CihazKimligi; $kim = "$($k.Uretici) $($k.Model)"; $global:TT.UreticiModel = $kim } catch { } }
    if ($kim) {
        Write-Renkli '   Cihaz: ' 'DarkGray' -AyniSatir
        Write-Renkli $kim 'White'
    }
    Write-Uyumluluk
    Write-Host ''
    $ogeler = @(
        @{ N = '1'; Ad = 'Hızlı Tur';      Ac = 'sistem, güvenlik, donanım sağlığı + ekran, klavye, ses, kamera, şarj, fiziksel'; R = 'Green' },
        @{ N = '2'; Ad = 'Stres Turu';     Ac = 'disk hızı, RAM testi, HDD taraması, CPU + GPU yük testi'; R = 'Yellow' },
        @{ N = '3'; Ad = 'Marka Donanım Testi (isteğe bağlı)'; Ac = 'üreticinin kendi donanım testi; yeniden başlatma yalnızca onayla'; R = 'Magenta' },
        @{ N = '4'; Ad = 'Raporu Göster';  Ac = 'son oluşturulan RAPOR.html dosyasını açar'; R = 'Cyan' },
        @{ N = '5'; Ad = 'Çıkış';          Ac = ''; R = 'Gray' }
    )
    $dar = ((Get-KonsolGenislik) -lt 80)
    foreach ($o in $ogeler) {
        Write-Renkli '    ' -AyniSatir
        Write-Renkli (' ' + $o.N + ' ') 'Black' -AyniSatir -Arka $o.R
        Write-Renkli ('  ' + $o.Ad.PadRight(16)) $o.R -AyniSatir
        # Uzun ad: aciklama bir alt satirda, ayni hizada
        if (-not $dar -and $o.Ad.Length -gt 16 -and $o.Ac) { Write-Renkli ''; Write-Renkli (' ' * 25) -AyniSatir }
        if ($dar) { Write-Renkli '' } else { Write-Renkli $o.Ac 'DarkGray' }
        if (-not $dar) { Write-Host '' }
    }
    Write-Cizgi -Renk 'DarkGray'
}

try {
    if ($OtoTest) {
        try {
            Write-Banner
            Write-Uyumluluk
            Start-OtoTest
        } catch {
            Write-Rozet 'ATLANDI' ('Beklenmeyen durum – ' + (Get-KisaHata $_))
        }
        exit 0
    }

    $devam = $true
    while ($devam) {
        try {
            Show-Menu
            Write-Renkli '  Seçimin (1-5): ' 'White' -AyniSatir
            $secim = Read-Guvenli
            if ($null -eq $secim) { break }
            switch ($secim.Trim()) {
                '1' { try { Clear-Host } catch { }; Write-Banner; Start-HizliTur; Wait-Enter 'Ana menüye dönmek için Enter''a bas...' }
                '2' { try { Clear-Host } catch { }; Write-Banner; Start-StresTuru; Wait-Enter 'Ana menüye dönmek için Enter''a bas...' }
                '3' { try { Clear-Host } catch { }; Write-Banner; Start-MarkaTuru; Wait-Enter 'Ana menüye dönmek için Enter''a bas...' }
                '4' { Open-SonRapor; Wait-Enter 'Ana menüye dönmek için Enter''a bas...' }
                '5' { $devam = $false }
                default { }
            }
        } catch [System.Management.Automation.PipelineStoppedException] {
            throw
        } catch {
            Write-Rozet 'ATLANDI' ('Beklenmeyen durum – ' + (Get-KisaHata $_))
            Wait-Enter 'Ana menüye dönmek için Enter''a bas...'
        }
    }
    Write-Host ''
    Write-Renkli '  Görüşmek üzere! Raporlar: raporlar\ klasöründe.' 'Cyan'
    Write-Host ''
} finally {
    # Ctrl+C dahil her cikista: arka plan kaydini ve kisa omurlu yardimci surecleri kapat
    Stop-SicaklikKaydi
    Stop-GeciciIslemler
}
exit 0
