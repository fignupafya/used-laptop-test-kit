# =====================================================================
#  ana_menu.ps1  -  Ikinci el laptop test araci (ana menu)
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
#  Kullanim:  powershell -NoProfile -ExecutionPolicy Bypass -File ana_menu.ps1 [-Dil tr|en] [-OtoTest]
#     -Dil     : arayuz ve rapor dili (varsayilan tr). Metinler _sistem\dil\*.psd1 dosyalarindadir.
#     -OtoTest : yalnizca otomatik adimlari (sistem, guvenlik, batarya, disk, hata gecmisi,
#                aygit yoneticisi, ag; parlaklik yalnizca bilgi olarak) soru sormadan
#                calistirir, rapor yazar ve cikar.
#  (Test* parametreleri yalnizca gelistirme amaclidir; normal kullanimda gerekmez.)
# =====================================================================
param(
    [string]$Dil = 'tr',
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

$Dil = ([string]$Dil).Trim().ToLowerInvariant()
if ($Dil -ne 'en') { $Dil = 'tr' }

# ---------------------------------------------------------------------
#  Kultur: ayristirma ve buyuk/kucuk harf karsilastirmalari kulturden
#  bagimsiz olmali (Turkce 'i'/'I' sorunu, virgullu ondalik vb.).
#  Gosterilen sayilar ortak.ps1'de secili dilin kulturuyle bicimlenir.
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

# ---------------------------------------------------------------------
#  On metinler: moduller ve dil dosyalari yuklenmeden (veya yuklenemediginde)
#  gosterilen birkac mesaj. PowerShell < 5'te dil dosyalari okunamadigi icin
#  burada tutulur; diger tum metinler _sistem\dil\*.psd1 dosyalarindadir.
# ---------------------------------------------------------------------
$OnMetin = @{
    tr = @{
        Bilgi      = '  [ BİLGİ   ] '
        Calismiyor = '  Otomatik testler bu bilgisayarda çalıştırılamıyor. Tarayıcı sayfaları yine de kullanılabilir:'
        CikisEnter = '  Çıkmak için Enter'
        PsEski     = 'PowerShell {0} bulundu; en az 5.1 gerekir (Windows 10 / 11).'
        Kisitli    = 'PowerShell bu bilgisayarda kısıtlı modda çalışıyor (kurumsal güvenlik ilkesi).'
        Win10      = 'Bu araç Windows 10 veya 11 gerektirir (bulunan: {0}, derleme {1}).'
        ModulBozuk = '  [ UYARI   ] Program dosyaları eksik veya bozuk:'
        ModulKontrol = '  USB bellekteki _sistem\moduller klasörünü kontrol et.'
        DosyaYok   = 'dosya yok'
    }
    en = @{
        Bilgi      = '  [ INFO    ] '
        Calismiyor = '  Automatic tests cannot run on this computer. The browser pages can still be used:'
        CikisEnter = '  Press Enter to exit'
        PsEski     = 'PowerShell {0} found; at least 5.1 is required (Windows 10 / 11).'
        Kisitli    = 'PowerShell runs in restricted mode on this computer (corporate security policy).'
        Win10      = 'This tool requires Windows 10 or 11 (found: {0}, build {1}).'
        ModulBozuk = '  [ WARNING ] Program files are missing or damaged:'
        ModulKontrol = '  Check the _sistem\moduller folder on the USB stick.'
        DosyaYok   = 'file missing'
    }
}[$Dil]

function Write-SadeceSayfalar {
    # Program calisamadiginda kullanicinin yine de kullanabilecegi tarayici sayfalari
    param([string]$Sebep)
    Write-Host ''
    Write-Host ($OnMetin.Bilgi + $Sebep) -ForegroundColor Cyan
    Write-Host $OnMetin.Calismiyor -ForegroundColor Gray
    Write-Host ('    ' + (Join-Path $KokDizin 'KONTROL_LISTESI.html')) -ForegroundColor White
    foreach ($s in @('ekran.html', 'klavye_touchpad.html', 'ses.html', 'kamera_mikrofon.html')) {
        Write-Host ('    ' + (Join-Path (Join-Path $SistemDizini 'test_sayfalari') $s)) -ForegroundColor White
    }
    Write-Host ''
    if (-not $OtoTest) {
        try { Invoke-Item -LiteralPath (Join-Path $KokDizin 'KONTROL_LISTESI.html') -ErrorAction Stop } catch { }
        try { $null = Read-Host $OnMetin.CikisEnter } catch { }
    }
}

# ---------------------------------------------------------------------
#  On kontroller: PowerShell surumu, 64-bit, dil modu
# ---------------------------------------------------------------------
if ($PSVersionTable.PSVersion.Major -lt 5) {
    Write-SadeceSayfalar ($OnMetin.PsEski -f $PSVersionTable.PSVersion.ToString())
    exit 3
}

# 32-bit PowerShell (SysWOW64) ile acildiysa 64-bit PowerShell ile yeniden baslat (parametreler, -Dil dahil, aktarilir)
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
    Write-SadeceSayfalar $OnMetin.Kisitli
    exit 4
}

