# =====================================================================
#  araclari_indir.ps1  -  Ucuncu taraf araclari resmi kaynaklarindan indirir
#
#  Arac listesi: _sistem\araclar.psd1 (tek kaynak). Yalnizca oradaki Url
#  adresleri kullanilir; indirilen hicbir dosya calistirilmaz.
#  Akis (her arac icin): zaten varsa atla -> %TEMP% altinda ayri klasore indir
#  -> dosya imzasini (PK / Rar! / MZ) ve varsa SHA-256 degerini dogrula ->
#  ac -> tek ust klasoru duzlestir -> program dosyasi var mi bak -> ancak
#  ondan sonra hedef klasore kopyala -> Unblock-File. Herhangi bir hatada
#  hedefe dokunulmaz; resmi sayfa ve hedef klasor gosterilir, siradakine gecilir.
#
#  Kullanim:
#    powershell -NoProfile -ExecutionPolicy Bypass -File araclari_indir.ps1 [-Dil tr|en]
#               [-Kok <kok klasor>] [-Sadece HWiNFO,OCCT] [-Zorla]
#  Cikis kodu: 0 = hata yok (elle indirilecek araclar hata sayilmaz), 1 = en az bir hata.
#
#  Gelistirici icin gizli parametreler:
#    -ManifestYolu <psd1>  : farkli bir arac listesi kullan (hata yolu testi)
#    -ReadmeUret           : araclar\README.md dosyasini arac listesinden yeniden uret
#
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
# =====================================================================
param(
    [ValidateSet('tr', 'en')][string]$Dil = 'tr',
    [string]$Kok = '',
    [string[]]$Sadece = @(),
    [switch]$Zorla,
    [string]$ManifestYolu = '',
    [switch]$ReadmeUret
)

Set-StrictMode -Off
$ProgressPreference = 'SilentlyContinue'

$script:SistemDizini = $PSScriptRoot
if (-not $script:SistemDizini) { $script:SistemDizini = Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $Kok) { $Kok = Split-Path -Parent $script:SistemDizini }
if (-not $ManifestYolu) { $ManifestYolu = Join-Path $script:SistemDizini 'araclar.psd1' }

$script:MenudenMi = ($null -ne $global:TT)
$script:OncekiDil = $global:TT_Dil
# Istemci kimligi: Invoke-WebRequest'in varsayilani ile ayni bicim (tarayici taklidi yapilmaz)
$script:UA = 'Mozilla/5.0 (Windows NT; Windows NT {0}.{1}; en-US) WindowsPowerShell/{2}' -f [Environment]::OSVersion.Version.Major, [Environment]::OSVersion.Version.Minor, $PSVersionTable.PSVersion
$script:ZamanAsimiMs = 120000

# ---------------------------------------------------------------------
#  Ortak yardimcilar (ortak.ps1). Yuklenemezse asgari yedekler tanimlanir.
# ---------------------------------------------------------------------
try { . (Join-Path $script:SistemDizini 'moduller\ortak.ps1') } catch { }

if (-not (Get-Command -Name 'Write-Renkli' -CommandType Function -ErrorAction SilentlyContinue)) {
    function Write-Renkli {
        param([string]$Metin = '', [string]$Renk = 'Gray', [switch]$AyniSatir, [string]$Arka = '')
        try { Write-Host $Metin -ForegroundColor $Renk -NoNewline:$AyniSatir } catch { Write-Host $Metin -NoNewline:$AyniSatir }
    }
}
if (-not (Get-Command -Name 'Write-Bolum' -CommandType Function -ErrorAction SilentlyContinue)) {
    function Write-Bolum {
        param([string]$Baslik, [string]$Renk = 'Magenta')
        Write-Host ''
        Write-Renkli ('  > ' + $Baslik) $Renk
        Write-Renkli ('  ' + ('-' * 66)) 'DarkGray'
    }
}
if (-not (Get-Command -Name 'Initialize-Dil' -CommandType Function -ErrorAction SilentlyContinue) -or
    -not (Get-Command -Name 'T' -CommandType Function -ErrorAction SilentlyContinue)) {
    function Initialize-Dil {
        param([string]$Dil = 'tr')
        $global:TT_Dil = $Dil
        $global:TT_Metin = @{}
        $global:TT_MetinYedek = @{}
        foreach ($kod in (@('tr', $Dil) | Select-Object -Unique)) {
            $yol = Join-Path (Join-Path $script:SistemDizini 'dil') "indir.$kod.psd1"
            try { $h = Import-PowerShellDataFile -LiteralPath $yol -ErrorAction Stop } catch { continue }
            foreach ($k in $h.Keys) {
                if ($kod -eq 'tr') { $global:TT_MetinYedek[$k] = $h[$k] }
                if ($kod -eq $Dil) { $global:TT_Metin[$k] = $h[$k] }
            }
        }
        $global:TT_Kultur = [Globalization.CultureInfo]::InvariantCulture
    }
    function T {
        param([Parameter(Mandatory = $true, Position = 0)][string]$Anahtar, [Parameter(ValueFromRemainingArguments = $true)][object[]]$Arg)
        $s = $global:TT_Metin[$Anahtar]
        if ($null -eq $s) { $s = $global:TT_MetinYedek[$Anahtar] }
        if ($null -eq $s) { return $Anahtar }
        if ($Arg -and $Arg.Count -gt 0) { try { return [string]::Format($s, $Arg) } catch { return $s } }
        return $s
    }
}

