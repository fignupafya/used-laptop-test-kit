# =====================================================================
#  ortak.ps1  -  Ortak yardimci fonksiyonlar
#  (dil/metin tablolari, renkli cikti, basliklar, durum rozetleri, arac bulma,
#   guvenli calistirma, zaman asimli harici komut, konsol uyumlulugu, E/H sorulari,
#   sonuc biriktirici)
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
# =====================================================================

Set-StrictMode -Off

# ---------------------------------------------------------------------
#  Genel durum
# ---------------------------------------------------------------------
function Initialize-TT {
    param([Parameter(Mandatory = $true)][string]$Kok, [switch]$Otomatik)

    $global:TT = @{
        Kok            = $Kok
        SistemDizini   = (Join-Path $Kok '_sistem')
        AraclarDizini  = (Join-Path $Kok 'araclar')
        SayfaDizini    = (Join-Path (Join-Path $Kok '_sistem') 'test_sayfalari')
        RaporKok       = (Join-Path $Kok 'raporlar')
        RaporDizini    = $null
        Otomatik       = [bool]$Otomatik
        AktifTur       = ''
        AktifGrup      = ''
        Sonuclar       = (New-Object System.Collections.ArrayList)
        Cihaz          = [ordered]@{}
        Ekler          = (New-Object System.Collections.ArrayList)
        UreticiModel   = ''
        Uretici        = ''
        SeriNo         = ''
        HddVar         = $null
        HwinfoVar      = $null
        SModu          = $false
        Yonetici       = $false
        Mimari         = 'x64'
        X64Emulasyon   = $false
        Derleme        = 0
        WinAd          = ''
        Tasinabilir    = $null
        TestEksik      = @()
        TestSaltOkunur = $false
        Baslangic      = (Get-Date)
    }

    # Rozet metinleri dile gore (Initialize-Dil once cagrilmalidir; cagrilmadiysa T Turkceye duser).
    $global:TT_Rozet = @{
        IYI     = @{ Metin = (T 'ortak.rozet.iyi');     Renk = 'Green'    ; Sira = 3 }
        DIKKAT  = @{ Metin = (T 'ortak.rozet.dikkat');  Renk = 'Yellow'   ; Sira = 2 }
        UYARI   = @{ Metin = (T 'ortak.rozet.uyari');   Renk = 'Red'      ; Sira = 1 }
        BILGI   = @{ Metin = (T 'ortak.rozet.bilgi');   Renk = 'Cyan'     ; Sira = 4 }
        ATLANDI = @{ Metin = (T 'ortak.rozet.atlandi'); Renk = 'DarkGray' ; Sira = 5 }
    }

    $global:TT_AracTanim = Get-AracTanimlari -Kok $Kok
    $global:TT_DosyaOnbellek = @{}
    $global:TT_Gecici = New-Object System.Collections.ArrayList
}

# ---------------------------------------------------------------------
#  Dil (TR / EN)
#  Metinler _sistem\dil\<modul>.<dil>.psd1 dosyalarindadir (anahtar = metin).
#  Kod icinde yalnizca anahtar kullanilir:  T 'anahtar' [bicim argumanlari]
#  Eksik bir anahtar once Turkce tabloya, o da yoksa anahtarin kendisine duser.
# ---------------------------------------------------------------------
function Initialize-Dil {
    param([string]$Dil = 'tr')
    if (@('tr', 'en') -notcontains $Dil) { $Dil = 'tr' }
    $global:TT_Dil = $Dil
    $global:TT_Metin = @{}
    $global:TT_MetinYedek = @{}
    $dilDizini = Join-Path (Split-Path -Parent $PSScriptRoot) 'dil'
    foreach ($kod in (@('tr', $Dil) | Select-Object -Unique)) {
        $dosyalar = @(Get-ChildItem -LiteralPath $dilDizini -Filter "*.$kod.psd1" -ErrorAction SilentlyContinue | Sort-Object Name)
        foreach ($d in $dosyalar) {
            $h = $null
            try { $h = Import-PowerShellDataFile -LiteralPath $d.FullName -ErrorAction Stop } catch { $h = $null }
            if (-not $h) { continue }
            foreach ($k in $h.Keys) {
                if ($kod -eq 'tr') { $global:TT_MetinYedek[$k] = $h[$k] }
                if ($kod -eq $Dil) { $global:TT_Metin[$k] = $h[$k] }
            }
        }
    }
    $kultur = @{ tr = 'tr-TR'; en = 'en-US' }[$Dil]
    try { $global:TT_Kultur = [Globalization.CultureInfo]::GetCultureInfo($kultur) } catch { $global:TT_Kultur = [Globalization.CultureInfo]::InvariantCulture }
}

function T {
    # Kullanim: T 'anahtar'            -> metin
    #           T 'anahtar' $a $b      -> [string]::Format(metin, $a, $b)  ({0}, {1} ...)
    param(
        [Parameter(Mandatory = $true, Position = 0)][string]$Anahtar,
        [Parameter(ValueFromRemainingArguments = $true)][object[]]$Arg
    )
    if ($null -eq $global:TT_Metin) { Initialize-Dil 'tr' }
    $s = $global:TT_Metin[$Anahtar]
    if ($null -eq $s) { $s = $global:TT_MetinYedek[$Anahtar] }
    if ($null -eq $s) { return $Anahtar }
    # Not: tek argumanli @(0) / @('') dizisi PowerShell'de $false sayilir; bu yuzden Count ile bakilir.
    if ($null -ne $Arg -and $Arg.Count -gt 0) {
        try { return [string]::Format($global:TT_Kultur, $s, $Arg) } catch { return $s }
    }
    return $s
}

function Get-AracManifesti {
    # _sistem\araclar.psd1 -> arac tanimlari dizisi (tek kaynak). Okunamazsa bos dizi.
    # -Kok verilirse <Kok>\_sistem\araclar.psd1 okunur; verilmezse bu dosyanin yanindaki _sistem klasoru.
    param([string]$Kok = '')
    $sistem = Split-Path -Parent $PSScriptRoot
    if ($Kok) { $sistem = Join-Path $Kok '_sistem' }
    $yol = Join-Path $sistem 'araclar.psd1'
    try { return @((Import-PowerShellDataFile -LiteralPath $yol -ErrorAction Stop).Araclar) } catch { return @() }
}