# ---------------------------------------------------------------------
#  Moduller. ortak.ps1 ilk yuklenir ve dil hemen secilir; boylece diger
#  moduller yuklenirken kullanilan metinler de secili dilde olur.
# ---------------------------------------------------------------------
$ModulDizini = Join-Path $SistemDizini 'moduller'
$modulYuklemeHatasi = @()
# Zorunlu moduller: biri eksikse program calismaz.
foreach ($m in @('ortak.ps1', 'rapor.ps1', 'sistem_bilgisi.ps1', 'batarya.ps1', 'disk.ps1', 'ag.ps1')) {
    $yol = Join-Path $ModulDizini $m
    try {
        if (-not (Test-Path -LiteralPath $yol)) { throw $OnMetin.DosyaYok }
        . $yol
        if ($m -eq 'ortak.ps1') { Initialize-Dil -Dil $Dil }
    } catch {
        $modulYuklemeHatasi += "$m ($($_.Exception.Message))"
    }
}
# Ek moduller: biri eksik / bozuksa yalnizca ilgili adimlar atlanir.
$global:TT_EksikModul = @()
foreach ($m in @('guvenlik.ps1', 'saglik_gecmisi.ps1', 'parlaklik.ps1', 'marka_testi.ps1')) {
    $yol = Join-Path $ModulDizini $m
    try {
        if (-not (Test-Path -LiteralPath $yol)) { throw $OnMetin.DosyaYok }
        . $yol
    } catch {
        $global:TT_EksikModul += $m
    }
}
if ($modulYuklemeHatasi.Count -gt 0 -or -not (Get-Command Initialize-TT -ErrorAction SilentlyContinue)) {
    Write-Host ''
    Write-Host $OnMetin.ModulBozuk -ForegroundColor Red
    foreach ($h in $modulYuklemeHatasi) { Write-Host "              $h" -ForegroundColor Yellow }
    Write-Host $OnMetin.ModulKontrol -ForegroundColor Gray
    if (-not $OtoTest) { try { $null = Read-Host $OnMetin.CikisEnter } catch { } }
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
    Write-SadeceSayfalar ($OnMetin.Win10 -f $global:TT.WinAd, $global:TT.Derleme)
    exit 2
}

try { $Host.UI.RawUI.WindowTitle = (T 'menu.pencere_baslik') } catch { }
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

# Tarayici sayfalari dili _sistem\test_sayfalari\dil.js dosyasindan okur.
# Salt okunur bellekte yazilamazsa sessizce gecilir (sayfalar kendi dil secimine duser).
function Set-SayfaDili {
    try {
        $yol = Join-Path (Join-Path $SistemDizini 'test_sayfalari') 'dil.js'
        $icerik = "window.TT_DIL = '$Dil';"
        if ((Test-Path -LiteralPath $yol) -and ([IO.File]::ReadAllText($yol) -eq $icerik)) { return }
        [IO.File]::WriteAllText($yol, $icerik, (New-Object System.Text.UTF8Encoding($false)))
    } catch { }
}
Set-SayfaDili

# ---------------------------------------------------------------------
#  Uyumluluk ozeti
# ---------------------------------------------------------------------
function Get-EvetHayir {
    param([bool]$Deger)
    if ($Deger) { return (T 'menu.evet') }
    return (T 'menu.hayir')
}