# ---------------------------------------------------------------------
#  Yardimcilar
# ---------------------------------------------------------------------
function Get-IcHata {
    # .NET istisnalarini (MethodInvocationException vb.) acip kullaniciya gosterilecek metni dondurur.
    param($Hata)
    $e = $Hata
    if ($e -is [System.Management.Automation.ErrorRecord]) { $e = $e.Exception }
    # Kendi mesajimiza ya da WebException'a ulasana kadar ic istisnalara in
    $i = $e
    while ($i) {
        if ($i.Data -and $i.Data.Contains('TT_Mesaj')) { return [string]$i.Data['TT_Mesaj'] }
        if ($i -is [System.Net.WebException]) { $e = $i; break }
        $i = $i.InnerException
    }
    if ($e -is [System.Management.Automation.MethodInvocationException] -and $e.InnerException) { $e = $e.InnerException }
    if ($e -is [System.Net.WebException]) {
        if ($e.Status -eq [System.Net.WebExceptionStatus]::Timeout) { return (T 'indir.hataZaman') }
        if ($e.Response) {
            try {
                $kod = [int]$e.Response.StatusCode
                return (T 'indir.hataHttp' ("HTTP $kod " + $e.Response.StatusDescription))
            } catch { }
        }
    }
    if ($e.InnerException -and $e.InnerException -is [System.Net.WebException]) { return (Get-IcHata $e.InnerException) }
    return [string]$e.Message
}

function Stop-Hata {
    # Yerellestirilmis mesajla istisna firlatir (arac dongusunde yakalanir).
    param([string]$Mesaj)
    $ex = New-Object System.InvalidOperationException($Mesaj)
    $ex.Data['TT_Mesaj'] = $Mesaj
    throw $ex
}

function Format-MB {
    param([double]$Bayt)
    $k = $global:TT_Kultur
    if (-not $k) { $k = [Globalization.CultureInfo]::InvariantCulture }
    return ($Bayt / 1MB).ToString('N1', $k)
}

function Test-AracVar {
    # Klasorde (alt klasorler dahil) Patterns ile eslesen bir .exe var mi?
    param([string]$Dizin, [string[]]$Desenler)
    if (-not (Test-Path -LiteralPath $Dizin -PathType Container)) { return $null }
    foreach ($d in $Desenler) {
        $f = @(Get-ChildItem -LiteralPath $Dizin -Filter $d -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1)
        if ($f.Count -gt 0) { return $f[0] }
    }
    return $null
}

function Get-DosyaImzasi {
    param([string]$Yol)
    $fs = $null
    try {
        $fs = [IO.File]::OpenRead($Yol)
        $b = New-Object byte[] 8
        $n = $fs.Read($b, 0, 8)
        if ($n -lt 8) { return ,($b[0..([Math]::Max(0, $n - 1))]) }
        return ,$b
    } finally { if ($fs) { $fs.Dispose() } }
}

