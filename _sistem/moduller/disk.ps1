# =====================================================================
#  disk.ps1  -  Disk sagligi (CrystalDiskInfo /CopyExit + Windows yedegi)
#  Windows yedegi dilden bagimsizdir: MSFT_PhysicalDisk sayisal alanlari
#  (BusType / MediaType / HealthStatus). Aracin calistigi USB bellek ve
#  cikarilabilir ortamlar degerlendirmeye alinmaz.
# =====================================================================

function Get-CdiBloklari {
    # DiskInfo.txt metnini disk bloklarina boler.
    param([string]$Metin)
    $satirlar = $Metin -split "`r?`n"
    $bloklar = @()
    $aktif = $null
    for ($i = 0; $i -lt $satirlar.Count; $i++) {
        $s = $satirlar[$i]
        $onceki = ''
        if ($i -gt 0) { $onceki = $satirlar[$i - 1] }
        if ($s -match '^\s*\((\d+)\)\s+(.+?)\s*$' -and $onceki -match '^-{10,}\s*$') {
            if ($aktif) { $bloklar += ,$aktif }
            $aktif = @{ No = $Matches[1]; Baslik = $Matches[2]; Satirlar = (New-Object System.Collections.ArrayList) }
            continue
        }
        if ($aktif) { [void]$aktif.Satirlar.Add($s) }
    }
    if ($aktif) { $bloklar += ,$aktif }
    return ,$bloklar
}

function ConvertFrom-CdiBlok {
    param($Blok)
    $d = @{
        Model = $Blok.Baslik; Saglik = ''; SaglikYuzde = $null; Sicaklik = ''; CalismaSaati = ''
        AcilmaSayisi = ''; Yazilan = ''; Arayuz = ''; Donus = ''; Surucu = ''; Boyut = ''
        Realloc = $null; Pending = $null; Uncorr = $null; KullanimYuzde = $null; MedyaHata = $null; KritikUyari = $null
    }
    foreach ($s in $Blok.Satirlar) {
        if ($s -cmatch '^\s*([A-Za-z][A-Za-z \.\-/]*?)\s+:\s*(.*?)\s*$') {
            $k = $Matches[1].Trim(); $v = $Matches[2].Trim()
            switch ($k) {
                'Model'          { $d.Model = $v }
                'Health Status'  { $d.Saglik = $v }
                'Temperature'    { $d.Sicaklik = $v }
                'Power On Hours' { $d.CalismaSaati = $v }
                'Power On Count' { $d.AcilmaSayisi = $v }
                'Host Writes'    { $d.Yazilan = $v }
                'Interface'      { $d.Arayuz = $v }
                'Rotation Rate'  { $d.Donus = $v }
                'Drive Letter'   { $d.Surucu = $v }
                'Disk Size'      { $d.Boyut = $v }
            }
            continue
        }
        # S.M.A.R.T. satirlari: "05 100 100 _10 000000000000 Reallocated Sectors Count"
        #                  NVMe: "05 000000000003 Percentage Used"
        if ($s -cmatch '^\s*([0-9A-F]{2})\s+(?:\S+\s+\S+\s+\S+\s+)?([0-9A-F]{12})\s+(.+?)\s*$') {
            $ham = $Matches[2]; $ad = $Matches[3]
            $deger = $null
            try { $deger = [Convert]::ToInt64($ham, 16) } catch { }
            if ($ad -match 'Reallocated Sectors Count') { $d.Realloc = $deger }
            elseif ($ad -match 'Current Pending Sector') { $d.Pending = $deger }
            elseif ($ad -match 'Uncorrectable Sector') { $d.Uncorr = $deger }
            elseif ($ad -match '^Percentage Used') { $d.KullanimYuzde = $deger }
            elseif ($ad -match 'Media and Data Integrity Errors') { $d.MedyaHata = $deger }
            elseif ($ad -match '^Critical Warning') { $d.KritikUyari = $deger }
        }
    }
    if ($d.Saglik -match '\((\d+)\s*%\)') { $d.SaglikYuzde = [int]$Matches[1] }
    return $d
}

function Read-MetinDosyasi {
    # BOM varsa ona gore, yoksa once kati UTF-8, olmazsa sistem ANSI kod sayfasiyla okur.
    param([string]$Yol)
    $b = [IO.File]::ReadAllBytes($Yol)
    if ($b.Length -ge 2 -and (($b[0] -eq 0xFF -and $b[1] -eq 0xFE) -or ($b[0] -eq 0xFE -and $b[1] -eq 0xFF) -or ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF))) {
        $sr = New-Object IO.StreamReader($Yol, $true)
        try { return $sr.ReadToEnd() } finally { $sr.Close() }
    }
    try {
        $kati = New-Object Text.UTF8Encoding($false, $true)
        return $kati.GetString($b)
    } catch {
        return [Text.Encoding]::Default.GetString($b)
    }
}