function Write-Uyumluluk {
    Write-Bolum (T 'menu.uyumluluk') 'DarkCyan'
    $psS = "$($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)"
    $w = $global:TT.WinAd
    if ($global:TT.WinSurum) { $w += " $($global:TT.WinSurum)" }
    $w += (T 'menu.uyum_derleme' $global:TT.Derleme) + " · $($global:TT.Mimari) · PowerShell $psS"
    if ($global:TT.Derleme -gt 0 -and $global:TT.Derleme -lt 17763) {
        Write-Rozet 'DIKKAT' ($w + (T 'menu.uyum_eski_win'))
    } else {
        Write-Rozet 'IYI' $w
    }
    if ($global:TT.Mimari -eq 'ARM64') {
        Write-Rozet 'BILGI' (T 'menu.uyum_arm64')
    }

    $smodu = $(if ($global:TT.SModu) { T 'menu.acik' } else { T 'menu.kapali' })
    $y = T 'menu.uyum_yetki' (Get-EvetHayir $global:TT.Yonetici) $smodu
    if ($global:TT.SModu) {
        Write-Rozet 'UYARI' ($y + (T 'menu.uyum_smodu'))
    } elseif (-not $global:TT.Yonetici) {
        Write-Rozet 'DIKKAT' ($y + (T 'menu.uyum_yetkisiz'))
        Write-Not (T 'menu.uyum_yetkisiz_not')
    } else {
        Write-Rozet 'IYI' $y
    }

    # Yalnizca test adimlarinda kullanilan araclar (manifestte Adimda = $true)
    $g = @{ hazir = @(); yonetici = @(); uyumsuz = @(); yok = @(); smodu = @() }
    $adimAraclari = @($global:TT_AracTanim.Keys | Where-Object { $global:TT_AracTanim[$_].Adimda })
    if ($adimAraclari.Count -eq 0) { Write-Rozet 'ATLANDI' (T 'menu.uyum_manifest_yok') }
    foreach ($k in $adimAraclari) {
        $b = Get-AracBilgi $k
        $g[$b.Durum] += $b.Ad
    }
    if ($g.hazir.Count -gt 0)    { Write-Rozet 'IYI' (T 'menu.uyum_hazir' ($g.hazir -join ', ')) }
    if ($g.yonetici.Count -gt 0) { Write-Rozet 'DIKKAT' (T 'menu.uyum_yonetici_isteyen' ($g.yonetici -join ', ')) }
    if ($g.uyumsuz.Count -gt 0)  { Write-Rozet 'BILGI' (T 'menu.uyum_uyumsuz' ($g.uyumsuz -join ', ')) }
    if ($g.yok.Count -gt 0) {
        Write-Rozet 'ATLANDI' (T 'menu.uyum_yok' ($g.yok -join ', '))
        Write-Rozet 'BILGI' (T 'menu.uyum_indir_bilgi')
    }
    if ($global:TT_Ascii)        { Write-Rozet 'BILGI' (T 'menu.uyum_ascii') }
    $eksikM = @($global:TT_EksikModul)
    if ($eksikM.Count -gt 0) {
        Write-Rozet 'ATLANDI' (T 'menu.uyum_eksik_modul' ($eksikM -join ', '))
    }

    $ozet = $w + (T 'menu.ozet_yonetici' (Get-EvetHayir $global:TT.Yonetici))
    if ($g.uyumsuz.Count -gt 0) { $ozet += T 'menu.ozet_calismayan' ($g.uyumsuz -join ', ') }
    if ($g.yok.Count -gt 0) { $ozet += T 'menu.ozet_bulunamayan' ($g.yok -join ', ') }
    if ($eksikM.Count -gt 0) { $ozet += T 'menu.ozet_eksik_modul' ($eksikM -join ', ') }
    Set-Cihaz (T 'menu.uyumluluk') $ozet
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
    Write-Renkli (T 'menu.ozet_baslik' $Tur) 'Black' -AyniSatir -Arka 'Green'
    Write-Renkli ''
    Write-Cizgi -Renk 'Green' -Karakter '═'
    if ($liste.Count -eq 0) { Write-Not (T 'menu.kayit_yok'); return }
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
    Write-Renkli (T 'menu.toplam') 'Gray' -AyniSatir
    foreach ($k in $s.Keys) {
        $rb = Get-RozetBilgi $k
        Write-Renkli ($rb.Metin + ' ' + $s[$k] + '   ') $rb.Renk -AyniSatir
    }
    Write-Renkli ''

    # One cikanlar: bu turdaki tum UYARI ve DIKKAT satirlari
    Write-Host ''
    Write-Renkli ('  ' + (T 'rapor.one_cikanlar')) 'White'
    $one = Get-OneCikanlar $liste
    if ($one.Count -eq 0) {
        Write-Renkli ('    ' + (T 'rapor.one_cikan_yok')) 'Green'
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
        throw (T 'menu.modul_yok' $Modul)
    }
    & $Komut
}

function Write-RaporKaydi {
    try {
        $y = Save-Rapor
        Write-Host ''
        Write-Rozet 'BILGI' (T 'menu.rapor_kaydedildi')
        Write-Renkli ('    ' + $global:TT.RaporDizini) 'Cyan'
        return $y
    } catch {
        Write-Rozet 'ATLANDI' (T 'menu.rapor_yazilamadi' (Get-KisaHata $_))
        return $null
    }
}

function Reset-TurSonuclari {
    param([string]$Tur)
    $kalan = New-Object System.Collections.ArrayList
    foreach ($r in $global:TT.Sonuclar) { if ($r.Tur -ne $Tur) { [void]$kalan.Add($r) } }
    $global:TT.Sonuclar = $kalan
}

function Start-Tur {
    # Turu etkin yapar, ayni turun onceki sonuclarini temizler ve rapor klasorunu hazirlar.
    param([string]$Tur)
    $global:TT.AktifTur = $Tur
    Reset-TurSonuclari $Tur
    try { $null = Initialize-RaporDizini } catch { Write-Rozet 'ATLANDI' (T 'menu.rapor_klasoru_yok' (Get-KisaHata $_)) }
}