function Test-ArsivImzasi {
    # Arsiv turu ile dosyanin ilk baytlarini karsilastirir; HTML sayfa donmusse ayri mesaj verir.
    param([string]$Yol, [string]$Tur)
    $b = Get-DosyaImzasi $Yol
    $ok = $false
    switch ($Tur) {
        'zip' { $ok = ($b.Count -ge 4 -and $b[0] -eq 0x50 -and $b[1] -eq 0x4B -and $b[2] -eq 0x03 -and $b[3] -eq 0x04) }
        'rar' { $ok = ($b.Count -ge 4 -and $b[0] -eq 0x52 -and $b[1] -eq 0x61 -and $b[2] -eq 0x72 -and $b[3] -eq 0x21) }
        'exe' { $ok = ($b.Count -ge 2 -and $b[0] -eq 0x4D -and $b[1] -eq 0x5A) }
        default { Stop-Hata (T 'indir.hataArsivTuru' $Tur) }
    }
    if ($ok) { return }
    $bas = ''
    try {
        $fs = [IO.File]::OpenRead($Yol)
        try {
            $tampon = New-Object byte[] 512
            $n = $fs.Read($tampon, 0, 512)
            $bas = [Text.Encoding]::ASCII.GetString($tampon, 0, $n)
        } finally { $fs.Dispose() }
    } catch { }
    if ($bas -match '(?i)<!doctype\s+html|<html|<head|<body|<meta|<script') { Stop-Hata (T 'indir.hataHtml') }
    Stop-Hata (T 'indir.hataBicim' $Tur.ToUpperInvariant())
}

function Save-UrlDosya {
    # Yonlendirmeleri izleyerek indirir; ilerlemeyi tek satirda gosterir.
    param([string]$Url, [string]$Hedef)
    $istek = [System.Net.HttpWebRequest][System.Net.WebRequest]::Create($Url)
    $istek.UserAgent = $script:UA
    $istek.Accept = '*/*'
    $istek.AllowAutoRedirect = $true
    $istek.MaximumAutomaticRedirections = 20
    $istek.Timeout = $script:ZamanAsimiMs
    $istek.ReadWriteTimeout = $script:ZamanAsimiMs
    $istek.CookieContainer = New-Object System.Net.CookieContainer
    $istek.KeepAlive = $false

    $yanit = $null; $akis = $null; $dosya = $null
    $alinan = [long]0
    $toplam = [long]-1
    $konsol = $true
    try { $konsol = -not [Console]::IsOutputRedirected } catch { $konsol = $true }
    try {
        $yanit = $istek.GetResponse()
        $toplam = [long]$yanit.ContentLength
        $akis = $yanit.GetResponseStream()
        $dosya = New-Object System.IO.FileStream($Hedef, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None)
        $tampon = New-Object byte[] 262144
        $saat = [Diagnostics.Stopwatch]::StartNew()
        $sonGosterim = -1000
        while (($n = $akis.Read($tampon, 0, $tampon.Length)) -gt 0) {
            $dosya.Write($tampon, 0, $n)
            $alinan += $n
            if ($konsol -and ($saat.ElapsedMilliseconds - $sonGosterim) -ge 250) {
                $sonGosterim = $saat.ElapsedMilliseconds
                if ($toplam -gt 0) {
                    $yuzde = [int](($alinan * 100) / $toplam)
                    $m = T 'indir.ilerleme' (Format-MB $alinan) (Format-MB $toplam) $yuzde
                } else {
                    $m = T 'indir.ilerlemeBoyutsuz' (Format-MB $alinan)
                }
                Write-Renkli ("`r      " + $m.PadRight(40)) 'DarkGray' -AyniSatir
            }
        }
        if ($konsol) { Write-Renkli ("`r" + (' ' * 50) + "`r") 'DarkGray' -AyniSatir }
    } finally {
        if ($dosya) { $dosya.Dispose() }
        if ($akis) { $akis.Dispose() }
        if ($yanit) { $yanit.Close() }
    }
    if ($alinan -le 0) { Stop-Hata (T 'indir.hataBos') }
    if ($toplam -gt 0 -and $alinan -ne $toplam) { Stop-Hata (T 'indir.hataEksik' $alinan $toplam) }
    return $alinan
}