function Get-AracTanimlari {
    # Manifestten arac tablosu: Anahtar -> @{ Ad, Folder, Klasor, Dizin, Patterns, Adlar, Surucu, Yonetici, Adimda }
    #   Klasor : koke gore klasor (manifestteki gibi, orn. 'araclar\HWiNFO64')
    #   Folder : araclar\ altindaki klasor adi (eski arayuz: Find-Tool / -TestEksikArac bununla eslesir)
    #   Dizin  : tam yol
    # Manifest okunamazsa tablo bos kalir; araclar "bulunamadi" sayilir, program cokmez.
    param([Parameter(Mandatory = $true)][string]$Kok)
    $tablo = [ordered]@{}
    foreach ($a in @(Get-AracManifesti -Kok $Kok)) {
        try {
            if (-not $a -or -not $a.Anahtar -or -not $a.Klasor) { continue }
            $klasor = ([string]$a.Klasor).Trim().TrimEnd('\')
            $ad = [string]$a.Ad
            if (-not $ad) { $ad = [string]$a.Anahtar }
            $tablo[[string]$a.Anahtar] = @{
                Ad       = $ad
                Folder   = ($klasor -replace '^araclar\\', '')
                Klasor   = $klasor
                Dizin    = (Join-Path $Kok $klasor)
                Patterns = @($a.Patterns | Where-Object { $_ })
                Adlar    = @($a.Adlar | Where-Object { $_ })
                Surucu   = [bool]$a.Surucu
                Yonetici = [bool]$a.Yonetici
                Adimda   = [bool]$a.Adimda
            }
        } catch { }
    }
    return $tablo
}

function Get-RozetBilgi {
    param([string]$Durum)
    $k = ([string]$Durum).ToUpperInvariant()
    if ($global:TT_Rozet -and $global:TT_Rozet.ContainsKey($k)) { return $global:TT_Rozet[$k] }
    return @{ Metin = [string]$Durum; Renk = 'Gray'; Sira = 9 }
}

function Test-Yonetici {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $p  = New-Object Security.Principal.WindowsPrincipal($id)
        return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

# ---------------------------------------------------------------------
#  Ortam: Windows surumu, islemci mimarisi, tasinabilir mi
# ---------------------------------------------------------------------
function Get-WindowsBilgisi {
    # Dilden bagimsiz: kayit defteri + sayisal alanlar
    $r = @{ Major = 0; Derleme = 0; Ubr = 0; Surum = ''; Ad = 'Windows'; Surumu = '' }
    try {
        $cv = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
        if ($null -ne $cv.CurrentMajorVersionNumber) { $r.Major = [int]$cv.CurrentMajorVersionNumber }
        $d = 0
        if ([int]::TryParse([string]$cv.CurrentBuildNumber, [ref]$d)) { $r.Derleme = $d }
        if ($null -ne $cv.UBR) { $r.Ubr = [int]$cv.UBR }
        $r.Surum = [string]$cv.DisplayVersion
        if (-not $r.Surum) { $r.Surum = [string]$cv.ReleaseId }
        $r.Surumu = [string]$cv.EditionID
    } catch { }
    if ($r.Derleme -le 0) {
        try { $v = [Environment]::OSVersion.Version; $r.Major = $v.Major; $r.Derleme = $v.Build } catch { }
    }
    if ($r.Major -ge 10 -or $r.Derleme -ge 10240) {
        if ($r.Major -lt 10) { $r.Major = 10 }
        if ($r.Derleme -ge 22000) { $r.Ad = 'Windows 11' } else { $r.Ad = 'Windows 10' }
    } else {
        $r.Ad = (T 'ortak.win_eski')
    }
    return $r
}

function Get-Mimari {
    # Yerel (native) islemci mimarisi: x64, ARM64 veya x86.
    # 32-bit veya emule surecte bile dogru sonuc icin once kayit defterine bakilir.
    $m = ''
    try {
        $m = [string](Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' -Name 'PROCESSOR_ARCHITECTURE' -ErrorAction Stop).PROCESSOR_ARCHITECTURE
    } catch { }
    if (-not $m) { $m = [string]$env:PROCESSOR_ARCHITEW6432 }
    if (-not $m) { $m = [string]$env:PROCESSOR_ARCHITECTURE }
    switch -regex ($m.ToUpperInvariant()) {
        'ARM64'       { return 'ARM64' }
        'AMD64|IA64'  { return 'x64' }
        'X86'         {
            try { if ([Environment]::Is64BitOperatingSystem) { return 'x64' } } catch { }
            return 'x86'
        }
    }
    try { if ([Environment]::Is64BitOperatingSystem) { return 'x64' } } catch { }
    return 'x86'
}

function Initialize-Ortam {
    param([string]$TestMimari = '')
    $w = Get-WindowsBilgisi
    $global:TT.Derleme = $w.Derleme
    $global:TT.WinAd = $w.Ad
    $global:TT.WinSurum = $w.Surum
    $global:TT.WinMajor = $w.Major
    $global:TT.Mimari = Get-Mimari
    if ($TestMimari -and $TestMimari -match '^(x64|x86|ARM64)$') { $global:TT.Mimari = $Matches[1] }
    # ARM64 Windows'ta x64 programlar yalnizca Windows 11'de (emulasyonla) calisir; x86 her zaman.
    $global:TT.X64Emulasyon = ($global:TT.Mimari -eq 'ARM64' -and $global:TT.Derleme -ge 22000)
}

function Get-Tasinabilir {
    # Doner: $true (laptop/tablet), $false (masaustu), $null (bilinmiyor)
    if ($null -ne $global:TT.Tasinabilir) { return $global:TT.Tasinabilir }
    $sonuc = $null
    try {
        $tasinabilir = @(8, 9, 10, 11, 12, 14, 18, 21, 30, 31, 32)
        $masaustu = @(3, 4, 5, 6, 7, 13, 15, 16, 17, 23, 24, 34, 35, 36)
        foreach ($e in (Get-CimGuvenli 'Win32_SystemEnclosure')) {
            foreach ($t in @($e.ChassisTypes)) {
                if ($tasinabilir -contains [int]$t) { $sonuc = $true; break }
                if ($masaustu -contains [int]$t) { $sonuc = $false }
            }
            if ($sonuc -eq $true) { break }
        }
        if ($null -eq $sonuc) {
            $cs = Get-CimGuvenli 'Win32_ComputerSystem' | Select-Object -First 1
            if ($cs -and $null -ne $cs.PCSystemType) {
                if ([int]$cs.PCSystemType -eq 2) { $sonuc = $true } elseif ([int]$cs.PCSystemType -in 1, 3) { $sonuc = $false }
            }
        }
        if ($null -eq $sonuc -and @(Get-CimGuvenli 'Win32_Battery').Count -gt 0) { $sonuc = $true }
    } catch { }
    $global:TT.Tasinabilir = $sonuc
    return $sonuc
}

# ---------------------------------------------------------------------
#  Konsol: genislik ve karakter uyumlulugu
# ---------------------------------------------------------------------
function Initialize-Konsol {
    # UTF-8 ayarlanamazsa veya eski (legacy) konsol kullaniliyorsa "uyumlu mod":
    # kutu/ozel karakterler, konsolun gosterebildigi karakterlere cevrilir.
    param([switch]$ZorlaUyumlu)
    $global:TT_Ascii = $false
    $global:TT_KonsolKod = $null
    $ilk = $null
    try { $ilk = [Console]::OutputEncoding } catch { }
    $utf8 = $false
    try {
        [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
        $utf8 = ([Console]::OutputEncoding.CodePage -eq 65001)
    } catch { }
    $eskiKonsol = $false
    try {
        $v = (Get-ItemProperty -LiteralPath 'HKCU:\Console' -Name 'ForceV2' -ErrorAction Stop).ForceV2
        if ($null -ne $v -and [int]$v -eq 0) { $eskiKonsol = $true }
    } catch { }

    $cp = 0
    if ($ZorlaUyumlu) {
        $global:TT_Ascii = $true
        $cp = 20127   # saf ASCII (test icin)
    } elseif ($eskiKonsol -or -not $utf8) {
        $global:TT_Ascii = $true
        # Eski konsolda UTF-8 kod sayfasi hatali gorunum verir; sistemin OEM kod sayfasina don.
        if ($eskiKonsol -and $ilk) { try { [Console]::OutputEncoding = $ilk } catch { } }
        try { $cp = [Console]::OutputEncoding.CodePage } catch { }
        if (-not $cp -or $cp -eq 65001) { try { $cp = [int](Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Nls\CodePage' -ErrorAction Stop).OEMCP } catch { $cp = 20127 } }
    }
    if ($global:TT_Ascii) {
        try {
            $global:TT_KonsolKod = [Text.Encoding]::GetEncoding($cp, [Text.EncoderFallback]::ExceptionFallback, [Text.DecoderFallback]::ExceptionFallback)
        } catch {
            $global:TT_KonsolKod = [Text.Encoding]::GetEncoding(20127, [Text.EncoderFallback]::ExceptionFallback, [Text.DecoderFallback]::ExceptionFallback)
        }
        $global:TT_KarOnbellek = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
        $global:TT_AsciiHarita = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
        $cift = @(
            '═', '=', '║', '|', '╔', '+', '╗', '+', '╚', '+', '╝', '+', '─', '-', '━', '=', '▌', '>', '■', '#', '□', '.', '░', '.',
            '·', '-', '–', '-', '—', '-', '…', '...', '✎', '>', '↵', '>', '»', '>', '✓', '+', '•', '*', '°', '',
            'ç', 'c', 'Ç', 'C', 'ğ', 'g', 'Ğ', 'G', 'ı', 'i', 'İ', 'I', 'ö', 'o', 'Ö', 'O', 'ş', 's', 'Ş', 'S', 'ü', 'u', 'Ü', 'U',
            'â', 'a', 'Â', 'A', 'î', 'i', 'û', 'u', 'é', 'e', 'ä', 'a', 'Ä', 'A', 'ß', 'ss'
        )
        for ($i = 0; $i -lt $cift.Count; $i += 2) { $global:TT_AsciiHarita[[string]$cift[$i]] = [string]$cift[$i + 1] }
        # Tipografik tirnaklar (PowerShell bunlari tirnak isareti sayar; kod noktasiyla eklenir)
        foreach ($kn in @(0x201C, 0x201D)) { $global:TT_AsciiHarita[[string][char]$kn] = '"' }
        foreach ($kn in @(0x2018, 0x2019)) { $global:TT_AsciiHarita[[string][char]$kn] = "'" }
    }
}

function ConvertTo-KonsolMetni {
    param([string]$Metin)
    if (-not $global:TT_Ascii -or [string]::IsNullOrEmpty($Metin)) { return $Metin }
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $Metin.ToCharArray()) {
        if ([int]$ch -lt 128) { [void]$sb.Append($ch); continue }
        $k = [string]$ch
        $r = $null
        if (-not $global:TT_KarOnbellek.TryGetValue($k, [ref]$r)) {
            $r = $null
            try { $null = $global:TT_KonsolKod.GetBytes($k); $r = $k } catch { }
            if ($null -eq $r) {
                $h = $null
                if ($global:TT_AsciiHarita.TryGetValue($k, [ref]$h)) { $r = $h } else { $r = '?' }
            }
            $global:TT_KarOnbellek[$k] = $r
        }
        [void]$sb.Append($r)
    }
    return $sb.ToString()
}

function Get-KonsolGenislik {
    # Konsol yoksa / okunamazsa 100 kabul edilir.
    $w = 0
    try { $w = [int]$Host.UI.RawUI.WindowSize.Width } catch { }
    if ($w -le 0) { try { $w = [int][Console]::WindowWidth } catch { } }
    if ($w -le 0) { $w = 100 }
    if ($w -lt 30) { $w = 30 }
    return $w
}

# ---------------------------------------------------------------------
#  Renkli cikti
# ---------------------------------------------------------------------
function Write-Renkli {
    param([string]$Metin = '', [string]$Renk = 'Gray', [switch]$AyniSatir, [string]$Arka = '')
    if ($global:TT_Ascii) { $Metin = ConvertTo-KonsolMetni $Metin }
    try {
        $p = @{ Object = $Metin; ForegroundColor = $Renk; NoNewline = [bool]$AyniSatir }
        if ($Arka) { $p.BackgroundColor = $Arka }
        Write-Host @p
    } catch {
        try { Write-Host $Metin -NoNewline:$AyniSatir } catch { }
    }
}

function Write-Cizgi {
    param([string]$Renk = 'DarkCyan', [string]$Karakter = '─', [int]$Uzunluk = 70)
    $azami = (Get-KonsolGenislik) - 4
    if ($Uzunluk -gt $azami) { $Uzunluk = $azami }
    if ($Uzunluk -lt 10) { $Uzunluk = 10 }
    Write-Renkli ('  ' + ($Karakter * $Uzunluk)) $Renk
}

function Write-Banner {
    $g = [Math]::Min(72, (Get-KonsolGenislik) - 6)
    if ($g -lt 20) { $g = 20 }
    $ust = '  ╔' + ('═' * $g) + '╗'
    $alt = '  ╚' + ('═' * $g) + '╝'
    $satirlar = @(
        @{ T = ''; R = 'White' },
        @{ T = (T 'ortak.banner_baslik'); R = 'White' },
        @{ T = (T 'ortak.banner_alt'); R = 'Gray' },
        @{ T = ''; R = 'White' }
    )
    Write-Host ''
    Write-Renkli $ust 'Cyan'
    foreach ($s in $satirlar) {
        $t = ConvertTo-KonsolMetni ([string]$s.T)
        if ($t.Length -gt $g) { $t = $t.Substring(0, $g) }
        $bos = $g - $t.Length
        $sol = [int][Math]::Floor($bos / 2)
        $sag = $bos - $sol
        Write-Renkli '  ║' 'Cyan' -AyniSatir
        Write-Renkli ((' ' * $sol) + $t + (' ' * $sag)) $s.R -AyniSatir
        Write-Renkli '║' 'Cyan'
    }
    Write-Renkli $alt 'Cyan'
}

function Write-Bolum {
    param([string]$Baslik, [string]$Renk = 'Magenta')
    Write-Host ''
    Write-Renkli ('  ▌ ' + $Baslik) $Renk
    Write-Cizgi -Renk 'DarkGray'
}

function Write-AdimBaslik {
    param([int]$No, [int]$Toplam, [string]$Ad, [string]$Tur = '')
    Write-Host ''
    Write-Cizgi -Renk 'DarkCyan' -Karakter '═'
    Write-Renkli '  ' -AyniSatir
    Write-Renkli (T 'ortak.adim' $No $Toplam) 'White' -AyniSatir -Arka 'DarkCyan'
    Write-Renkli ('  ·  ' + $Ad) 'White'
    # Ilerleme cubugu
    $dolu = [Math]::Max(0, [Math]::Min($Toplam, $No - 1))
    $bos  = $Toplam - $dolu
    $yuzde = 0
    if ($Toplam -gt 0) { $yuzde = [int](($dolu * 100) / $Toplam) }
    Write-Renkli '  ' -AyniSatir
    if ($Tur) { Write-Renkli ($Tur + '  ') 'DarkGray' -AyniSatir }
    Write-Renkli ('■' * $dolu) 'Green' -AyniSatir
    Write-Renkli ('■') 'Yellow' -AyniSatir
    if ($bos -gt 1) { Write-Renkli ('░' * ($bos - 1)) 'DarkGray' -AyniSatir }
    Write-Renkli (T 'ortak.tamamlanan' $yuzde) 'DarkGray'
    Write-Cizgi -Renk 'DarkCyan' -Karakter '═'
}

function Write-Rozet {
    param([string]$Durum, [string]$Metin, [int]$Girinti = 2)
    $r = Get-RozetBilgi $Durum
    Write-Renkli (' ' * $Girinti) -AyniSatir
    Write-Renkli ('[ ' + ([string]$r.Metin).PadRight(7) + ' ]') $r.Renk -AyniSatir
    Write-Renkli (' ' + $Metin) 'White'
}

function Write-Satir {
    # "Etiket : Deger" bicimli bilgi satiri
    param([string]$Etiket, [string]$Deger, [string]$Renk = 'White')
    Write-Renkli ('    ' + $Etiket.PadRight(20)) 'DarkCyan' -AyniSatir
    Write-Renkli ': ' 'DarkGray' -AyniSatir
    Write-Renkli $Deger $Renk
}

function Write-Talimat {
    # Numarali talimat listesi
    param([string[]]$Satirlar, [string]$Baslik = '')
    if (-not $Baslik) { $Baslik = T 'ortak.yapilacaklar' }
    Write-Renkli ('  ' + $Baslik + ':') 'Yellow'
    $i = 1
    foreach ($s in $Satirlar) {
        Write-Renkli ("   $i) ") 'Yellow' -AyniSatir
        Write-Renkli $s 'White'
        $i++
    }
}

function Write-Not {
    param([string]$Metin)
    Write-Renkli ('    ' + $Metin) 'DarkGray'
}

# ---------------------------------------------------------------------
#  Sayi bicimleme: gosterim secili dilin kulturuyle (tr: 1.234,5 · en: 1,234.5),
#  ayristirma her zaman InvariantCulture (ConvertTo-Sayi).
# ---------------------------------------------------------------------
function Format-Sayi {
    param($Deger, [int]$Basamak = 0)
    $k = $global:TT_Kultur
    if (-not $k) { $k = [Globalization.CultureInfo]::InvariantCulture }
    try { return ([double]$Deger).ToString('N' + $Basamak, $k) } catch { return [string]$Deger }
}

function ConvertTo-Sayi {
    # Metni sayiya cevirir (InvariantCulture). Olmazsa $null.
    param($Deger)
    if ($null -eq $Deger) { return $null }
    $d = 0.0
    if ([double]::TryParse(([string]$Deger).Trim(), [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
    return $null
}

# ---------------------------------------------------------------------
#  Sonuc biriktirici
# ---------------------------------------------------------------------
function Add-Sonuc {
    param(
        [string]$Adim,
        [ValidateSet('IYI', 'DIKKAT', 'UYARI', 'BILGI', 'ATLANDI')][string]$Durum = 'BILGI',
        [string]$Deger = '',
        [string]$Not = '',
        [switch]$Sessiz
    )
    $kayit = [pscustomobject]@{
        Tur   = $global:TT.AktifTur
        Grup  = [string]$global:TT.AktifGrup
        Adim  = $Adim
        Durum = $Durum
        Deger = $Deger
        Not   = $Not
        Zaman = (Get-Date)
    }
    [void]$global:TT.Sonuclar.Add($kayit)
    if (-not $Sessiz) {
        Write-Rozet $Durum $Deger
        if ($Not) { Write-Not $Not }
    }
}

function Set-Cihaz {
    param([string]$Anahtar, $Deger)
    try {
        if ($null -eq $Deger) { $Deger = '' }
        $global:TT.Cihaz[$Anahtar] = [string]$Deger
    } catch { }
}

function Add-Ek {
    param([string]$Ad, [string]$Yol)
    try {
        foreach ($e in $global:TT.Ekler) { if ($e.Yol -eq $Yol) { return } }
        [void]$global:TT.Ekler.Add([pscustomobject]@{ Ad = $Ad; Yol = $Yol })
    } catch { }
}

function Get-KisaHata {
    param($Hata)
    try {
        $m = ''
        if ($Hata -is [System.Management.Automation.ErrorRecord]) { $m = $Hata.Exception.Message }
        elseif ($Hata -is [Exception]) { $m = $Hata.Message }
        else { $m = [string]$Hata }
        $m = (($m -split "`r?`n") | Where-Object { $_.Trim() } | Select-Object -First 1)
        if (-not $m) { $m = T 'ortak.bilinmeyen_hata' }
        $m = $m.Trim()
        if ($m.Length -gt 110) { $m = $m.Substring(0, 107) + '...' }
        return $m
    } catch { return (T 'ortak.bilinmeyen_hata') }
}

function Get-HataKodu {
    # Hata zincirindeki Win32 hata kodunu (dilden bagimsiz) bulur; yoksa $null.
    param($Hata)
    try {
        $e = $Hata
        if ($e -is [System.Management.Automation.ErrorRecord]) { $e = $e.Exception }
        while ($e) {
            if ($e -is [System.ComponentModel.Win32Exception]) { return [int]$e.NativeErrorCode }
            $e = $e.InnerException
        }
    } catch { }
    return $null
}

# ---------------------------------------------------------------------
#  Guvenli calistirma
# ---------------------------------------------------------------------
function Invoke-GuvenliAdim {
    # Bir adimi try/catch icinde calistirir. Hata olursa "ATLANDI" yazar ve devam eder.
    param([string]$Ad, [scriptblock]$Blok)
    $ErrorActionPreference = 'Stop'
    try {
        $null = & $Blok
    } catch {
        $sebep = Get-KisaHata $_
        Add-Sonuc -Adim $Ad -Durum 'ATLANDI' -Deger "$Ad – $sebep"
    }
}

function Wait-Islem {
    # Sureci en fazla $Ms milisaniye bekler. Kisa dilimlerle bekledigi icin Ctrl+C hemen etkili olur.
    param($Islem, [int]$Ms)
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($true) {
        try { if ($Islem.WaitForExit(250)) { return $true } } catch { return $true }
        if ($sw.ElapsedMilliseconds -ge $Ms) { return $false }
    }
}

function Stop-GeciciIslemler {
    # Arka planda baslatilmis kisa omurlu surecleri (powercfg, netsh, CrystalDiskInfo /CopyExit) kapatir.
    try {
        foreach ($p in @($global:TT_Gecici)) {
            try { if (-not $p.HasExited) { $p.Kill() } } catch { }
        }
        $global:TT_Gecici.Clear()
    } catch { }
}

function Resolve-SistemAraci {
    # System32 aracinin tam yolu (32-bit surecte Sysnative uzerinden 64-bit surum).
    param([string]$Ad)
    $sr = $env:SystemRoot
    if (-not $sr) { $sr = 'C:\Windows' }
    $adaylar = @()
    try { if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { $adaylar += (Join-Path $sr "Sysnative\$Ad") } } catch { }
    $adaylar += (Join-Path $sr "System32\$Ad")
    foreach ($a in $adaylar) { if (Test-Path -LiteralPath $a) { return $a } }
    try {
        $c = Get-Command $Ad -CommandType Application -ErrorAction Stop | Select-Object -First 1
        if ($c) { return $c.Path }
    } catch { }
    return $null
}

function ConvertTo-KomutArgumani {
    param([string]$A)
    if ($null -eq $A) { return '""' }
    if ($A -notmatch '[\s"]' -and $A.Length -gt 0) { return $A }
    $s = $A -replace '(\\*)"', '$1$1\"'
    $s = $s -replace '(\\+)$', '$1$1'
    return '"' + $s + '"'
}

function Invoke-Yerel {
    # Harici bir komutu (powercfg, netsh, dsregcmd ...) zaman asimiyla, pencere acmadan calistirir.
    # Ciktiyi string dizisi olarak dondurur; cikis kodu $global:TT_SonCikisKodu (zaman asimi: -999).
    param([Parameter(Mandatory = $true)][string]$Komut, [string[]]$Argumanlar = @(), [int]$ZamanAsimiSn = 30)
    $global:TT_SonCikisKodu = $null
    $yol = $Komut
    if (-not [IO.Path]::IsPathRooted($Komut)) { $yol = Resolve-SistemAraci $Komut }
    if (-not $yol) { return @() }
    $p = $null
    $metin = ''
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $yol
        $psi.Arguments = ((@($Argumanlar) | ForEach-Object { ConvertTo-KomutArgumani $_ }) -join ' ')
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        try {
            $oem = [int](Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Nls\CodePage' -ErrorAction Stop).OEMCP
            $psi.StandardOutputEncoding = [Text.Encoding]::GetEncoding($oem)
            $psi.StandardErrorEncoding = [Text.Encoding]::GetEncoding($oem)
        } catch { }
        $p = [System.Diagnostics.Process]::Start($psi)
        [void]$global:TT_Gecici.Add($p)
        $gorevOut = $p.StandardOutput.ReadToEndAsync()
        $gorevErr = $p.StandardError.ReadToEndAsync()
        if (Wait-Islem -Islem $p -Ms ($ZamanAsimiSn * 1000)) {
            try { $p.WaitForExit() } catch { }
            try { $global:TT_SonCikisKodu = $p.ExitCode } catch { }
        } else {
            try { $p.Kill() } catch { }
            $global:TT_SonCikisKodu = -999
        }
        try { if ($gorevOut.Wait(3000)) { $metin = [string]$gorevOut.Result } } catch { }
        try { $null = $gorevErr.Wait(1000) } catch { }
    } catch {
        $metin = ''
    } finally {
        if ($p) {
            try { if (-not $p.HasExited) { $p.Kill() } } catch { }
            try { [void]$global:TT_Gecici.Remove($p) } catch { }
        }
    }
    if (-not $metin) { return @() }
    return @($metin -split "`r?`n")
}

function Get-CimGuvenli {
    param([string]$Sinif, [string]$Namespace = 'root\cimv2', [string]$Filtre = '', [int]$ZamanAsimiSn = 20)
    try {
        $p = @{ ClassName = $Sinif; Namespace = $Namespace; ErrorAction = 'Stop'; OperationTimeoutSec = $ZamanAsimiSn }
        if ($Filtre) { $p.Filter = $Filtre }
        return @(Get-CimInstance @p)
    } catch {
        return @()
    }
}

function Get-Temiz {
    # WMI'dan gelen anlamsiz degerleri ("To be filled by O.E.M." vb.) eler.
    param($Deger)
    if ($null -eq $Deger) { return '' }
    $s = ([string]$Deger).Trim()
    if ([regex]::IsMatch($s, '^(To be filled.*|Default string|System (Product Name|Serial Number|Version|manufacturer)|None|NULL|N/A|Not Applicable|0+|Invalid|Unknown|O\.E\.M\.|Type1ProductConfigId|xxxx*)$', 'IgnoreCase, CultureInvariant')) { return '' }
    return $s
}

function Format-Boyut {
    param([double]$Bayt)
    if ($Bayt -le 0) { return '?' }
    $gb = $Bayt / 1GB
    if ($gb -ge 1000) { return ((Format-Sayi ($Bayt / 1TB) 2) + ' TB') }
    if ($gb -ge 10) { return ((Format-Sayi $gb 0) + ' GB') }
    return ((Format-Sayi $gb 1) + ' GB')
}

# ---------------------------------------------------------------------
#  Kullanici girdisi
# ---------------------------------------------------------------------
function Read-Guvenli {
    param([string]$Istem = '')
    try {
        if ($Istem) { Write-Renkli $Istem 'White' -AyniSatir }
        $c = Read-Host
        if ($null -eq $c) { return $null }
        return [string]$c
    } catch [System.Management.Automation.PipelineStoppedException] {
        throw
    } catch {
        return $null
    }
}

function Read-EH {
    # Doner (dilden bagimsiz ic kodlar): 'E' (evet), 'H' (hayir), 'A' (atla).
    # Her iki dilde de E/Y/EVET/YES, H/N/HAYIR/NO ve A/S/ATLA/SKIP kabul edilir;
    # istemde secili dilin harfleri gosterilir (tr: E/H, A = atla · en: Y/N, S = skip).
    param([string]$Soru)
    if ($global:TT.Otomatik) { return 'A' }
    $deneme = 0
    while ($true) {
        $deneme++
        Write-Renkli '  ? ' 'Magenta' -AyniSatir
        Write-Renkli $Soru 'White' -AyniSatir
        Write-Renkli (T 'ortak.eh_secenek') 'Yellow' -AyniSatir
        Write-Renkli (T 'ortak.eh_atla') 'DarkGray' -AyniSatir
        $c = Read-Guvenli
        if ($null -eq $c) { return 'A' }
        $c = $c.Trim().ToUpperInvariant()
        if ($c -match '^(E|EVET|Y|YES|J|JA)$') { return 'E' }
        if ($c -match '^(H|HAYIR|HAYİR|N|NO|NEIN)$') { return 'H' }
        if ($c -match '^(A|ATLA|S|SKIP)$') { return 'A' }
        Write-Renkli ('    ' + (T 'ortak.eh_tekrar')) 'DarkYellow'
        if ($deneme -ge 10) { return 'A' }
    }
}

function Read-Metin {
    param([string]$Soru)
    if ($global:TT.Otomatik) { return '' }
    Write-Renkli '  > ' 'Magenta' -AyniSatir
    Write-Renkli $Soru 'White' -AyniSatir
    Write-Renkli (T 'ortak.bos_gecilebilir') 'DarkGray' -AyniSatir
    $c = Read-Guvenli
    if ($null -eq $c) { return '' }
    return $c.Trim()
}

function Read-Sayi {
    # Bos birakilirsa $null doner. Ondalik icin virgul veya nokta kabul eder.
    param([string]$Soru)
    if ($global:TT.Otomatik) { return $null }
    $deneme = 0
    while ($true) {
        $deneme++
        Write-Renkli '  # ' 'Magenta' -AyniSatir
        Write-Renkli $Soru 'White' -AyniSatir
        Write-Renkli (T 'ortak.bos_gecilebilir') 'DarkGray' -AyniSatir
        $c = Read-Guvenli
        if ($null -eq $c) { return $null }
        $c = $c.Trim() -replace '[^\d,\.]', ''
        if (-not $c) { return $null }
        # "1.234,5" / "1,234.5" / "3450" / "3,5" bicimlerini kabul et
        if ($c -match '^\d{1,3}(\.\d{3})+(,\d+)?$') { $c = $c.Replace('.', '').Replace(',', '.') }
        elseif ($c -match '^\d{1,3}(,\d{3})+(\.\d+)?$') { $c = $c.Replace(',', '') }
        else { $c = $c -replace ',', '.' }
        $d = ConvertTo-Sayi $c
        if ($null -ne $d) { return $d }
        Write-Renkli ('    ' + (T 'ortak.sayi_anlasilamadi')) 'DarkYellow'
        if ($deneme -ge 5) { return $null }
    }
}

function Wait-Enter {
    param([string]$Mesaj = '')
    if ($global:TT.Otomatik) { return }
    if (-not $Mesaj) { $Mesaj = T 'ortak.enter_hazir' }
    Write-Renkli ('  » ' + $Mesaj) 'DarkYellow' -AyniSatir
    $null = Read-Guvenli
}

# ---------------------------------------------------------------------
#  Arac bulma / baslatma
# ---------------------------------------------------------------------
function Get-ExeMakine {
    # PE basligindaki makine turu: 0x14c x86, 0x8664 x64, 0xAA64 ARM64. Okunamazsa 0.
    param([string]$Yol)
    $fs = $null
    try {
        $fs = [IO.File]::Open($Yol, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        if ($fs.Length -lt 64) { return 0 }
        $br = New-Object IO.BinaryReader($fs)
        $fs.Position = 0x3C
        $pe = $br.ReadInt32()
        if ($pe -le 0 -or ($pe + 6) -gt $fs.Length) { return 0 }
        $fs.Position = $pe
        if ($br.ReadUInt32() -ne 0x00004550) { return 0 }
        return [int]$br.ReadUInt16()
    } catch {
        return 0
    } finally {
        if ($fs) { try { $fs.Close() } catch { } }
    }
}

function Get-MakinePuani {
    # Bu cihazda calisabilirlik puani: 0 = yerel, 1 = emulasyon, 2 = 32-bit, 3 = bilinmiyor, -1 = calismaz
    param([int]$Makine)
    $m = $global:TT.Mimari
    switch ($Makine) {
        0       { return 3 }
        0x014c  { if ($m -eq 'x86') { return 0 } else { return 2 } }
        0x8664  {
            if ($m -eq 'x64') { return 0 }
            if ($m -eq 'ARM64' -and $global:TT.X64Emulasyon) { return 1 }
            return -1
        }
        { $_ -eq 0xAA64 -or $_ -eq 0xA641 } { if ($m -eq 'ARM64') { return 0 } else { return -1 } }
        default { return -1 }
    }
}

function Get-AracDosyalari {
    # Arac klasorundeki (tam yol) .exe dosyalari; kurulum/kaldirma programlari haric. Oturum boyunca onbellekte.
    param([string]$Dizin)
    if ($global:TT_DosyaOnbellek.ContainsKey($Dizin)) { return $global:TT_DosyaOnbellek[$Dizin] }
    $liste = @()
    try {
        $dizin = $Dizin
        if (Test-Path -LiteralPath $dizin -PathType Container) {
            $liste = @(Get-ChildItem -LiteralPath $dizin -Recurse -File -Filter '*.exe' -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -notmatch '^(unins|uninst|setup|install|vc_?redist|dxsetup)' })
        }
    } catch { $liste = @() }
    $global:TT_DosyaOnbellek[$Dizin] = $liste
    return $liste
}

function Get-AracBilgi {
    # Doner: Anahtar, Ad, Yol, Durum ('hazir' | 'yonetici' | 'yok' | 'uyumsuz' | 'smodu'), Sebep, Adlar
    param([Parameter(Mandatory = $true)][string]$Anahtar)
    $t = $global:TT_AracTanim[$Anahtar]
    $b = [pscustomobject]@{ Anahtar = $Anahtar; Ad = $Anahtar; Yol = $null; Durum = 'yok'; Sebep = ''; Adlar = @() }
    if (-not $t) { $b.Sebep = T 'ortak.arac_tanimsiz' $Anahtar; return $b }
    $b.Ad = $t.Ad
    $b.Adlar = $t.Adlar
    $b.Sebep = T 'ortak.arac_bulunamadi' $t.Klasor
    if (@($global:TT.TestEksik) -contains $t.Folder -or @($global:TT.TestEksik) -contains $Anahtar) { return $b }

    $dosyalar = @(Get-AracDosyalari $t.Dizin)
    if ($dosyalar.Count -eq 0) { return $b }

    $en = $null; $enPuan = 99; $enSira = 99; $uyumsuzVar = $false; $enMakine = 0
    $sira = 0
    foreach ($desen in $t.Patterns) {
        foreach ($f in @($dosyalar | Where-Object { $_.Name -like $desen })) {
            $mk = Get-ExeMakine $f.FullName
            $puan = Get-MakinePuani $mk
            if ($puan -lt 0) { $uyumsuzVar = $true; continue }
            $daha = ($puan -lt $enPuan) -or ($puan -eq $enPuan -and $sira -lt $enSira) -or
                    ($puan -eq $enPuan -and $sira -eq $enSira -and $en -and $f.FullName.Length -lt $en.FullName.Length)
            if (-not $en -or $daha) { $en = $f; $enPuan = $puan; $enSira = $sira; $enMakine = $mk }
        }
        $sira++
    }
    if (-not $en) {
        if ($uyumsuzVar) {
            $b.Durum = 'uyumsuz'
            $b.Sebep = T 'ortak.arac_mimari' $t.Ad $global:TT.Mimari
        }
        return $b
    }
    $b.Yol = $en.FullName
    if ($global:TT.Mimari -eq 'ARM64' -and $t.Surucu -and $enMakine -ne 0xAA64 -and $enMakine -ne 0xA641) {
        $b.Durum = 'uyumsuz'
        $b.Sebep = T 'ortak.arac_arm64' $t.Ad
        return $b
    }
    if ($global:TT.SModu) {
        $b.Durum = 'smodu'
        $b.Sebep = T 'ortak.arac_smodu' $t.Ad
        return $b
    }
    if ($t.Yonetici -and -not $global:TT.Yonetici) {
        $b.Durum = 'yonetici'
        $b.Sebep = T 'ortak.arac_yonetici' $t.Ad
        return $b
    }
    $b.Durum = 'hazir'
    $b.Sebep = ''
    return $b
}

function Find-Tool {
    # Geriye uyumluluk: araclar\<Folder> altinda calistirilabilir en uygun .exe yolu (yoksa $null).
    # Desenler manifestten gelir; $Patterns yalnizca eski cagrilarla uyumluluk icin kabul edilir.
    param([Parameter(Mandatory = $true)][string]$Folder, [string[]]$Patterns = @('*.exe'))
    foreach ($k in @($global:TT_AracTanim.Keys)) {
        if ($global:TT_AracTanim[$k].Folder -eq $Folder) {
            $b = Get-AracBilgi $k
            if ($b.Durum -in 'hazir', 'yonetici') { return $b.Yol }
            return $null
        }
    }
    return $null
}

function Get-AracAdim {
    # Bir adim icin araci hazirlar. Kullanilamiyorsa sonucu kaydeder ve $null dondurur.
    param([Parameter(Mandatory = $true)][string]$Anahtar, [string]$Adim = '')
    $b = Get-AracBilgi $Anahtar
    if (-not $Adim) { $Adim = $b.Ad }
    switch ($b.Durum) {
        'hazir'    { return $b }
        'yonetici' { return $b }
        'uyumsuz'  { Add-Sonuc -Adim $Adim -Durum 'BILGI' -Deger ($b.Sebep + (T 'ortak.adim_atlandi_ek')) }
        default    { Add-Sonuc -Adim $Adim -Durum 'ATLANDI' -Deger ("$Adim – " + $b.Sebep) }
    }
    return $null
}

function Test-AracCalisiyor {
    # Verilen surec adlarindan biri calisiyorsa $true.
    param([string[]]$Adlar)
    foreach ($a in @($Adlar)) {
        if (-not $a) { continue }
        try { if (@(Get-Process -Name $a -ErrorAction SilentlyContinue).Count -gt 0) { return $true } } catch { }
    }
    return $false
}

function Start-Arac {
    # Bir .exe'yi kendi klasorunde baslatir. Basarisizsa veya ~3 sn icinde kapanirsa anlamli hata firlatir.
    param([Parameter(Mandatory = $true)][string]$Yol, [string[]]$Argumanlar = @(), [switch]$Gizli, [string[]]$Adlar = @(), [switch]$KontrolEtme)
    $dosyaAd = [IO.Path]::GetFileName($Yol)
    if (-not (Test-Path -LiteralPath $Yol)) { throw (T 'ortak.arac_dosya_yok' $dosyaAd) }
    if ($global:TT.SModu) { throw (T 'ortak.arac_smodu_baslat') }
    $p = @{ FilePath = $Yol; WorkingDirectory = ([IO.Path]::GetDirectoryName($Yol)); PassThru = $true; ErrorAction = 'Stop' }
    if ($Argumanlar -and $Argumanlar.Count -gt 0) { $p.ArgumentList = @($Argumanlar | ForEach-Object { ConvertTo-KomutArgumani $_ }) }
    if ($Gizli) { $p.WindowStyle = 'Hidden' }
    $islem = $null
    try {
        $islem = Start-Process @p
    } catch {
        $kod = Get-HataKodu $_
        switch ($kod) {
            1223 { throw (T 'ortak.arac_uac') }
            { $_ -in 225, 226 } { throw (T 'ortak.arac_guvenlik') }
            5    { throw (T 'ortak.arac_erisim') }
            { $_ -in 1260, 4551, 4556, 1259 } { throw (T 'ortak.arac_ilke') }
            { $_ -in 193, 216 } { throw (T 'ortak.arac_mimari_acilamadi') }
            2    { throw (T 'ortak.arac_dosya_yok' $dosyaAd) }
        }
        throw (T 'ortak.arac_acilamadi' (Get-KisaHata $_))
    }
    if (-not $islem) { return $null }
    try { $null = $islem.Handle } catch { }   # cikis kodunu okuyabilmek icin
    if (-not $Adlar -or $Adlar.Count -eq 0) { $Adlar = @([IO.Path]::GetFileNameWithoutExtension($Yol)) }
    if ($KontrolEtme) { return $islem }

    # Hemen kapanan surec: guvenlik yazilimi engeli, eksik bilesen veya cokme
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $kapandi = $false
    while ($sw.ElapsedMilliseconds -lt 3000) {
        try { if ($islem.HasExited) { $kapandi = $true; break } } catch { break }
        Start-Sleep -Milliseconds 250
    }
    if ($kapandi) {
        Start-Sleep -Milliseconds 800   # kendini yeniden baslatan araclara (yetki yukseltme vb.) firsat ver
        if (-not (Test-AracCalisiyor -Adlar $Adlar)) {
            $kod = $null
            try { $kod = $islem.ExitCode } catch { }
            $ek = ''
            if ($null -ne $kod -and $kod -ne 0) { $ek = T 'ortak.cikis_kodu' $kod }
            throw ((T 'ortak.arac_kapandi') + $ek)
        }
    }
    return $islem
}

function Wait-AracEnter {
    # Kullanici Enter'a basana kadar bekler; bu sirada arac kapanirsa hemen tarafsizca bildirir.
    # Doner: Kapandi (Enter'dan once kapandi mi), Erken (bekleme basladiktan sonra $ErkenSn icinde kapandi mi)
    param([string]$Mesaj = '', [string[]]$Adlar = @(), [string]$AracAd = '', [int]$ErkenSn = 20)
    $sonuc = [pscustomobject]@{ Kapandi = $false; Erken = $false }
    if ($global:TT.Otomatik) { return $sonuc }
    if (-not $Mesaj) { $Mesaj = T 'ortak.enter_hazir' }
    if (-not $AracAd) { $AracAd = T 'ortak.arac_varsayilan' }
    Write-Renkli ('  » ' + $Mesaj) 'DarkYellow' -AyniSatir
    $tusDestek = $false
    try { $null = [Console]::KeyAvailable; $tusDestek = $true } catch { }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    if ($tusDestek -and $Adlar.Count -gt 0) {
        $sonKontrol = -2000
        while ($true) {
            $tus = $false
            try { $tus = [Console]::KeyAvailable } catch { break }
            if ($tus) { break }
            if (-not $sonuc.Kapandi -and ($sw.ElapsedMilliseconds - $sonKontrol) -ge 1500) {
                $sonKontrol = $sw.ElapsedMilliseconds
                if (-not (Test-AracCalisiyor -Adlar $Adlar)) {
                    $sonuc.Kapandi = $true
                    $sonuc.Erken = ($sw.Elapsed.TotalSeconds -le $ErkenSn)
                    Write-Host ''
                    if ($sonuc.Erken) {
                        Write-Rozet 'BILGI' (T 'ortak.arac_erken_kapandi' $AracAd)
                        Write-Not (T 'ortak.arac_erken_not')
                    } else {
                        Write-Rozet 'BILGI' (T 'ortak.arac_kapandi_bilgi' $AracAd)
                        Write-Not (T 'ortak.devam_enter')
                    }
                    Write-Renkli '  » ' 'DarkYellow' -AyniSatir
                }
            }
            Start-Sleep -Milliseconds 200
        }
    }
    $null = Read-Guvenli
    if (-not $sonuc.Kapandi -and $Adlar.Count -gt 0 -and -not (Test-AracCalisiyor -Adlar $Adlar)) {
        $sonuc.Kapandi = $true
        $sonuc.Erken = ($sw.Elapsed.TotalSeconds -le $ErkenSn)
    }
    return $sonuc
}

function Open-Sayfa {
    # Bir HTML dosyasini (veya URL'yi) varsayilan tarayicida acar.
    param([Parameter(Mandatory = $true)][string]$Yol)
    if ($Yol -notmatch '^(https?|microsoft\.[a-z\.]+|ms-[a-z\-]+):' -and -not (Test-Path -LiteralPath $Yol)) {
        throw (T 'ortak.sayfa_bulunamadi' (Split-Path -Leaf $Yol))
    }
    try {
        Start-Process -FilePath $Yol -ErrorAction Stop | Out-Null
    } catch {
        try { Invoke-Item -LiteralPath $Yol -ErrorAction Stop } catch { throw (T 'ortak.sayfa_acilamadi' (Get-KisaHata $_)) }
    }
}

function Get-SModu {
    try {
        $k = 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy'
        if (Test-Path -LiteralPath $k) {
            $v = (Get-ItemProperty -LiteralPath $k -ErrorAction Stop).SkuPolicyRequired
            if ($v -eq 1) { return $true }
        }
    } catch { }
    return $false
}