function Complete-Tur {
    param([string]$Tur)
    Write-Ozet $Tur
    $null = Write-RaporKaydi
}

function Invoke-Adimlar {
    # Adim listesini sirayla, her adimi guvenli sekilde calistirir. Her sonuc adimin rapor
    # bolumu anahtariyla (Grup: cihaz, guvenlik, saglik, etkilesim, yuk, marka) kaydedilir.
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
#  Etkilesimli sayfa testleri
# ---------------------------------------------------------------------
function Invoke-SayfaTesti {
    param([string]$Ad, [string]$Sayfa, [string[]]$Talimat, [string]$Soru = '', [scriptblock]$Ek = $null)
    if (-not $Soru) { $Soru = T 'menu.sorun_var_mi' }
    $yol = $Sayfa
    if (-not [IO.Path]::IsPathRooted($Sayfa)) { $yol = Join-Path $global:TT.SayfaDizini $Sayfa }
    Open-Sayfa $yol
    Write-Rozet 'BILGI' (T 'menu.sayfa_acildi' (Split-Path -Leaf $yol))
    Write-Host ''
    Write-Talimat $Talimat
    Write-Host ''
    if ($Ek) { try { & $Ek } catch { } }
    $c = Read-EH $Soru
    switch ($c) {
        'H' { Add-Sonuc -Adim $Ad -Durum 'IYI' -Deger (T 'menu.sorun_yok' $Ad) }
        'E' {
            $not = Read-Metin (T 'menu.kisa_not')
            Add-Sonuc -Adim $Ad -Durum 'UYARI' -Deger (T 'menu.sorun_bildirildi' $Ad) -Not $not
        }
        default { Add-Sonuc -Adim $Ad -Durum 'ATLANDI' -Deger (T 'menu.kullanici_atladi' $Ad) }
    }
}

# ---------------------------------------------------------------------
#  Adim listeleri. Ad: gosterilen ad (ve sonuc satirinin adi), Grup: rapor bolumu anahtari.
# ---------------------------------------------------------------------
function Get-OtomatikAdimlar {
    # Soru sormayan adimlar: Hizli Tur'un basi ve -OtoTest (ayni sira)
    return @(
        @{ Ad = (T 'menu.adim.sistem');       Grup = 'cihaz';    Blok = { Invoke-SistemBilgisi } },
        @{ Ad = (T 'menu.adim.guvenlik');     Grup = 'guvenlik'; Blok = { Invoke-ModulKomutu 'Invoke-GuvenlikKontrolu' 'guvenlik.ps1' } },
        @{ Ad = (T 'menu.adim.batarya');      Grup = 'saglik';   Blok = { Invoke-Batarya } },
        @{ Ad = (T 'menu.adim.disk');         Grup = 'saglik';   Blok = { Invoke-Disk } },
        @{ Ad = (T 'menu.adim.hata_gecmisi'); Grup = 'saglik';   Blok = { Invoke-ModulKomutu 'Invoke-DonanimHataGecmisi' 'saglik_gecmisi.ps1' } },
        @{ Ad = (T 'menu.adim.aygit');        Grup = 'saglik';   Blok = { Invoke-ModulKomutu 'Invoke-AygitHatalari' 'saglik_gecmisi.ps1' } },
        @{ Ad = (T 'menu.adim.ag');           Grup = 'saglik';   Blok = { Invoke-Ag } }
    )
}

function Get-ParlaklikAdimi {
    # Etkilesimli modda gorsel kontrol; -OtoTest'te yalnizca BILGI olarak okunur (modul karar verir)
    return @{ Ad = (T 'menu.adim.parlaklik'); Grup = 'etkilesim'; Blok = { Invoke-ModulKomutu 'Invoke-ParlaklikTesti' 'parlaklik.ps1' } }
}

# ---------------------------------------------------------------------
#  HIZLI TUR
# ---------------------------------------------------------------------
function Start-HizliTur {
    $tur = T 'menu.tur_hizli'
    Start-Tur $tur

    $adimlar = @(Get-OtomatikAdimlar) + @(
        @{ Ad = (T 'menu.adim.ekran'); Grup = 'etkilesim'; Blok = {
                Invoke-SayfaTesti -Ad (T 'menu.adim.ekran') -Sayfa 'ekran.html' -Talimat (T 'menu.ekran.talimat')
            } },
        (Get-ParlaklikAdimi),
        @{ Ad = (T 'menu.adim.klavye'); Grup = 'etkilesim'; Blok = {
                Invoke-SayfaTesti -Ad (T 'menu.adim.klavye') -Sayfa 'klavye_touchpad.html' -Talimat (T 'menu.klavye.talimat')
            } },
        @{ Ad = (T 'menu.adim.ses'); Grup = 'etkilesim'; Blok = {
                Invoke-SayfaTesti -Ad (T 'menu.adim.ses') -Sayfa 'ses.html' -Talimat (T 'menu.ses.talimat')
            } },
        @{ Ad = (T 'menu.adim.kamera'); Grup = 'etkilesim'; Blok = {
                Invoke-SayfaTesti -Ad (T 'menu.adim.kamera') -Sayfa 'kamera_mikrofon.html' -Talimat (T 'menu.kamera.talimat') -Ek {
                    $k = Read-EH (T 'menu.kamera.uygulama_soru')
                    if ($k -eq 'E') { try { Open-Sayfa 'microsoft.windows.camera:' } catch { Write-Rozet 'ATLANDI' (T 'menu.kamera.uygulama_yok') } }
                }
            } },
        @{ Ad = (T 'menu.adim.sarj'); Grup = 'etkilesim'; Blok = { Invoke-SarjTesti } },
        @{ Ad = (T 'menu.adim.fiziksel'); Grup = 'etkilesim'; Blok = {
                Invoke-SayfaTesti -Ad (T 'menu.adim.fiziksel') -Sayfa (Join-Path $global:TT.Kok 'KONTROL_LISTESI.html') -Talimat (T 'menu.fiziksel.talimat') -Soru (T 'menu.fiziksel.soru')
            } }
    )

    Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    Complete-Tur $tur
}

# ---------------------------------------------------------------------
#  STRES TURU
# ---------------------------------------------------------------------
function Start-SicaklikKaydi {
    # CSV dilden bagimsiz bir veri dosyasidir (sutun adlari Write-SicaklikOzeti tarafindan okunur).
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
        $m = T 'menu.kayit.olcum' $v.Count
        if ($yukler.Count -gt 0) { $m += T 'menu.kayit.cpu_yuk' (Format-Sayi ($yukler | Measure-Object -Maximum).Maximum) }
        if ($gpuler.Count -gt 0) { $m += T 'menu.kayit.gpu_yuk' (Format-Sayi ($gpuler | Measure-Object -Maximum).Maximum) }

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
                $m += T 'menu.kayit.hiz_dustu' (Format-Sayi $ortanca) $mhzMetin
                $notlar += T 'menu.kayit.not_dustu'
            } else {
                $durum = 'IYI'
                $m += T 'menu.kayit.hiz_iyi' (Format-Sayi $ortanca) $mhzMetin
                $notlar += T 'menu.kayit.not_iyi'
            }
        } elseif ($yukler.Count -gt 0) {
            $notlar += T 'menu.kayit.not_yetersiz'
        }

        # ACPI sicaklik: bircok laptopta sabit/sahte deger verir -> degismiyorsa gosterme
        if ($isilar.Count -ge 6) {
            $fark = ($isilar | Measure-Object -Maximum).Maximum - ($isilar | Measure-Object -Minimum).Minimum
            if ($fark -lt 0.5) {
                $notlar += T 'menu.kayit.acpi_sabit'
            } else {
                $notlar += T 'menu.kayit.acpi_max' (Format-Sayi ($isilar | Measure-Object -Maximum).Maximum 1)
            }
        }
        $notlar += T 'menu.kayit.ayrinti'
        Add-Sonuc -Adim (T 'menu.kayit.adim') -Durum $durum -Deger $m -Not ($notlar -join ' ')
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
    $tur = T 'menu.tur_stres'
    Start-Tur $tur
    $csv = $null
    if ($global:TT.RaporDizini) { $csv = Join-Path $global:TT.RaporDizini 'sicaklik_log.csv' }

    $adimlar = @(
        @{ Ad = (T 'menu.adim.sicaklik'); Grup = 'yuk'; Blok = {
                $ac = Get-AdaptorDurumu
                if ($ac -eq $false) { Write-Rozet 'DIKKAT' (T 'menu.hw.adaptor_yok') }
                if ($csv) {
                    try {
                        Start-SicaklikKaydi -Csv $csv
                        Add-Ek (T 'menu.kayit.ek_ad') 'sicaklik_log.csv'
                        Write-Rozet 'BILGI' (T 'menu.kayit.basladi')
                    } catch { Write-Rozet 'ATLANDI' (T 'menu.kayit.baslatilamadi' (Get-KisaHata $_)) }
                }
                $global:TT.HwinfoVar = $false
                $occtVar = ((Get-AracBilgi 'OCCT').Durum -eq 'hazir')
                $yedekNot = $(if ($occtVar) { T 'menu.hw.yedek_occt' } else { T 'menu.hw.yedek_kayit' })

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
                Write-Talimat (T 'menu.hw.talimat')
                $s = Wait-AracEnter (T 'menu.hw.enter') -Adlar $b.Adlar -AracAd 'HWiNFO' -ErkenSn 0
                Start-Sleep -Seconds 2
                if (-not $s.Kapandi -and (Test-AracCalisiyor -Adlar $b.Adlar)) {
                    $global:TT.HwinfoVar = $true
                    Add-Sonuc -Adim 'HWiNFO' -Durum 'BILGI' -Deger (T 'menu.hw.acildi')
                } else {
                    $global:TT.HwinfoVar = $false
                    Write-Rozet 'BILGI' (T 'menu.hw.acik_degil')
                    Write-Not $yedekNot
                    if ($occtVar) {
                        Add-Sonuc -Adim 'HWiNFO' -Durum 'BILGI' -Deger (T 'menu.hw.acilmadi_occt')
                    } else {
                        Add-Sonuc -Adim 'HWiNFO' -Durum 'BILGI' -Deger (T 'menu.hw.acilmadi_kayit')
                    }
                }
            } },
        @{ Ad = (T 'menu.adim.disk_hizi'); Grup = 'yuk'; Blok = {
                $adim = T 'menu.dh.adim'
                $b = Get-AracAdim 'CrystalDiskMark' $adim
                if (-not $b) { return }
                $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                Write-Host ''
                Write-Talimat (T 'menu.dh.talimat')
                $s = Wait-AracEnter (T 'menu.test_bitince_enter') -Adlar $b.Adlar -AracAd 'CrystalDiskMark' -ErkenSn 20
                if ($s.Erken) {
                    Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger (T 'menu.dh.erken')
                    return
                }
                if ($s.Kapandi) { Write-Not (T 'menu.dh.kapandi') }
                Write-Not (T 'menu.dh.gir')
                $oku = Read-Sayi (T 'menu.dh.okuma_soru')
                $yaz = Read-Sayi (T 'menu.dh.yazma_soru')
                $ref = T 'menu.dh.referans'
                if ($null -eq $oku -and $null -eq $yaz) {
                    Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'menu.dh.girilmedi') -Not $ref
                } else {
                    $o = $(if ($null -ne $oku) { (Format-Sayi $oku 0) + ' MB/s' } else { '?' })
                    $y = $(if ($null -ne $yaz) { (Format-Sayi $yaz 0) + ' MB/s' } else { '?' })
                    Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'menu.dh.sonuc' $o $y) -Not $ref
                }
            } },
        @{ Ad = (T 'menu.adim.ram'); Grup = 'yuk'; Blok = {
                $adim = T 'menu.ram.adim'
                $b = Get-AracAdim 'TestMem5' $adim
                if (-not $b) { return }
                $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                Write-Host ''
                Write-Talimat (T 'menu.ram.talimat')
                $s = Wait-AracEnter (T 'menu.test_bitince_enter') -Adlar $b.Adlar -AracAd 'TestMem5' -ErkenSn 30
                if ($s.Erken) {
                    Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger (T 'menu.ram.erken')
                    return
                }
                $c = Read-EH (T 'menu.ram.soru')
                switch ($c) {
                    'E' { Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'menu.ram.iyi') }
                    'H' {
                        $n = Read-Metin (T 'menu.ram.not_soru')
                        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger (T 'menu.ram.hata') -Not $n
                    }
                    default { Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger (T 'menu.ram.atlandi') }
                }
            } },
        @{ Ad = (T 'menu.adim.hdd'); Grup = 'yuk'; Blok = {
                $adim = T 'menu.hdd.adim'
                if (-not (Test-HddVar)) {
                    Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'menu.hdd.yok')
                    return
                }
                $b = Get-AracAdim 'Victoria' $adim
                if (-not $b) { return }
                $null = Start-Arac -Yol $b.Yol -Adlar $b.Adlar
                Write-Host ''
                Write-Talimat (T 'menu.hdd.talimat')
                $s = Wait-AracEnter (T 'menu.hdd.enter') -Adlar $b.Adlar -AracAd 'Victoria' -ErkenSn 20
                if ($s.Erken) {
                    Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger (T 'menu.hdd.erken')
                    return
                }
                $c = Read-EH (T 'menu.hdd.soru')
                switch ($c) {
                    'H' { Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'menu.hdd.iyi') }
                    'E' {
                        $n = Read-Metin (T 'menu.hdd.not_soru')
                        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger (T 'menu.hdd.hata') -Not $n
                    }
                    default { Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger (T 'menu.hdd.atlandi') }
                }
            } },
        @{ Ad = (T 'menu.adim.yuk'); Grup = 'yuk'; Blok = {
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
                        if ($b.Anahtar -eq 'OCCT') { $tal += T 'menu.yuk.occt' }
                        else { $tal += T 'menu.yuk.furmark' }
                    } catch {
                        Write-Rozet 'ATLANDI' ("$($b.Ad) – " + (Get-KisaHata $_))
                    }
                }
                if ($calisan.Count -eq 0) {
                    if ($uyumsuz -eq 2) {
                        Add-Sonuc -Adim (T 'menu.yuk.adim') -Durum 'BILGI' -Deger (T 'menu.yuk.calismiyor')
                        return
                    }
                    throw (T 'menu.yuk.baslatilamadi')
                }
                if ($calisan.Count -ge 2) {
                    $tal = @(T 'menu.yuk.ikisi') + $tal
                }
                if ($global:TT.HwinfoVar -eq $true) {
                    $tal += T 'menu.yuk.izle_hwinfo'
                } elseif ($calisan -contains 'OCCT') {
                    $tal += T 'menu.yuk.izle_occt'
                } else {
                    $tal += T 'menu.yuk.izle_yok'
                }
                $tal += T 'menu.yuk.gozle'
                $tal += T 'menu.yuk.durdur'
                $tal += T 'menu.yuk.don'
                Write-Host ''
                Write-Talimat $tal
                $s = Wait-AracEnter (T 'menu.yuk.enter') -Adlar $adlar -AracAd ($calisan -join (T 'menu.yuk.ve')) -ErkenSn 0
                if ($s.Kapandi) { Write-Not (T 'menu.yuk.kapandi_not') }

                $cpu = Read-Sayi (T 'menu.yuk.cpu_soru')
                $gpu = Read-Sayi (T 'menu.yuk.gpu_soru')
                $c = Read-EH (T 'menu.yuk.kararlilik_soru')
                $kAdim = T 'menu.yuk.kararlilik'
                if ($c -eq 'E') {
                    $n = Read-Metin (T 'menu.yuk.ne_oldu')
                    Add-Sonuc -Adim $kAdim -Durum 'UYARI' -Deger (T 'menu.yuk.kararsiz') -Not $n
                } elseif ($c -eq 'H') {
                    Add-Sonuc -Adim $kAdim -Durum 'IYI' -Deger (T 'menu.yuk.kararli')
                } else {
                    Add-Sonuc -Adim $kAdim -Durum 'ATLANDI' -Deger (T 'menu.yuk.kararlilik_atlandi')
                }
                if ($null -ne $cpu) {
                    $d = 'IYI'; $e = '90 °C'
                    if ($cpu -ge 98) { $d = 'UYARI'; $e = '98 °C' } elseif ($cpu -ge 90) { $d = 'DIKKAT'; $e = '90 °C' }
                    Add-Sonuc -Adim (T 'menu.yuk.cpu_adim') -Durum $d -Deger (T 'menu.yuk.cpu_sonuc' (Format-Sayi $cpu 0) $e)
                } else { Add-Sonuc -Adim (T 'menu.yuk.cpu_adim') -Durum 'BILGI' -Deger (T 'menu.yuk.cpu_girilmedi') }
                if ($null -ne $gpu) {
                    $d = 'IYI'; $e = '87 °C'
                    if ($gpu -ge 95) { $d = 'UYARI'; $e = '95 °C' } elseif ($gpu -ge 87) { $d = 'DIKKAT'; $e = '87 °C' }
                    Add-Sonuc -Adim (T 'menu.yuk.gpu_adim') -Durum $d -Deger (T 'menu.yuk.gpu_sonuc' (Format-Sayi $gpu 0) $e)
                } else { Add-Sonuc -Adim (T 'menu.yuk.gpu_adim') -Durum 'BILGI' -Deger (T 'menu.yuk.gpu_girilmedi') }

                if (Test-AracCalisiyor -Adlar $adlar) {
                    $k = Read-EH (T 'menu.yuk.kapat_soru')
                    if ($k -eq 'E') { Close-StresAraclari; Write-Rozet 'BILGI' (T 'menu.yuk.kapatildi') }
                    else { Write-Not (T 'menu.yuk.elle_kapat') }
                }
            } }
    )

    try {
        Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    } finally {
        Stop-SicaklikKaydi
    }
    if ($csv) {
        # Kayit ozeti de yuk testleri bolumune yazilir
        $global:TT.AktifGrup = 'yuk'
        try { Write-SicaklikOzeti -Csv $csv } finally { $global:TT.AktifGrup = '' }
    }
    if ($global:TT.HwinfoVar -eq $true) { Write-Not (T 'menu.hw.kapatabilirsin') }
    Complete-Tur $tur
}