function Expand-Arsiv {
    param([string]$Arsiv, [string]$Hedef, [string]$Tur)
    [void][IO.Directory]::CreateDirectory($Hedef)
    switch ($Tur) {
        'zip' {
            $acildi = $false
            try {
                Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
                [IO.Compression.ZipFile]::ExtractToDirectory($Arsiv, $Hedef)
                $acildi = $true
            } catch {
                # Yarim kalmis olabilir: temizleyip Expand-Archive ile yeniden dene
                Get-ChildItem -LiteralPath $Hedef -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
            }
            if (-not $acildi) { Expand-Archive -LiteralPath $Arsiv -DestinationPath $Hedef -Force -ErrorAction Stop }
        }
        'rar' {
            $tar = Join-Path $env:SystemRoot 'System32\tar.exe'
            if (-not (Test-Path -LiteralPath $tar)) { Stop-Hata (T 'indir.hataTarYok') }
            $null = & $tar -xf $Arsiv -C $Hedef 2>&1
            if ($LASTEXITCODE -ne 0) { Stop-Hata (T 'indir.hataTar' $LASTEXITCODE) }
        }
        default { Stop-Hata (T 'indir.hataArsivTuru' $Tur) }
    }
}

function Get-DuzKlasor {
    # Arsiv tek bir ust klasor iceriyorsa (ic ice de olabilir) o klasoru dondurur.
    param([string]$Dizin)
    $k = $Dizin
    for ($i = 0; $i -lt 5; $i++) {
        $ic = @(Get-ChildItem -LiteralPath $k -Force -ErrorAction SilentlyContinue)
        if ($ic.Count -eq 1 -and $ic[0].PSIsContainer) { $k = $ic[0].FullName } else { break }
    }
    return $k
}