function Set-CdiDili {
    # CrystalDiskInfo'nun cikti dilini gecici olarak Ingilizce yapar (ayristirma icin).
    # Onceki ini icerigini dondurur (geri yukleme icin); ini yoksa $null.
    param([string]$Dizin)
    $ini = Join-Path $Dizin 'DiskInfo.ini'
    $yedek = $null
    try {
        if (Test-Path -LiteralPath $ini) {
            $sr = New-Object IO.StreamReader($ini, [Text.Encoding]::Default, $true)
            try { $icerik = $sr.ReadToEnd(); $kod = $sr.CurrentEncoding } finally { $sr.Close() }
            $yedek = @{ Icerik = $icerik; Kod = $kod; Varmis = $true }
            if ($icerik -match '(?m)^\s*Language\s*=') {
                $yeni = [regex]::Replace($icerik, '(?m)^(\s*Language\s*=).*$', '$1"English"')
            } elseif ($icerik -match '(?m)^\s*\[Setting\]') {
                $yeni = [regex]::Replace($icerik, '(?m)^(\s*\[Setting\]\s*)$', "`$1`r`nLanguage=`"English`"")
            } else {
                $yeni = "[Setting]`r`nLanguage=`"English`"`r`n" + $icerik
            }
            [IO.File]::WriteAllText($ini, $yeni, $kod)
        } else {
            $yedek = @{ Varmis = $false }
            [IO.File]::WriteAllText($ini, "[Setting]`r`nLanguage=`"English`"`r`n", [Text.Encoding]::ASCII)
        }
    } catch { }
    return $yedek
}

function Restore-CdiDili {
    param([string]$Dizin, $Yedek)
    if ($null -eq $Yedek) { return }
    $ini = Join-Path $Dizin 'DiskInfo.ini'
    try {
        if ($Yedek.Varmis) {
            # CDI ini'ye baska ayarlar da yazmis olabilir; yalnizca dil satirini eski haline getir.
            $eskiDil = $null
            if ($Yedek.Icerik -match '(?m)^\s*Language\s*=(.*)$') { $eskiDil = $Matches[1].Trim() }
            if ($eskiDil -and (Test-Path -LiteralPath $ini)) {
                $sr = New-Object IO.StreamReader($ini, [Text.Encoding]::Default, $true)
                try { $icerik = $sr.ReadToEnd(); $kod = $sr.CurrentEncoding } finally { $sr.Close() }
                $yeni = [regex]::Replace($icerik, '(?m)^(\s*Language\s*=).*$', ('$1' + $eskiDil.Replace('$', '$$')))
                [IO.File]::WriteAllText($ini, $yeni, $kod)
            } elseif (-not $eskiDil) {
                [IO.File]::WriteAllText($ini, $Yedek.Icerik, $Yedek.Kod)
            }
        }
    } catch { }
}

# ---------------------------------------------------------------------
#  Windows depolama envanteri (dilden bagimsiz)
# ---------------------------------------------------------------------
function Get-BusAdi {
    param([int]$Kod)
    switch ($Kod) {
        1 { 'SCSI' } 2 { 'ATAPI' } 3 { 'ATA' } 4 { 'IEEE 1394' } 6 { 'Fibre Channel' } 7 { 'USB' } 8 { 'RAID' }
        9 { 'iSCSI' } 10 { 'SAS' } 11 { 'SATA' } 12 { 'SD' } 13 { 'MMC' } 14 { 'Sanal' } 15 { 'Sanal (dosya)' }
        16 { 'Depolama Alanları' } 17 { 'NVMe' } 18 { 'SCM' } 19 { 'UFS' } default { '?' }
    }
}

function Get-SurucuHarfi {
    param([string]$Yol)
    try {
        $kok = [IO.Path]::GetPathRoot($Yol)
        if ($kok -match '^([A-Za-z]):') { return $Matches[1].ToUpperInvariant() }
    } catch { }
    return ''
}

function Get-DepolamaDiskleri {
    # Doner: No, Ad, Boyut, Bus, Medya, Hdd, Saglik (0 iyi,1 uyari,2 kotu, diger bilinmiyor), Harfler, Sistem, Arac, Cim, Kaynak
    if ($global:TT_DiskOnbellek) { return $global:TT_DiskOnbellek }
    $sistemHarf = Get-SurucuHarfi ([string]$env:SystemDrive + '\')
    if (-not $sistemHarf) { $sistemHarf = 'C' }
    $aracHarf = Get-SurucuHarfi $global:TT.Kok

    # Surucu harfi -> disk numarasi
    $harfDisk = @{}
    foreach ($p in (Get-CimGuvenli 'MSFT_Partition' 'root\Microsoft\Windows\Storage')) {
        try {
            $h = [string]$p.DriveLetter
            if ($h -match '^[A-Za-z]$') { $harfDisk[$h.ToUpperInvariant()] = [int]$p.DiskNumber }
        } catch { }
    }
    if ($harfDisk.Count -eq 0) {
        foreach ($a in (Get-CimGuvenli 'Win32_LogicalDiskToPartition')) {
            try {
                $bol = [string]$a.Antecedent.DeviceID; $mant = [string]$a.Dependent.DeviceID
                if ($bol -match '#(\d+)') { $dn = [int]$Matches[1]; if ($mant -match '^([A-Za-z]):') { $harfDisk[$Matches[1].ToUpperInvariant()] = $dn } }
            } catch { }
        }
    }

    $liste = @()
    foreach ($d in (Get-CimGuvenli 'MSFT_PhysicalDisk' 'root\Microsoft\Windows\Storage')) {
        $no = $null; $n = 0
        if ([int]::TryParse([string]$d.DeviceId, [ref]$n)) { $no = $n }
        $harfler = @($harfDisk.Keys | Where-Object { $null -ne $no -and $harfDisk[$_] -eq $no } | Sort-Object)
        $ss = 0.0
        try { $ss = [double]$d.SpindleSpeed } catch { }
        $med = 0; try { $med = [int]$d.MediaType } catch { }
        $bus = 0; try { $bus = [int]$d.BusType } catch { }
        $sag = 5; try { $sag = [int]$d.HealthStatus } catch { }
        $liste += [pscustomobject]@{
            No      = $no
            Ad      = ([string]$d.FriendlyName).Trim()
            Boyut   = [double]$d.Size
            Bus     = $bus
            Medya   = $med
            Hdd     = (($med -eq 3) -or ($ss -gt 0 -and $ss -lt 100000))
            Saglik  = $sag
            Harfler = $harfler
            Sistem  = ($harfler -contains $sistemHarf)
            Arac    = ($aracHarf -and ($harfler -contains $aracHarf))
            Cim     = $d
            Kaynak  = 'Storage'
            Durum32 = ''
        }
    }
    if ($liste.Count -eq 0) {
        # Eski/kisitli sistemler: Win32_DiskDrive
        foreach ($d in (Get-CimGuvenli 'Win32_DiskDrive')) {
            $no = $null; try { $no = [int]$d.Index } catch { }
            $harfler = @($harfDisk.Keys | Where-Object { $null -ne $no -and $harfDisk[$_] -eq $no } | Sort-Object)
            $arayuz = [string]$d.InterfaceType
            $bus = 0
            if ($arayuz -eq 'USB') { $bus = 7 } elseif ($arayuz -eq 'IDE') { $bus = 3 } elseif ($arayuz -eq 'SCSI') { $bus = 1 }
            $durum32 = [string]$d.Status
            $sag = 5
            if ($durum32 -eq 'Pred Fail') { $sag = 2 }
            $liste += [pscustomobject]@{
                No = $no; Ad = ([string]$d.Model).Trim(); Boyut = [double]$d.Size; Bus = $bus; Medya = 0; Hdd = $false
                Saglik = $sag; Harfler = $harfler; Sistem = ($harfler -contains $sistemHarf)
                Arac = ($aracHarf -and ($harfler -contains $aracHarf)); Cim = $null; Kaynak = 'Win32'; Durum32 = $durum32
            }
        }
    }
    $global:TT_DiskOnbellek = @($liste | Sort-Object No)
    return $global:TT_DiskOnbellek
}

function Get-DiskTuru {
    param($D)
    if ($D.Hdd) { return 'HDD' }
    if ($D.Bus -in 12, 13) { if ($D.Sistem) { return 'eMMC' } else { return 'SD/MMC kart' } }
    if ($D.Bus -eq 19) { return 'UFS' }
    if ($D.Bus -eq 17) { return 'NVMe SSD' }
    if ($D.Medya -eq 4) { return 'SSD' }
    if ($D.Medya -eq 5) { return 'SCM' }
    return 'tür bildirilmiyor'
}

function Get-DiskHaricSebebi {
    # Diski karar disi birakma sebebi ('' = dahili disk, degerlendirilir)
    param($D)
    if ($D.Sistem) { return '' }
    if ($D.Arac) { return 'test aracının çalıştığı bellek; değerlendirmeye alınmadı' }
    if ($D.Bus -eq 7) { return 'harici USB disk (test belleği olabilir); değerlendirmeye alınmadı' }
    if ($D.Bus -in 12, 13) { return 'hafıza kartı / çıkarılabilir ortam; değerlendirmeye alınmadı' }
    if ($D.Bus -in 14, 15) { return 'sanal disk; değerlendirmeye alınmadı' }
    return ''
}

function Get-NormalAd {
    param([string]$Ad)
    return (([string]$Ad).ToUpperInvariant() -replace '[^A-Z0-9]', '')
}

# ---------------------------------------------------------------------
#  SSD omru: NVMe saglik gunlugu (yonetici gerektirmez) ve ortak sonuc
# ---------------------------------------------------------------------
function Initialize-NvmeOkuyucu {
    # NVMe SMART / saglik gunlugunu IOCTL_STORAGE_QUERY_PROPERTY ile okuyan kucuk yardimci.
    # Disk erisim izni istemeden (0 erisim) acildigi icin yonetici yetkisi gerekmez.
    if ($null -ne $global:TT_NvmeHazir) { return [bool]$global:TT_NvmeHazir }
    $global:TT_NvmeHazir = $false
    try {
        if (-not ('TTNvmeSaglik' -as [type])) {
            $kod = @'
using System;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using Microsoft.Win32.SafeHandles;
public static class TTNvmeSaglik {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern SafeFileHandle CreateFileW(string n, uint a, uint s, IntPtr sa, uint c, uint f, IntPtr t);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool DeviceIoControl(SafeFileHandle h, uint code, byte[] inb, int inl, byte[] outb, int outl, out int ret, IntPtr ov);
    static byte[] Oku(int disk) {
        using (SafeFileHandle h = CreateFileW("\\\\.\\PhysicalDrive" + disk, 0, 3, IntPtr.Zero, 3, 0, IntPtr.Zero)) {
            if (h.IsInvalid) { return null; }
            int bas = 8, psd = 40, uz = 512;
            byte[] b = new byte[bas + psd + uz];
            BitConverter.GetBytes(50).CopyTo(b, 0);
            BitConverter.GetBytes(0).CopyTo(b, 4);
            BitConverter.GetBytes(3).CopyTo(b, 8);
            BitConverter.GetBytes(2).CopyTo(b, 12);
            BitConverter.GetBytes(2).CopyTo(b, 16);
            BitConverter.GetBytes(0).CopyTo(b, 20);
            BitConverter.GetBytes(psd).CopyTo(b, 24);
            BitConverter.GetBytes(uz).CopyTo(b, 28);
            int r;
            if (!DeviceIoControl(h, 0x2D1400, b, b.Length, b, b.Length, out r, IntPtr.Zero)) { return null; }
            byte[] o = new byte[uz];
            Array.Copy(b, bas + psd, o, 0, uz);
            return o;
        }
    }
    public static byte[] Saglik(int disk, int ms) {
        try {
            Task<byte[]> t = Task.Run(() => Oku(disk));
            if (!t.Wait(ms)) { return null; }
            return t.Result;
        } catch { return null; }
    }
}
'@
            Add-Type -TypeDefinition $kod -ErrorAction Stop
        }
        $global:TT_NvmeHazir = $true
    } catch { $global:TT_NvmeHazir = $false }
    return [bool]$global:TT_NvmeHazir
}

function Get-NvmeSaglik {
    # Doner: KullanimYuzde, YazilanBayt, Saat, Acilma, MedyaHata, KritikUyari ya da $null
    param([int]$DiskNo)
    if ($DiskNo -lt 0) { return $null }
    if (-not (Initialize-NvmeOkuyucu)) { return $null }
    $b = $null
    try { $b = [TTNvmeSaglik]::Saglik($DiskNo, 5000) } catch { $b = $null }
    if ($null -eq $b -or $b.Length -lt 512) { return $null }
    try {
        # Gecerlilik: bilesik sicaklik (Kelvin) makul aralikta olmali, aksi halde gunluk bos/gecersiz.
        $k = [int]$b[1] + 256 * [int]$b[2]
        if ($k -lt 200 -or $k -gt 400) { return $null }
        $yuksekSifir = { param($o) for ($i = $o + 8; $i -lt $o + 16; $i++) { if ($b[$i] -ne 0) { return $false } }; return $true }
        $r = [pscustomobject]@{ KullanimYuzde = $null; YazilanBayt = $null; Saat = $null; Acilma = $null; MedyaHata = $null; KritikUyari = [int]$b[0] }
        $r.KullanimYuzde = [int]$b[5]
        if (& $yuksekSifir 48) {
            $birim = [double][BitConverter]::ToUInt64($b, 48)
            if ($birim -gt 0 -and $birim -lt 2e12) { $r.YazilanBayt = $birim * 512000.0 }
        }
        if (& $yuksekSifir 112) { $v = [double][BitConverter]::ToUInt64($b, 112); if ($v -ge 0 -and $v -lt 1e7) { $r.Acilma = [long]$v } }
        if (& $yuksekSifir 128) { $v = [double][BitConverter]::ToUInt64($b, 128); if ($v -ge 0 -and $v -lt 1e6) { $r.Saat = [long]$v } }
        if (& $yuksekSifir 160) { $v = [double][BitConverter]::ToUInt64($b, 160); if ($v -ge 0 -and $v -lt 1e12) { $r.MedyaHata = [long]$v } }
        return $r
    } catch { return $null }
}

function ConvertFrom-CdiBoyut {
    # "9644 GB" / "12,3 TB" / "1.234 GB" -> bayt (CrystalDiskInfo GB = 1024^3). Olmazsa $null.
    param([string]$Metin)
    try {
        if ($Metin -notmatch '^\s*([\d\.,]+)\s*(MB|GB|TB|PB)\b') { return $null }
        $s = $Matches[1]; $birim = $Matches[2].ToUpperInvariant()
        if ($s -match '^\d{1,3}([\.,]\d{3})+$') { $s = $s -replace '[\.,]', '' }   # binlik ayirici
        else { $s = $s -replace ',', '.' }
        $d = ConvertTo-Sayi $s
        if ($null -eq $d -or $d -le 0) { return $null }
        $carpan = @{ MB = 1MB; GB = 1GB; TB = 1TB; PB = 1PB }[$birim]
        return ($d * $carpan)
    } catch { return $null }
}

function ConvertFrom-CdiSayi {
    # "353 hours" / "368 count" -> 353 / 368. Olmazsa $null.
    param([string]$Metin)
    if ($Metin -match '^\s*(\d+)\s*(hours?|count|times?)?\s*$') {
        $d = ConvertTo-Sayi $Matches[1]
        if ($null -ne $d) { return [long]$d }
    }
    return $null
}

function Add-SsdOmru {
    # Dahili SSD icin omur ozeti (Adim: 'SSD ömrü'). Bilinmeyen alanlar sessizce atlanir.
    # Asinma (NVMe "Percentage Used"): <=20 IYI, 21-50 BILGI, 51-80 DIKKAT, >80 UYARI.
    # Toplam yazilan yalnizca bilgi amaclidir (modelin TBW degeri bilinmedigi icin degerlendirilmez).
    param([string]$Model, $Kullanim = $null, [string]$KullanimKaynak = '', $YazilanBayt = $null, $Saat = $null, $Acilma = $null, [switch]$YazilanGosterildi)
    try {
        if ($null -eq $Kullanim -and $null -eq $YazilanBayt -and $null -eq $Saat -and $null -eq $Acilma) { return }
        if (-not $Model) { $Model = 'SSD' }
        $parca = @()
        $not = @()
        $durum = 'BILGI'
        if ($null -ne $Kullanim) {
            $k = [int]$Kullanim
            if ($k -lt 0) { $k = 0 }
            $kalan = [Math]::Max(0, 100 - $k)
            if ($k -le 20) { $durum = 'IYI' } elseif ($k -le 50) { $durum = 'BILGI' } elseif ($k -le 80) { $durum = 'DIKKAT' } else { $durum = 'UYARI' }
            Write-Satir 'Tahmini kalan ömür' ("%$kalan (ömür kullanımı %$k)")
            $parca += "ömür kullanımı %$k · tahmini kalan ömür %$kalan"
            if ($k -ge 100) { $not += 'Üreticinin öngördüğü yazma ömrü doldu; disk çalışmaya devam edebilir ancak yedekli kullanılmalı.' }
            if ($KullanimKaynak) { $not += "kaynak: $KullanimKaynak" }
        } else {
            $parca += 'ömür kullanımı bildirilmiyor'
        }
        if ($null -ne $YazilanBayt -and [double]$YazilanBayt -gt 0) {
            $y = Format-Boyut ([double]$YazilanBayt)
            if (-not $YazilanGosterildi) { Write-Satir 'Toplam yazılan' $y }
            $parca += "toplam yazılan $y"
        }
        if ($null -ne $Saat) {
            $gun = [Math]::Floor([double]$Saat / 24)
            $not += ('çalışma: ' + (Format-Sayi $Saat) + ' saat (~' + (Format-Sayi $gun) + ' gün)')
        }
        if ($null -ne $Acilma) { $not += ('açılma: ' + (Format-Sayi $Acilma) + ' kez') }
        if ($null -ne $YazilanBayt) { $not += 'Toplam yazılan bilgi amaçlıdır; dayanıklılık (TBW) modele göre değişir.' }
        Add-Sonuc -Adim 'SSD ömrü' -Durum $durum -Deger ("${Model}: " + ($parca -join ' · ')) -Not ($not -join ' · ')
    } catch { }
}

# ---------------------------------------------------------------------
#  CrystalDiskInfo
# ---------------------------------------------------------------------
function Invoke-DiskCdi {
    # Doner: @{ Hdd; DahiliSayi; Modeller }
    param([string]$Exe)
    $dizin = [IO.Path]::GetDirectoryName($Exe)
    $txt = Join-Path $dizin 'DiskInfo.txt'
    try { if (Test-Path -LiteralPath $txt) { Remove-Item -LiteralPath $txt -Force -ErrorAction Stop } } catch { }

    Write-Renkli '    CrystalDiskInfo çalıştırılıyor (S.M.A.R.T. okunuyor)...' 'DarkGray'
    $dilYedek = Set-CdiDili -Dizin $dizin
    $p = $null
    $kod = $null
    try {
        $p = Start-Arac -Yol $Exe -Argumanlar @('/CopyExit') -KontrolEtme
        if ($p) {
            [void]$global:TT_Gecici.Add($p)
            if (-not (Wait-Islem -Islem $p -Ms 90000)) {
                try { $p.Kill() } catch { }
                Write-Not 'CrystalDiskInfo zamanında yanıt vermedi; kapatıldı.'
            }
            try { $kod = $p.ExitCode } catch { }
        }
    } finally {
        if ($p) {
            try { if (-not $p.HasExited) { $p.Kill() } } catch { }
            try { [void]$global:TT_Gecici.Remove($p) } catch { }
        }
        Restore-CdiDili -Dizin $dizin -Yedek $dilYedek
    }
    # Dosyanin yazilmasini kisa sure bekle
    for ($i = 0; $i -lt 12; $i++) {
        if (Test-Path -LiteralPath $txt) {
            try { if ((Get-Item -LiteralPath $txt).Length -gt 200) { break } } catch { }
        }
        Start-Sleep -Milliseconds 250
    }
    if (-not (Test-Path -LiteralPath $txt)) {
        if ($null -ne $kod -and $kod -ne 0) { throw "CrystalDiskInfo çalışmadı (güvenlik yazılımı engellemiş olabilir) [çıkış kodu $kod]" }
        throw 'CrystalDiskInfo çıktı dosyası oluşmadı (USB bellek salt okunur olabilir)'
    }
    Start-Sleep -Milliseconds 300

    $metin = Read-MetinDosyasi $txt
    if ($global:TT.RaporDizini) {
        try {
            Copy-Item -LiteralPath $txt -Destination (Join-Path $global:TT.RaporDizini 'DiskInfo.txt') -Force -ErrorAction Stop
            Add-Ek 'CrystalDiskInfo çıktısı' 'DiskInfo.txt'
        } catch { }
    }

    $bloklar = Get-CdiBloklari $metin
    if ($bloklar.Count -eq 0) { throw 'CrystalDiskInfo disk bulamadı (RAID / Intel RST / VMD denetleyicisi olabilir)' }

    $sistemHarf = Get-SurucuHarfi ([string]$env:SystemDrive + '\')
    $aracHarf = Get-SurucuHarfi $global:TT.Kok

    $hdd = $false
    $dahili = 0
    $modeller = @()
    foreach ($b in $bloklar) {
        $d = ConvertFrom-CdiBlok $b
        $harfler = @([regex]::Matches([string]$d.Surucu, '([A-Za-z]):') | ForEach-Object { $_.Groups[1].Value.ToUpperInvariant() })
        $sistem = ($sistemHarf -and $harfler -contains $sistemHarf)
        $harici = ''
        if (-not $sistem) {
            if ($aracHarf -and $harfler -contains $aracHarf) { $harici = 'test aracının çalıştığı bellek; değerlendirmeye alınmadı' }
            elseif ($d.Arayuz -match 'USB|UASP') { $harici = 'harici USB disk (test belleği olabilir); değerlendirmeye alınmadı' }
        }
        $isHdd = ($d.Donus -match '\d+\s*RPM')
        if (-not $harici) {
            $dahili++
            $modeller += $d.Model
            if ($isHdd) { $hdd = $true }
        }

        Write-Bolum ("Disk: " + $d.Model) 'Cyan'
        if ($d.Boyut)        { Write-Satir 'Boyut' $d.Boyut }
        if ($d.Arayuz)       { Write-Satir 'Arayüz' $d.Arayuz }
        if ($d.Donus)        { Write-Satir 'Tür' $(if ($isHdd) { "HDD ($($d.Donus))" } else { 'SSD' }) }
        if ($d.Surucu)       { Write-Satir 'Sürücü harfi' $d.Surucu }
        $saglikTr = $d.Saglik -replace '^Good', 'İyi' -replace '^Caution', 'Dikkat' -replace '^Bad', 'Kötü' -replace '^Unknown', 'Bilinmiyor'
        if (-not $saglikTr) { $saglikTr = 'bilinmiyor' }
        Write-Satir 'Sağlık (CDI)' $saglikTr
        if ($d.CalismaSaati) { Write-Satir 'Çalışma süresi' ($d.CalismaSaati -replace 'hours', 'saat') }
        if ($d.AcilmaSayisi) { Write-Satir 'Açılma sayısı' ($d.AcilmaSayisi -replace 'count', 'kez') }
        if ($d.Sicaklik)     { Write-Satir 'Sıcaklık' $d.Sicaklik }
        if ($d.Yazilan)      { Write-Satir 'Toplam yazılan' $d.Yazilan }
        if ($null -ne $d.KullanimYuzde) { Write-Satir 'Ömür kullanımı' ("%" + $d.KullanimYuzde) }

        # Karar: CrystalDiskInfo'nun kendi durumu (Good/Caution/Bad) + hata sayaclari.
        # Asinma / omur yuzdesi burada degerlendirilmez; o yalnizca 'SSD ömrü' satirinin isidir.
        $durum = 'BILGI'
        if ($d.Saglik -match '^Good')        { $durum = 'IYI' }
        elseif ($d.Saglik -match '^Caution') { $durum = 'DIKKAT' }
        elseif ($d.Saglik -match '^Bad')     { $durum = 'UYARI' }

        $ek = @()
        if ($null -ne $d.KritikUyari -and ([long]$d.KritikUyari -band 0x1D) -ne 0) {
            # Kritik uyari bitleri: yedek alan esik alti (0), guvenilirlik dustu (2), salt okunur (3), yedekleme hatasi (4)
            $ek += 'NVMe kritik uyarı bayrağı açık (yedek alan / güvenilirlik / salt okunur)'
            if ($durum -eq 'IYI' -or $durum -eq 'BILGI') { $durum = 'DIKKAT' }
        }
        if ($isHdd) {
            if ($null -ne $d.Realloc) { $ek += "yeniden atanan sektör: $($d.Realloc)" }
            if ($null -ne $d.Pending) { $ek += "bekleyen sektör: $($d.Pending)" }
            if ($null -ne $d.Uncorr)  { $ek += "düzeltilemeyen sektör: $($d.Uncorr)" }
            foreach ($v in @($d.Realloc, $d.Pending, $d.Uncorr)) { if ($null -ne $v -and $v -gt 0 -and $durum -eq 'IYI') { $durum = 'DIKKAT' } }
        }
        if ($null -ne $d.MedyaHata -and $d.MedyaHata -gt 0) {
            $ek += "medya/veri bütünlüğü hatası: $($d.MedyaHata)"
            if ($durum -eq 'IYI') { $durum = 'DIKKAT' }
        }
        if ($d.CalismaSaati) { $ek += ('çalışma: ' + ($d.CalismaSaati -replace 'hours', 'saat')) }
        if ($d.AcilmaSayisi) { $ek += ('açılma: ' + ($d.AcilmaSayisi -replace 'count', 'kez')) }
        if ($d.Yazilan)      { $ek += "yazılan: $($d.Yazilan)" }
        if ($d.Sicaklik)     { $ek += "sıcaklık: $($d.Sicaklik)" }

        $deger = "$($d.Model): sağlık $saglikTr"
        if ($harici) {
            $durum = 'BILGI'
            $deger += " ($harici)"
        } elseif (-not $isHdd -and ($null -ne $d.KullanimYuzde -or $null -ne $d.SaglikYuzde)) {
            $ek +='ömür / aşınma değerlendirmesi: SSD ömrü satırı'
        }
        Add-Sonuc -Adim 'Disk Sağlığı' -Durum $durum -Deger $deger -Not ($ek -join ' · ')

        # SSD omru (yalnizca dahili SSD'ler)
        if (-not $harici -and -not $isHdd) {
            $kul = $null; $kaynak = ''
            if ($null -ne $d.KullanimYuzde -and $d.KullanimYuzde -ge 0 -and $d.KullanimYuzde -le 255) {
                $kul = [int]$d.KullanimYuzde; $kaynak = 'NVMe "Percentage Used" (CrystalDiskInfo)'
            } elseif ($null -ne $d.SaglikYuzde -and $d.SaglikYuzde -ge 0 -and $d.SaglikYuzde -le 100) {
                $kul = 100 - [int]$d.SaglikYuzde; $kaynak = 'CrystalDiskInfo sağlık yüzdesi'
            }
            Add-SsdOmru -Model $d.Model -Kullanim $kul -KullanimKaynak $kaynak -YazilanBayt (ConvertFrom-CdiBoyut $d.Yazilan) `
                -Saat (ConvertFrom-CdiSayi $d.CalismaSaati) -Acilma (ConvertFrom-CdiSayi $d.AcilmaSayisi) -YazilanGosterildi:([bool]$d.Yazilan)
        }
    }
    return @{ Hdd = $hdd; DahiliSayi = $dahili; Modeller = $modeller }
}

# ---------------------------------------------------------------------
#  Windows yedegi
# ---------------------------------------------------------------------
function Invoke-DiskWindows {
    param($Diskler = $null, [switch]$EkListe)
    if (-not $EkListe) { Write-Not 'Windows depolama bilgisi kullanılıyor.' }
    if ($null -eq $Diskler) { $Diskler = @(Get-DepolamaDiskleri) }
    $Diskler = @($Diskler)
    if ($Diskler.Count -eq 0) { throw 'disk bilgisi okunamadı' }
    $hdd = $false
    foreach ($pd in $Diskler) {
        $ad = $pd.Ad
        if (-not $ad) { $ad = "Disk $($pd.No)" }
        $haric = Get-DiskHaricSebebi $pd
        $tur = Get-DiskTuru $pd
        if ($pd.Hdd -and -not $haric) { $hdd = $true }

        Write-Bolum ("Disk: " + $ad) 'Cyan'
        Write-Satir 'Boyut' (Format-Boyut $pd.Boyut)
        Write-Satir 'Tür / bağlantı' ("$tur / " + (Get-BusAdi $pd.Bus))
        if ($pd.Harfler.Count -gt 0) { Write-Satir 'Sürücü harfi' (($pd.Harfler | ForEach-Object { "${_}:" }) -join ' ') }

        $saglikTr = 'bilinmiyor'
        $durum = 'BILGI'
        if ($pd.Kaynak -eq 'Storage') {
            switch ($pd.Saglik) {
                0 { $durum = 'IYI';    $saglikTr = 'sağlıklı' }
                1 { $durum = 'DIKKAT'; $saglikTr = 'uyarı' }
                2 { $durum = 'UYARI';  $saglikTr = 'sağlıksız' }
            }
        } else {
            if ($pd.Saglik -eq 2) { $durum = 'UYARI'; $saglikTr = 'arıza öngörülüyor' }
            elseif ($pd.Durum32) { $saglikTr = $pd.Durum32 }
        }
        Write-Satir 'Sağlık (Windows)' $saglikTr

        $ek = @()
        $rc = $null
        if ($pd.Cim -and -not $haric) {
            try {
                $rc = Get-CimAssociatedInstance -InputObject $pd.Cim -ResultClassName 'MSFT_StorageReliabilityCounter' -OperationTimeoutSec 20 -ErrorAction Stop | Select-Object -First 1
            } catch { $rc = $null }
        }
        # NVMe saglik gunlugu (yonetici gerektirmez): yazilan veri, omur kullanimi, calisma saati
        $nv = $null
        if (-not $haric -and -not $pd.Hdd -and $pd.Bus -eq 17 -and $null -ne $pd.No) {
            try { $nv = Get-NvmeSaglik -DiskNo ([int]$pd.No) } catch { $nv = $null }
        }

        if ($rc) {
            # Asinma burada degerlendirilmez (SSD omru satiri degerlendirir); HDD'de yalnizca gosterilir
            if ($null -ne $rc.Wear -and $pd.Hdd) { $ek += "aşınma: %$($rc.Wear)"; Write-Satir 'Aşınma' ("%" + $rc.Wear) }
            if ($null -ne $rc.Temperature -and [int]$rc.Temperature -gt 0) { $ek += "sıcaklık: $($rc.Temperature) °C"; Write-Satir 'Sıcaklık' "$($rc.Temperature) °C" }
            if ($null -ne $rc.PowerOnHours) { $ek += "çalışma: $($rc.PowerOnHours) saat"; Write-Satir 'Çalışma süresi' "$($rc.PowerOnHours) saat" }
            if ($null -ne $rc.ReadErrorsUncorrected) { $ek += "düzeltilemeyen okuma hatası: $($rc.ReadErrorsUncorrected)"; if ([long]$rc.ReadErrorsUncorrected -gt 0 -and $durum -eq 'IYI') { $durum = 'DIKKAT' } }
        } elseif ($nv) {
            if ($null -ne $nv.Saat) { Write-Satir 'Çalışma süresi' ((Format-Sayi $nv.Saat) + ' saat') }
            if ($null -ne $nv.Acilma) { Write-Satir 'Açılma sayısı' ((Format-Sayi $nv.Acilma) + ' kez') }
        } elseif (-not $haric) {
            if ($global:TT.Yonetici) { $ek += 'ayrıntılı sayaçlar bu disk için bildirilmiyor' } else { $ek += 'ayrıntılı sayaçlar okunamadı (yönetici yetkisi gerekir)' }
        }
        if ($nv) {
            if ($null -ne $nv.MedyaHata -and $nv.MedyaHata -gt 0) {
                $ek += "medya/veri bütünlüğü hatası: $($nv.MedyaHata)"
                if ($durum -eq 'IYI') { $durum = 'DIKKAT' }
            }
            # Kritik uyari bitleri: yedek alan esik alti (0), guvenilirlik dustu (2), salt okunur (3), yedekleme hatasi (4).
            # Sicaklik biti (1) anlik olabildigi icin degerlendirilmez.
            if (($nv.KritikUyari -band 0x1D) -ne 0) {
                $ek += 'NVMe kritik uyarı bayrağı açık (yedek alan / güvenilirlik / salt okunur)'
                if ($durum -eq 'IYI' -or $durum -eq 'BILGI') { $durum = 'DIKKAT' }
            }
        }

        $deger = "${ad}: Windows sağlık durumu $saglikTr"
        if ($haric) {
            $durum = 'BILGI'
            $deger += " ($haric)"
        } elseif ($pd.Bus -eq 8 -and -not $rc) {
            # RAID / Intel RST / VMD: S.M.A.R.T. denetleyici arkasinda kalir
            $durum = 'BILGI'
            $ek += 'RAID / Intel RST / VMD denetleyicisi: S.M.A.R.T. okunamıyor; disk sağlığı kesin değerlendirilemedi'
        } elseif ($pd.Kaynak -ne 'Storage' -and $durum -ne 'UYARI') {
            $durum = 'BILGI'
        }
        if (-not $haric -and -not $pd.Hdd -and ($nv -or ($rc -and $null -ne $rc.Wear))) { $ek += 'ömür / aşınma değerlendirmesi: SSD ömrü satırı' }
        Add-Sonuc -Adim 'Disk Sağlığı' -Durum $durum -Deger $deger -Not ($ek -join ' · ')

        # SSD omru (yalnizca dahili, HDD olmayan diskler)
        if (-not $haric -and -not $pd.Hdd) {
            $kul = $null; $kaynak = ''; $yaz = $null; $saat = $null; $acil = $null
            if ($nv) {
                if ($null -ne $nv.KullanimYuzde) { $kul = $nv.KullanimYuzde; $kaynak = 'NVMe "Percentage Used"' }
                $yaz = $nv.YazilanBayt; $saat = $nv.Saat; $acil = $nv.Acilma
            }
            if ($rc) {
                if ($null -eq $kul -and $null -ne $rc.Wear) { $kul = [int]$rc.Wear; $kaynak = 'Windows depolama sayacı' }
                if ($null -eq $saat -and $null -ne $rc.PowerOnHours) { $saat = [long]$rc.PowerOnHours }
            }
            Add-SsdOmru -Model $ad -Kullanim $kul -KullanimKaynak $kaynak -YazilanBayt $yaz -Saat $saat -Acilma $acil
        }
    }
    return $hdd
}

function Test-HddVar {
    # Stres turu icin: dahili bir HDD var mi? (USB / test bellegi haric)
    if ($null -ne $global:TT.HddVar) { return [bool]$global:TT.HddVar }
    try {
        foreach ($pd in @(Get-DepolamaDiskleri)) {
            if (Get-DiskHaricSebebi $pd) { continue }
            if ($pd.Hdd) { return $true }
        }
    } catch { }
    return $false
}

function Invoke-Disk {
    $diskler = @(Get-DepolamaDiskleri)
    $b = Get-AracBilgi 'CrystalDiskInfo'
    $cdi = $null
    switch ($b.Durum) {
        'hazir' {
            try { $cdi = Invoke-DiskCdi -Exe $b.Yol }
            catch { Write-Rozet 'BILGI' ('CrystalDiskInfo kullanılamadı – ' + (Get-KisaHata $_) + ' – Windows bilgisi kullanılacak') }
        }
        'yonetici' { Write-Rozet 'BILGI' 'CrystalDiskInfo yönetici yetkisi gerektirir – Windows bilgisi kullanılacak' }
        default    { Write-Rozet 'BILGI' ($b.Sebep + ' – Windows bilgisi kullanılacak') }
    }

    if ($cdi -and $cdi.DahiliSayi -gt 0) {
        $hdd = [bool]$cdi.Hdd
        # CrystalDiskInfo'nun gormedigi dahili diskler (RAID / RST / VMD arkasindakiler) icin Windows bilgisi
        $dahili = @($diskler | Where-Object { -not (Get-DiskHaricSebebi $_) })
        if ($dahili.Count -gt $cdi.DahiliSayi) {
            $cdiAdlar = @($cdi.Modeller | ForEach-Object { Get-NormalAd $_ })
            $eksik = @($dahili | Where-Object {
                    $n = Get-NormalAd $_.Ad
                    -not ($cdiAdlar | Where-Object { $_ -and $n -and ($_.Contains($n) -or $n.Contains($_)) })
                })
            if ($eksik.Count -gt 0) {
                Write-Not 'Bazı diskler CrystalDiskInfo''da görünmedi (RAID / Intel RST / VMD olabilir); Windows bilgisi ekleniyor.'
                if (Invoke-DiskWindows -Diskler $eksik -EkListe) { $hdd = $true }
            }
        }
    } else {
        $hdd = Invoke-DiskWindows -Diskler $diskler
    }
    $global:TT.HddVar = [bool]$hdd
}