# ---------------------------------------------------------------------
#  MARKA DONANIM TESTI (istege bagli)
#  Ayni oturumun rapor klasorunu kullanir; sonuc ayni rapora yazilir.
# ---------------------------------------------------------------------
function Start-MarkaTuru {
    $tur = T 'menu.tur_marka'
    Start-Tur $tur
    $adimlar = @(
        @{ Ad = (T 'menu.adim.marka'); Grup = 'marka'; Blok = { Invoke-ModulKomutu 'Invoke-MarkaTesti' 'marka_testi.ps1' } }
    )
    # Yeniden baslatmadan once marka_testi.ps1 raporu kendisi kaydeder (Write-RaporKaydi);
    # AktifGrup o anda da 'marka' oldugu icin satir dogru bolume yazilir.
    Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    Complete-Tur $tur
}

# ---------------------------------------------------------------------
#  OTOMATIK TEST (-OtoTest)
#  Hizli Tur'un otomatik adimlari (ayni sira). Etkilesimli sayfa testleri, sarj testi ve
#  marka testi otomatik modda yapilmaz; parlaklik yalnizca BILGI olarak okunur.
# ---------------------------------------------------------------------
function Start-OtoTest {
    $tur = T 'menu.tur_oto'
    Start-Tur $tur
    $adimlar = @(Get-OtomatikAdimlar) + @(Get-ParlaklikAdimi)
    Invoke-Adimlar -Adimlar $adimlar -Tur $tur
    Complete-Tur $tur
}