function Copy-Agac {
    # Kaynak klasorun icerigini hedefe kopyalar (ayni adli dosyalarin uzerine yazar, digerlerine dokunmaz).
    param([string]$Kaynak, [string]$Hedef)
    [void][IO.Directory]::CreateDirectory($Hedef)
    $kaynakTam = [IO.Path]::GetFullPath($Kaynak).TrimEnd('\')
    foreach ($f in @(Get-ChildItem -LiteralPath $kaynakTam -Recurse -File -Force -ErrorAction Stop)) {
        $goreli = $f.FullName.Substring($kaynakTam.Length).TrimStart('\')
        $hedefDosya = Join-Path $Hedef $goreli
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($hedefDosya))
        if ([IO.File]::Exists($hedefDosya)) {
            try { [IO.File]::SetAttributes($hedefDosya, [IO.FileAttributes]::Normal) } catch { }
        }
        [IO.File]::Copy($f.FullName, $hedefDosya, $true)
    }
}

function Write-ElleTalimat {
    param($Arac, [string]$HedefDizin)
    Write-Renkli ('      ' + (T 'indir.elleBaslik')) 'Yellow'
    Write-Renkli ('        ' + (T 'indir.elleSayfa' $Arac.Sayfa)) 'White'
    Write-Renkli ('        ' + (T 'indir.elleKlasor' $HedefDizin)) 'White'
    Write-Renkli ('        ' + (T 'indir.elleNot')) 'DarkGray'
}

function Invoke-AracIndir {
    # Tek bir araci indirir. Doner: 'tamam' | 'mevcut' | 'elle' | 'hata'. Asla istisna firlatmaz.
    param($Arac, [string]$KokDizin, [switch]$Zorla)
    $hedef = Join-Path $KokDizin $Arac.Klasor
    $desenler = @($Arac.Patterns)

    $var = Test-AracVar $hedef $desenler
    if ($var -and -not $Zorla) {
        Write-Renkli ('      ' + (T 'indir.zatenVar' $var.FullName.Substring($KokDizin.TrimEnd('\').Length).TrimStart('\'))) 'Green'
        return 'mevcut'
    }
    if ($var) { Write-Renkli ('      ' + (T 'indir.zorla')) 'DarkGray' }

    if (-not [string]$Arac.Url) {
        Write-Renkli ('      ' + (T 'indir.elle')) 'Yellow'
        Write-ElleTalimat $Arac $hedef
        return 'elle'
    }

    $gecici = Join-Path ([IO.Path]::GetTempPath()) ('tt_indir_' + ($Arac.Anahtar -replace '[^A-Za-z0-9_-]', '') + '_' + [guid]::NewGuid().ToString('N').Substring(0, 12))
    try {
        $ErrorActionPreference = 'Stop'
        [void][IO.Directory]::CreateDirectory($gecici)
        $tur = ([string]$Arac.Arsiv).ToLowerInvariant()
        $ad = 'indirilen.' + $tur
        $indirilen = Join-Path $gecici $ad

        Write-Renkli ('      ' + (T 'indir.indiriliyor' $Arac.Url)) 'Cyan'
        $bayt = Save-UrlDosya -Url $Arac.Url -Hedef $indirilen
        Write-Renkli ('      ' + (T 'indir.indirildi' (Format-MB $bayt))) 'DarkGray'

        Test-ArsivImzasi $indirilen $tur
        if ([string]$Arac.Sha256) {
            $h = (Get-FileHash -LiteralPath $indirilen -Algorithm SHA256).Hash
            if ($h -ne ([string]$Arac.Sha256).ToUpperInvariant()) { Stop-Hata (T 'indir.hataHash') }
        }

        $acik = Join-Path $gecici 'acik'
        if ($tur -eq 'exe') {
            [void][IO.Directory]::CreateDirectory($acik)
            $dosyaAdi = [string]$Arac.DosyaAdi
            if (-not $dosyaAdi) { $dosyaAdi = ($desenler | Where-Object { $_ -notmatch '[\*\?]' } | Select-Object -First 1) }
            if (-not $dosyaAdi) { $dosyaAdi = [IO.Path]::GetFileName(([Uri]$Arac.Url).AbsolutePath) }
            Copy-Item -LiteralPath $indirilen -Destination (Join-Path $acik $dosyaAdi) -Force
        } else {
            Write-Renkli ('      ' + (T 'indir.cikariliyor')) 'DarkGray'
            Expand-Arsiv -Arsiv $indirilen -Hedef $acik -Tur $tur
        }

        $kaynak = Get-DuzKlasor $acik
        $bulundu = $false
        foreach ($d in $desenler) {
            if (@(Get-ChildItem -LiteralPath $kaynak -Filter $d -File -ErrorAction SilentlyContinue).Count -gt 0) { $bulundu = $true; break }
        }
        if (-not $bulundu) { Stop-Hata (T 'indir.hataExeYok' ($desenler -join ', ')) }

        Write-Renkli ('      ' + (T 'indir.yerlestiriliyor')) 'DarkGray'
        try { Copy-Agac -Kaynak $kaynak -Hedef $hedef } catch { Stop-Hata (T 'indir.hataYerlestir' (Get-IcHata $_)) }
        try { Get-ChildItem -LiteralPath $hedef -Recurse -File -Force -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch { }

        $son = Test-AracVar $hedef $desenler
        if (-not $son) { Stop-Hata (T 'indir.hataExeYok' ($desenler -join ', ')) }
        Write-Renkli ('      ' + (T 'indir.tamam' $son.FullName.Substring($KokDizin.TrimEnd('\').Length).TrimStart('\'))) 'Green'
        return 'tamam'
    } catch {
        Write-Renkli ('      ' + (T 'indir.hata' (Get-IcHata $_))) 'Red'
        Write-ElleTalimat $Arac $hedef
        return 'hata'
    } finally {
        try { if (Test-Path -LiteralPath $gecici) { Remove-Item -LiteralPath $gecici -Recurse -Force -ErrorAction SilentlyContinue } } catch { }
    }
}

function Write-AraclarReadme {
    # araclar\README.md dosyasini arac listesinden uretir (gelistirici: -ReadmeUret).
    param([object[]]$Araclar, [string]$Yol)
    $s = New-Object System.Collections.Generic.List[string]
    $s.Add('# araclar/')
    $s.Add('')
    $s.Add('**TR** - Bu klasör test setinin kullandığı üçüncü taraf araçları içerir. Araçların program dosyaları depoya eklenmez; resmî sayfalarından indirilir.')
    $s.Add('')
    $s.Add('- Otomatik: ana menüdeki araç indirme seçeneği ya da `powershell -NoProfile -ExecutionPolicy Bypass -File _sistem\araclari_indir.ps1` (`-Sadece HWiNFO,OCCT`, `-Zorla`, `-Dil en`).')
    $s.Add('- Elle: aracı aşağıdaki resmî sayfadan indirin ve tablodaki klasöre açın; program dosyası (ör. `HWiNFO64.exe`) doğrudan klasörün içinde olmalı.')
    $s.Add('')
    $s.Add('**EN** - This folder holds the third-party tools used by the test kit. Their binaries are not committed to the repository; download them from the official pages.')
    $s.Add('')
    $s.Add('- Automatic: the tool download option in the main menu, or `powershell -NoProfile -ExecutionPolicy Bypass -File _sistem\araclari_indir.ps1` (`-Sadece HWiNFO,OCCT`, `-Zorla`, `-Dil en`).')
    $s.Add('- Manual: download the tool from the official page below and extract it into the folder shown; the program file (e.g. `HWiNFO64.exe`) must be directly inside that folder.')
    $s.Add('')
    $s.Add('| Araç / Tool | Klasör / Folder | Program dosyası / Program file | Resmî sayfa / Official page | Otomatik / Automatic |')
    $s.Add('|---|---|---|---|---|')
    foreach ($a in $Araclar) {
        $klasor = ([string]$a.Klasor) -replace '\\', '/'
        $exe = (@($a.Patterns) | Where-Object { $_ -notmatch '[\*\?]' } | Select-Object -First 3) -join ', '
        if (-not $exe) { $exe = @($a.Patterns)[0] }
        $oto = 'evet / yes'
        if (-not [string]$a.Url) { $oto = 'hayır, elle / no, manual' }
        elseif ($a.EngelOlabilir) { $oto = 'denenir; site engelleyebilir, gerekirse elle / tried; site may block it, then manual' }
        $s.Add(('| {0} | `{1}/` | `{2}` | <{3}> | {4} |' -f $a.Ad, $klasor, $exe, $a.Sayfa, $oto))
    }
    $s.Add('')
    $s.Add('MemTest86 `satin_aldiktan_sonra/MemTest86/` klasörüne iner (satın aldıktan sonra yapılacak uzun bellek testi). / MemTest86 goes to `satin_aldiktan_sonra/MemTest86/` (long memory test to run after purchase).')
    $s.Add('')
    $s.Add('Doğrudan bağlantılar sürüme bağlıdır; üretici yeni sürüm yayımlayınca otomatik indirme başarısız olabilir. Bu durumda resmî sayfadan elle indirin. / Direct links are version-specific; when a vendor publishes a new version the automatic download may fail. Download manually from the official page in that case.')
    $s.Add('')
    $s.Add('Liste kaynağı / Source of this list: `_sistem/araclar.psd1`.')
    $metin = ($s -join "`r`n") + "`r`n"
    [IO.File]::WriteAllText($Yol, $metin, (New-Object System.Text.UTF8Encoding($false)))
}

# ---------------------------------------------------------------------
#  Ana akis
# ---------------------------------------------------------------------
function Invoke-Ana {
    # Doner: cikis kodu (0 = hata yok, 1 = en az bir hata). Ekrana yalnizca Write-Host ile yazar.
    Initialize-Dil $Dil

    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor ([Net.SecurityProtocolType]12288) } catch { }   # TLS 1.3 (varsa)

    $kokTam = [IO.Path]::GetFullPath($Kok).TrimEnd('\')

    $araclar = @()
    try { $araclar = @((Import-PowerShellDataFile -LiteralPath $ManifestYolu -ErrorAction Stop).Araclar) } catch { $araclar = @() }

    if ($ReadmeUret) {
        if ($araclar.Count -eq 0) { return 1 }
        Write-AraclarReadme -Araclar $araclar -Yol (Join-Path (Join-Path $kokTam 'araclar') 'README.md')
        return 0
    }

    Write-Bolum (T 'indir.baslik') 'Cyan'
    Write-Renkli ('  ' + (T 'indir.aciklama')) 'DarkGray'
    Write-Renkli ('  ' + (T 'indir.hedefKok' $kokTam)) 'DarkGray'

    if ($araclar.Count -eq 0) {
        Write-Renkli ('  ' + (T 'indir.manifestYok' $ManifestYolu)) 'Red'
        return 1
    }

    $secim = @($Sadece | ForEach-Object { ([string]$_).Split(',') } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($secim.Count -gt 0) {
        foreach ($s in $secim) {
            if (-not ($araclar | Where-Object { $_.Anahtar -eq $s })) { Write-Renkli ('  ' + (T 'indir.bilinmeyen' $s)) 'Yellow' }
        }
        $araclar = @($araclar | Where-Object { $secim -contains $_.Anahtar })
    }

    $sonuclar = New-Object System.Collections.ArrayList
    $i = 0
    foreach ($a in $araclar) {
        $i++
        Write-Host ''
        Write-Renkli ('  ' + (T 'indir.aracBaslik' $a.Ad $i $araclar.Count)) 'White'
        $durum = 'hata'
        try { $durum = [string](@(Invoke-AracIndir -Arac $a -KokDizin $kokTam -Zorla:$Zorla) | Select-Object -Last 1) } catch {
            Write-Renkli ('      ' + (T 'indir.hata' (Get-IcHata $_))) 'Red'
            $durum = 'hata'
        }
        [void]$sonuclar.Add([pscustomobject]@{ Ad = [string]$a.Ad; Durum = $durum })
    }

    # Ozet tablosu
    Write-Bolum (T 'indir.ozet') 'Cyan'
    $genislik = 18
    foreach ($r in $sonuclar) { if ($r.Ad.Length + 2 -gt $genislik) { $genislik = $r.Ad.Length + 2 } }
    Write-Renkli ('    ' + (T 'indir.sutunArac').PadRight($genislik) + (T 'indir.sutunDurum')) 'DarkGray'
    $hataVar = $false; $elleVar = $false
    foreach ($r in $sonuclar) {
        switch ($r.Durum) {
            'tamam'  { $m = T 'indir.durumTamam';  $renk = 'Green' }
            'mevcut' { $m = T 'indir.durumMevcut'; $renk = 'Green' }
            'elle'   { $m = T 'indir.durumElle';   $renk = 'Yellow'; $elleVar = $true }
            default  { $m = T 'indir.durumHata';   $renk = 'Red';    $hataVar = $true }
        }
        Write-Renkli ('    ' + $r.Ad.PadRight($genislik)) 'White' -AyniSatir
        Write-Renkli $m $renk
    }
    Write-Host ''
    if ($hataVar) { Write-Renkli ('  ' + (T 'indir.sonucHata')) 'Red' }
    elseif ($elleVar) { Write-Renkli ('  ' + (T 'indir.sonucElle')) 'Yellow' }
    else { Write-Renkli ('  ' + (T 'indir.sonucTamam')) 'Green' }

    if ($hataVar) { return 1 }
    return 0
}

$cikisKodu = 1
$beklet = $false
try {
    if (-not $script:MenudenMi) {
        # Tek basina calistirildi: konsolu hazirla; Explorer'dan acildiysa sonda pencereyi beklet.
        try { if (Get-Command -Name 'Initialize-Konsol' -CommandType Function -ErrorAction SilentlyContinue) { Initialize-Konsol } } catch { }
        try {
            $ebeveyn = (Get-CimInstance -ClassName Win32_Process -Filter "ProcessId=$PID" -ErrorAction Stop).ParentProcessId
            $ebeveynAd = (Get-Process -Id $ebeveyn -ErrorAction Stop).ProcessName
            if ($ebeveynAd -eq 'explorer' -and -not [Console]::IsInputRedirected) { $beklet = $true }
        } catch { }
    }
    $cikisKodu = [int](@(Invoke-Ana) | Select-Object -Last 1)
} catch {
    try { Write-Renkli ('  ' + (T 'indir.hata' (Get-IcHata $_))) 'Red' } catch { try { Write-Host ([string]$_) } catch { } }
    $cikisKodu = 1
} finally {
    # Menuden ayni surecte cagrildiysa menunun dil ayarini geri yukle
    if ($script:MenudenMi -and $script:OncekiDil -and $script:OncekiDil -ne $Dil) {
        try { Initialize-Dil $script:OncekiDil } catch { }
    }
    if ($beklet) {
        try { Write-Host ''; Write-Renkli ('  ' + (T 'indir.kapat')) 'DarkGray' -AyniSatir; [void](Read-Host) } catch { }
    }
}
exit $cikisKodu