# ---------------------------------------------------------------------
#  ARAC INDIRICI (yalnizca kullanici menuden secerse)
# ---------------------------------------------------------------------
function Invoke-AracIndirici {
    $betik = Join-Path $SistemDizini 'araclari_indir.ps1'
    if (-not (Test-Path -LiteralPath $betik)) {
        Write-Rozet 'ATLANDI' (T 'menu.indir_yok')
        return
    }
    try {
        & $betik -Dil $Dil -Kok $KokDizin | Out-Host
    } catch [System.Management.Automation.PipelineStoppedException] {
        throw
    } catch {
        Write-Rozet 'ATLANDI' (T 'menu.indir_hata' (Get-KisaHata $_))
    } finally {
        # Yeni indirilen araclarin bulunabilmesi icin dosya onbellegini temizle
        $global:TT_DosyaOnbellek = @{}
    }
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
        Write-Renkli (T 'menu.cihaz') 'DarkGray' -AyniSatir
        Write-Renkli $kim 'White'
    }
    Write-Uyumluluk
    Write-Host ''
    $ogeler = @(
        @{ N = '1'; Ad = (T 'menu.tur_hizli');  Ac = (T 'menu.m1_ac'); R = 'Green' },
        @{ N = '2'; Ad = (T 'menu.tur_stres');  Ac = (T 'menu.m2_ac'); R = 'Yellow' },
        @{ N = '3'; Ad = (T 'menu.m3_ad');      Ac = (T 'menu.m3_ac'); R = 'Magenta' },
        @{ N = '4'; Ad = (T 'menu.m4_ad');      Ac = (T 'menu.m4_ac'); R = 'Cyan' },
        @{ N = '5'; Ad = (T 'menu.m5_ad');      Ac = (T 'menu.m5_ac'); R = 'DarkYellow' },
        @{ N = '6'; Ad = (T 'menu.m6_ad');      Ac = '';               R = 'Gray' }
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
            Write-Rozet 'ATLANDI' (T 'menu.beklenmeyen' (Get-KisaHata $_))
        }
        exit 0
    }

    $devam = $true
    $anaMenuEnter = T 'menu.ana_menu_enter'
    while ($devam) {
        try {
            Show-Menu
            Write-Renkli (T 'menu.secim') 'White' -AyniSatir
            $secim = Read-Guvenli
            if ($null -eq $secim) { break }
            switch ($secim.Trim()) {
                '1' { try { Clear-Host } catch { }; Write-Banner; Start-HizliTur; Wait-Enter $anaMenuEnter }
                '2' { try { Clear-Host } catch { }; Write-Banner; Start-StresTuru; Wait-Enter $anaMenuEnter }
                '3' { try { Clear-Host } catch { }; Write-Banner; Start-MarkaTuru; Wait-Enter $anaMenuEnter }
                '4' { Open-SonRapor; Wait-Enter $anaMenuEnter }
                '5' { try { Clear-Host } catch { }; Write-Banner; Invoke-AracIndirici; Wait-Enter $anaMenuEnter }
                '6' { $devam = $false }
                default { }
            }
        } catch [System.Management.Automation.PipelineStoppedException] {
            throw
        } catch {
            Write-Rozet 'ATLANDI' (T 'menu.beklenmeyen' (Get-KisaHata $_))
            Wait-Enter $anaMenuEnter
        }
    }
    Write-Host ''
    Write-Renkli ('  ' + (T 'menu.gorusmek')) 'Cyan'
    Write-Host ''
} finally {
    # Ctrl+C dahil her cikista: arka plan kaydini ve kisa omurlu yardimci surecleri kapat
    Stop-SicaklikKaydi
    Stop-GeciciIslemler
}
exit 0
