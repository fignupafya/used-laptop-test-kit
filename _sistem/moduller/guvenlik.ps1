# =====================================================================
#  guvenlik.ps1  -  Guvenlik ve sahiplik kontrolleri
#  BIOS sifresi, Absolute/Computrace, kurumsal kayit (Autopilot/MDM/Entra),
#  BitLocker, TPM, Secure Boot.
#  Dilden bagimsiz kaynaklar: kayit defteri, WMI/CIM sayisal alanlari,
#  istisna turleri. Yerellestirilmis komut ciktisi ayristirilmaz.
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
#  Giris: Invoke-GuvenlikKontrolu (soru sormaz; -OtoTest ile de calisir)
#  Metinler: _sistem\dil\guvenlik.<dil>.psd1  (T 'guvenlik.*')
# =====================================================================

# ---------------------------------------------------------------------
#  Ozel yardimcilar (Guv- oneki; ortak.ps1'deki adlarla cakismaz)
# ---------------------------------------------------------------------
function Guv-Cim {
    # Get-CimInstance'i zaman asimiyla calistirir; hatayi dilden bagimsiz siniflar.
    # Doner: @{ Veri = @(...); Hata = $null | 'yok' | 'izin' | 'zaman' | 'diger' }
    param([string]$Sinif, [string]$Namespace = 'root\cimv2', [string]$Filtre = '', [int]$ZamanAsimiSn = 15)
    $sonuc = @{ Veri = @(); Hata = $null }
    try {
        $p = @{ ClassName = $Sinif; Namespace = $Namespace; ErrorAction = 'Stop'; OperationTimeoutSec = $ZamanAsimiSn }
        if ($Filtre) { $p.Filter = $Filtre }
        $sonuc.Veri = @(Get-CimInstance @p | Where-Object { $null -ne $_ })
    } catch {
        $kat = ''
        try { $kat = [string]$_.CategoryInfo.Category } catch { }
        $kod = ''
        try { $kod = [string]$_.Exception.NativeErrorCode } catch { }
        if ($kat -eq 'PermissionDenied' -or $kod -eq 'AccessDenied') { $sonuc.Hata = 'izin' }
        elseif ($kat -eq 'MetadataError' -or $kod -match '^(InvalidNamespace|InvalidClass|NotFound)$') { $sonuc.Hata = 'yok' }
        elseif ($kat -eq 'OperationTimeout' -or $kod -match 'Timeout|TimedOut') { $sonuc.Hata = 'zaman' }
        else { $sonuc.Hata = 'diger' }
        $sonuc.Veri = @()
    }
    return $sonuc
}

function Guv-Reg {
    # Kayit defteri degerini okur; yoksa $null.
    param([string]$Yol, [string]$Ad)
    try {
        if (-not (Test-Path -LiteralPath $Yol -ErrorAction SilentlyContinue)) { return $null }
        $o = Get-ItemProperty -LiteralPath $Yol -ErrorAction Stop
        $p = $o.PSObject.Properties[$Ad]
        if ($null -eq $p) { return $null }
        return $p.Value
    } catch { return $null }
}

function Guv-RegAltAnahtarlar {
    # HKLM altindaki bir anahtarin alt anahtar adlari (hata vermez).
    param([string]$AltYol)
    $k = $null
    try {
        $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($AltYol, $false)
        if ($null -eq $k) { return @() }
        return @($k.GetSubKeyNames())
    } catch { return @() }
    finally { if ($k) { try { $k.Close() } catch { } } }
}

function Guv-Metin {
    param($Deger)
    if ($null -eq $Deger) { return '' }
    try { return ([string]$Deger).Trim() } catch { return '' }
}

function Guv-Maskele {
    # Kisisel e-posta/UPN gosterimi: a***@alanadi.com
    param([string]$Eposta)
    $e = Guv-Metin $Eposta
    if (-not $e) { return '' }
    $i = $e.IndexOf('@')
    if ($i -lt 1) {
        if ($e.Length -le 1) { return '***' }
        return ($e.Substring(0, 1) + '***')
    }
    return ($e.Substring(0, 1) + '***' + $e.Substring($i))
}

function Guv-AlanAdi {
    param([string]$Eposta)
    $e = Guv-Metin $Eposta
    $i = $e.IndexOf('@')
    if ($i -ge 0 -and $i -lt ($e.Length - 1)) { return $e.Substring($i + 1) }
    return ''
}

function Guv-ZamanAsimli {
    # Bir betigi ayri (STA) calisma alaninda zaman asimiyla calistirir; takilirsa beklemeden birakir.
    # Doner: @{ Tamam = $true/$false; Sonuc = @(...) }
    param([scriptblock]$Blok, [object[]]$Argumanlar = @(), [int]$Sn = 10)
    $ps = $null; $rs = $null; $bitti = $false
    try {
        $rs = [runspacefactory]::CreateRunspace()
        $rs.ApartmentState = [Threading.ApartmentState]::STA
        $rs.Open()
        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($Blok.ToString())
        foreach ($a in @($Argumanlar)) { [void]$ps.AddArgument($a) }
        $h = $ps.BeginInvoke()
        $sw = [Diagnostics.Stopwatch]::StartNew()
        while (-not $h.AsyncWaitHandle.WaitOne(250)) {
            if ($sw.ElapsedMilliseconds -ge ($Sn * 1000)) { break }
        }
        if ($h.IsCompleted) {
            $r = $ps.EndInvoke($h)
            $bitti = $true
            return @{ Tamam = $true; Sonuc = @($r) }
        }
        try { [void]$ps.BeginStop($null, $null) } catch { }
        return @{ Tamam = $false; Sonuc = @() }
    } catch {
        return @{ Tamam = $false; Sonuc = @() }
    } finally {
        if ($bitti) {
            try { $ps.Dispose() } catch { }
            try { $rs.Dispose() } catch { }
        }
    }
}

function Guv-Uretici {
    if ($global:TT -and $global:TT.Uretici) { return [string]$global:TT.Uretici }
    try {
        $cs = Get-CimGuvenli 'Win32_ComputerSystem' | Select-Object -First 1
        if ($cs) { return (Guv-Metin $cs.Manufacturer) }
    } catch { }
    return ''
}

function Guv-Yonetici {
    try { if ($global:TT -and $null -ne $global:TT.Yonetici) { return [bool]$global:TT.Yonetici } } catch { }
    try { return [bool](Test-Yonetici) } catch { return $false }
}

function Guv-CihazYaz {
    param([string]$Anahtar, [string]$Deger)
    try { if (Get-Command Set-Cihaz -ErrorAction SilentlyContinue) { Set-Cihaz $Anahtar $Deger } } catch { }
}

function Guv-AbsoluteDegeri {
    # BIOS ayar degerini yorumlar. Doner: 'kalici' | 'kapali' | 'etkin' | 'pasif' | 'bilinmiyor' | 'yoksay'
    param([string]$Ad, [string]$Deger)
    $a = (Guv-Metin $Ad).ToLowerInvariant()
    $d = ((Guv-Metin $Deger).ToLowerInvariant() -replace '[\s_\-]', '')
    # "Permanent Disable ... Set Once" gibi tek seferlik ayar dugmeleri
    if ($a -match 'permanent') {
        if ($d -match '^(yes|enable|enabled|on|true|1)$') { return 'kalici' }
        return 'yoksay'
    }
    if ($d -match 'permanent') { return 'kalici' }
    if ($d -match '^(active|activated|enable|enabled|on)$') { return 'etkin' }
    if ($d -match '^(disable|disabled|off)$') { return 'kapali' }
    if ($d -match '^(inactive|deactivated|notactivated)$') { return 'pasif' }
    return 'bilinmiyor'
}

function Guv-OkunamadiMetni {
    # "... kesin okunamadi" metni; yonetici degilse "(yonetici izni gerekir)" eki.
    param([string]$Anahtar)
    $m = T $Anahtar
    if (-not (Guv-Yonetici)) { $m += ' (' + (T 'guvenlik.yonetici_izni_gerekir') + ')' }
    return $m
}

# ---------------------------------------------------------------------
#  1) BIOS sifresi  (+ uretici WMI'dan Absolute BIOS ayari toplanir)
# ---------------------------------------------------------------------
function Guv-BiosSifresi {
    param([hashtable]$Durum)
    $adim = T 'guvenlik.adim_bios_sifresi'
    Write-Bolum $adim
    $uretici = Guv-Uretici
    $u = $uretici.ToUpperInvariant()
    $yonetici = Guv-Yonetici
    $okundu = $false
    $sifreler = @()       # tanimli sifre aciklamalari
    $belirsiz = @()       # turu belirlenemeyen durum kodlari
    $izinEksik = $false

    try {
        if ($u -match '^HP|HEWLETT') {
            $r = Guv-Cim -Sinif 'HP_BIOSPassword' -Namespace 'root\HP\InstrumentedBIOS' -ZamanAsimiSn 10
            if ($r.Hata -eq 'izin') { $izinEksik = $true }
            if ($r.Veri.Count -gt 0) {
                $okundu = $true
                foreach ($p in $r.Veri) {
                    $ad = Guv-Metin $p.Name
                    $set = $false
                    try { $set = ([int]$p.IsSet -eq 1) } catch { }
                    if (-not $set) { continue }
                    $al = $ad.ToLowerInvariant()
                    if ($al -match 'setup|admin') { $sifreler += T 'guvenlik.sifre_bios_setup' }
                    elseif ($al -match 'power') { $sifreler += T 'guvenlik.sifre_acilis_poweron' }
                    elseif ($al -match 'drive|hdd|disk') { $sifreler += T 'guvenlik.sifre_disk' $ad }
                    elseif ($ad) { $sifreler += T 'guvenlik.sifre_bios' $ad }
                }
            }
            $e = Guv-Cim -Sinif 'HP_BIOSEnumeration' -Namespace 'root\HP\InstrumentedBIOS' -ZamanAsimiSn 15
            foreach ($s in $e.Veri) {
                $ad = Guv-Metin $s.Name
                if ($ad -match '(?i)absolute|computrace') {
                    $Durum.BiosAbsolute += [pscustomobject]@{ Ad = $ad; Deger = (Guv-Metin $s.CurrentValue); Kaynak = 'HP' }
                }
            }
        }
        elseif ($u -match 'LENOVO') {
            $r = Guv-Cim -Sinif 'Lenovo_BiosPasswordSettings' -Namespace 'root\wmi' -ZamanAsimiSn 10
            if ($r.Hata -eq 'izin') { $izinEksik = $true }
            if ($r.Veri.Count -gt 0) {
                $okundu = $true
                $ps = $null
                try { $ps = [int]($r.Veri[0].PasswordState) } catch { $ps = $null }
                if ($null -eq $ps) { $okundu = $false }
                elseif ($ps -ne 0) {
                    # Lenovo WMI dagitim kilavuzu: 1 = acilis, 2 = supervisor, 4 = sabit disk sifresi
                    $bilinen = 0
                    if ($ps -band 2) { $sifreler += T 'guvenlik.sifre_bios_supervisor'; $bilinen = $bilinen -bor 2 }
                    if ($ps -band 1) { $sifreler += T 'guvenlik.sifre_acilis_poweron'; $bilinen = $bilinen -bor 1 }
                    if ($ps -band 4) { $sifreler += T 'guvenlik.sifre_disk_hdd'; $bilinen = $bilinen -bor 4 }
                    $kalan = $ps -band (-bnot $bilinen)
                    if ($kalan -ne 0) { $belirsiz += T 'guvenlik.lenovo_kod' $ps }
                }
            }
            $e = Guv-Cim -Sinif 'Lenovo_BiosSetting' -Namespace 'root\wmi' -ZamanAsimiSn 15
            foreach ($s in $e.Veri) {
                $cur = Guv-Metin $s.CurrentSetting
                if (-not $cur) { continue }
                $parca = $cur.Split(';')[0]
                $i = $parca.IndexOf(',')
                if ($i -lt 1) { continue }
                $ad = $parca.Substring(0, $i).Trim()
                $deger = $parca.Substring($i + 1).Trim()
                if ($ad -match '(?i)absolute|computrace') {
                    $Durum.BiosAbsolute += [pscustomobject]@{ Ad = $ad; Deger = $deger; Kaynak = 'Lenovo' }
                }
            }
        }
        elseif ($u -match 'DELL|ALIENWARE') {
            # Dell Command | Monitor kuruluysa
            $r = Guv-Cim -Sinif 'DCIM_BIOSPassword' -Namespace 'root\dcim\sysman' -ZamanAsimiSn 10
            if ($r.Hata -eq 'izin') { $izinEksik = $true }
            if ($r.Veri.Count -gt 0) {
                $okundu = $true
                foreach ($p in $r.Veri) {
                    $set = $false
                    try { $set = [bool]$p.IsSet } catch { }
                    if (-not $set) { continue }
                    $ad = Guv-Metin $p.AttributeName
                    $al = $ad.ToLowerInvariant()
                    if ($al -match 'admin|setup') { $sifreler += T 'guvenlik.sifre_bios_admin' }
                    elseif ($al -match 'system|poweron') { $sifreler += T 'guvenlik.sifre_acilis_system' }
                    elseif ($al -match 'hdd|disk|drive') { $sifreler += T 'guvenlik.sifre_disk' $ad }
                    elseif ($ad) { $sifreler += T 'guvenlik.sifre_bios' $ad }
                }
            }
            # Yeni Dell modellerinde BIOS'a gomulu WMI saglayicisi (DCM gerekmez)
            if (-not $okundu) {
                $r2 = Guv-Cim -Sinif 'PasswordObject' -Namespace 'root\dcim\sysman\wmisecurity' -ZamanAsimiSn 10
                if ($r2.Hata -eq 'izin') { $izinEksik = $true }
                if ($r2.Veri.Count -gt 0) {
                    $okundu = $true
                    foreach ($p in $r2.Veri) {
                        $set = $false
                        try { $set = ([int]$p.IsPasswordSet -eq 1) } catch { }
                        if (-not $set) { continue }
                        $ad = Guv-Metin $p.NameId
                        $al = $ad.ToLowerInvariant()
                        if ($al -match 'admin') { $sifreler += T 'guvenlik.sifre_bios_admin' }
                        elseif ($al -match 'system') { $sifreler += T 'guvenlik.sifre_acilis_system' }
                        elseif ($ad) { $sifreler += T 'guvenlik.sifre_bios' $ad }
                    }
                }
            }
            $e = Guv-Cim -Sinif 'EnumerationAttribute' -Namespace 'root\dcim\sysman\biosattributes' -ZamanAsimiSn 15
            foreach ($s in $e.Veri) {
                $ad = Guv-Metin $s.AttributeName
                if ($ad -match '(?i)absolute|computrace') {
                    $Durum.BiosAbsolute += [pscustomobject]@{ Ad = $ad; Deger = (Guv-Metin $s.CurrentValue); Kaynak = 'Dell' }
                }
            }
        }
    } catch { }

    if ($sifreler.Count -gt 0) {
        $sifreler = @($sifreler | Select-Object -Unique)
        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger (T 'guvenlik.bios_tanimli' ($sifreler -join ', ')) -Not (T 'guvenlik.bios_tanimli_not')
        Guv-CihazYaz $adim ($sifreler -join ', ')
    } elseif ($belirsiz.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.bios_belirsiz' ($belirsiz -join ', ')) -Not (T 'guvenlik.bios_belirsiz_not')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_belirsiz')
    } elseif ($okundu) {
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.bios_yok')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_tanimli_degil')
    } else {
        $not = ''
        if ($u -match '^HP|HEWLETT|LENOVO|DELL|ALIENWARE') {
            if ($izinEksik -or -not $yonetici) { $not = T 'guvenlik.not_yonetici_ile' }
            elseif ($u -match 'DELL|ALIENWARE') { $not = T 'guvenlik.not_dell_dcm' }
        }
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.bios_okunamadi') -Not $not
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_otomatik_okunamadi')
    }
}

# ---------------------------------------------------------------------
#  2) Absolute / Computrace
# ---------------------------------------------------------------------
function Guv-Absolute {
    param([hashtable]$Durum)
    $adim = 'Absolute/Computrace'
    Write-Bolum 'Absolute / Computrace'
    $izler = @()

    # Calisan surecler
    try {
        foreach ($p in @(Get-Process -Name 'rpcnet', 'rpcnetp', 'AbtSvcHost', 'AbtSvcHost_', 'CTESvc' -ErrorAction SilentlyContinue)) {
            if ($p) { $izler += T 'guvenlik.iz_surec' $p.ProcessName }
        }
    } catch { }

    # Sistem klasorlerindeki dosyalar (32-bit surecte Sysnative ile gercek System32)
    try {
        $sr = $env:SystemRoot
        if (-not $sr) { $sr = 'C:\Windows' }
        $dizinler = @()
        try { if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { $dizinler += (Join-Path $sr 'Sysnative') } } catch { }
        $dizinler += (Join-Path $sr 'System32')
        $dizinler += (Join-Path $sr 'SysWOW64')
        $bulunan = @{}
        foreach ($d in $dizinler) {
            foreach ($f in @('rpcnet.exe', 'rpcnetp.exe', 'rpcnet.dll', 'rpcnetp.dll')) {
                $y = Join-Path $d $f
                try {
                    if (-not $bulunan.ContainsKey($f) -and (Test-Path -LiteralPath $y -PathType Leaf -ErrorAction SilentlyContinue)) {
                        $bulunan[$f] = $true
                        $izler += T 'guvenlik.iz_dosya' ((Split-Path -Leaf $d) + '\' + $f)
                    }
                } catch { }
            }
        }
    } catch { }

    # Hizmetler (kayit defteri; dilden bagimsiz)
    try {
        foreach ($s in (Guv-RegAltAnahtarlar 'SYSTEM\CurrentControlSet\Services')) {
            $sl = ([string]$s).ToLowerInvariant()
            if ($sl -match '^(rpcnet|rpcnetp|ctesvc|abtsvchost_?|absolute.*)$') { $izler += T 'guvenlik.iz_hizmet' ([string]$s) }
        }
    } catch { }

    # Kurulu Absolute klasoru
    try {
        $pfler = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramW6432) | Where-Object { $_ } | Select-Object -Unique
        foreach ($pf in $pfler) {
            $y = Join-Path $pf 'Absolute Software'
            if (Test-Path -LiteralPath $y -PathType Container -ErrorAction SilentlyContinue) { $izler += T 'guvenlik.iz_klasor' $y }
        }
    } catch { }
    $izler = @($izler | Select-Object -Unique)

    # BIOS ayari (uretici WMI; adim 1'de toplandi)
    $etBiosAyari = T 'guvenlik.bios_ayari'
    $biosEtkin = @(); $biosKalici = @(); $biosKapali = @(); $biosPasif = @(); $biosDiger = @()
    foreach ($b in @($Durum.BiosAbsolute)) {
        if (-not $b) { continue }
        $etiket = "$($b.Ad) = $($b.Deger)"
        switch (Guv-AbsoluteDegeri -Ad $b.Ad -Deger $b.Deger) {
            'etkin'      { $biosEtkin += $etiket }
            'kalici'     { $biosKalici += $etiket }
            'kapali'     { $biosKapali += $etiket }
            'pasif'      { $biosPasif += $etiket }
            'bilinmiyor' { $biosDiger += $etiket }
        }
    }
    foreach ($b in @($Durum.BiosAbsolute)) { if ($b) { Write-Satir $etBiosAyari "$($b.Ad): $($b.Deger)" } }

    $bulgu = @(); $notlar = @()
    if ($izler.Count -gt 0) { $bulgu += T 'guvenlik.abs_iz_bulundu'; $notlar += T 'guvenlik.abs_bulunan' ($izler -join ', ') }
    if ($biosEtkin.Count -gt 0) { $bulgu += T 'guvenlik.abs_bios_etkin'; $notlar += ('BIOS: ' + ($biosEtkin -join ', ')) }

    if ($bulgu.Count -gt 0) {
        $notlar += T 'guvenlik.abs_izleniyor_not'
        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger ($bulgu -join ' · ') -Not ($notlar -join ' · ')
        Guv-CihazYaz $adim ($bulgu -join ' · ')
        return
    }

    $sabitNot = T 'guvenlik.abs_sabit_not'
    if ($biosKalici.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.abs_kalici_kapali') -Not ($biosKalici -join ', ')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_abs_kalici')
    } elseif ($biosKapali.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.abs_kapali') -Not (($biosKapali -join ', ') + ' · ' + $sabitNot)
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_abs_kapali')
    } elseif ($biosPasif.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.abs_pasif') -Not (($biosPasif -join ', ') + ' · ' + $sabitNot)
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_abs_pasif')
    } else {
        $n = $sabitNot
        if ($biosDiger.Count -gt 0) { $n = ($etBiosAyari + ': ' + ($biosDiger -join ', ') + ' · ' + $sabitNot) }
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.abs_yok') -Not $n
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_iz_bulunamadi')
    }
}

# ---------------------------------------------------------------------
#  3) Kurumsal kayit (Autopilot / MDM / Entra ID / domain)
# ---------------------------------------------------------------------
function Guv-KurumsalKayit {
    $adim = T 'guvenlik.adim_kurumsal'
    Write-Bolum $adim
    $uyari = @(); $dikkat = @(); $bilgi = @()

    # Autopilot (yerel onbellek)
    try {
        $ap = 'HKLM:\SOFTWARE\Microsoft\Provisioning\Diagnostics\Autopilot'
        $dom = Guv-Metin (Guv-Reg $ap 'CloudAssignedTenantDomain')
        $tid = Guv-Metin (Guv-Reg $ap 'CloudAssignedTenantId')
        if ($tid -match '^[{(]?0{8}-0{4}-0{4}-0{4}-0{12}[)}]?$') { $tid = '' }
        if ($dom) { $uyari += T 'guvenlik.autopilot_kaydi' $dom }
        elseif ($tid) { $uyari += T 'guvenlik.autopilot_kimlik' $tid }
    } catch { }

    # MDM kayitlari
    try {
        # Windows'un kendi yerel ilke kayitlari (her cihazda bulunur, yonetim anlamina gelmez)
        $zararsiz = @('deploy authority', 'cloud authority', 'local authority')
        $mdmAlan = @()
        foreach ($g in (Guv-RegAltAnahtarlar 'SOFTWARE\Microsoft\Enrollments')) {
            if ($g -notmatch '^[{]?[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}[}]?$') { continue }
            $y = 'HKLM:\SOFTWARE\Microsoft\Enrollments\' + $g
            $upn = Guv-Metin (Guv-Reg $y 'UPN')
            $prov = Guv-Metin (Guv-Reg $y 'ProviderID')
            $url = Guv-Metin (Guv-Reg $y 'DiscoveryServiceFullURL')
            $pl = $prov.ToLowerInvariant()
            if ($zararsiz -contains $pl -and -not $upn -and -not $url) { continue }
            if (-not $upn -and -not $prov -and -not $url) { continue }
            if ($upn -or $url -or $pl -eq 'ms dm server' -or $pl -match 'sccm') {
                $etiket = ''
                $ad = Guv-AlanAdi $upn
                if ($ad) { $etiket = $ad }
                elseif ($upn) { $etiket = Guv-Maskele $upn }
                if ($pl -eq 'ms dm server') { $etiket = ($etiket + ' (Intune/MDM)').Trim() }
                elseif ($pl -match 'sccm') { $etiket = ($etiket + ' (Configuration Manager)').Trim() }
                elseif ($prov) { $etiket = ($etiket + " ($prov)").Trim() }
                if (-not $etiket) { $etiket = T 'guvenlik.kurulus_belirtilmemis' }
                $mdmAlan += $etiket
            } else {
                $bilgi += T 'guvenlik.tanimlanamayan_kayit' $prov
            }
        }
        $mdmAlan = @($mdmAlan | Select-Object -Unique)
        if ($mdmAlan.Count -gt 0) { $uyari += T 'guvenlik.mdm_var' ($mdmAlan -join ', ') }
    } catch { }

    # Entra ID (Azure AD) katilimi
    try {
        $kok = 'SYSTEM\CurrentControlSet\Control\CloudDomainJoin'
        $joinler = Guv-RegAltAnahtarlar ($kok + '\JoinInfo')
        if (@($joinler).Count -gt 0) {
            $etiketler = @()
            foreach ($j in $joinler) {
                $y = 'HKLM:\' + $kok + '\JoinInfo\' + $j
                $tid = Guv-Metin (Guv-Reg $y 'TenantId')
                $mail = Guv-Metin (Guv-Reg $y 'UserEmail')
                $et = Guv-AlanAdi $mail
                if (-not $et -and $tid) {
                    $et = Guv-Metin (Guv-Reg ('HKLM:\' + $kok + '\TenantInfo\' + $tid) 'DisplayName')
                }
                if (-not $et -and $tid) { $et = T 'guvenlik.kurulus_kimligi' $tid }
                if ($mail) { Write-Satir (T 'guvenlik.entra_hesabi') (Guv-Maskele $mail) }
                if ($et) { $etiketler += $et }
            }
            $metin = T 'guvenlik.entra_katilmis'
            $etiketler = @($etiketler | Select-Object -Unique)
            if ($etiketler.Count -gt 0) { $metin += ': ' + ($etiketler -join ', ') }
            $dikkat += $metin
        }
    } catch { }

    # Etki alani (domain)
    try {
        $cs = Get-CimGuvenli 'Win32_ComputerSystem' | Select-Object -First 1
        if ($cs -and $cs.PartOfDomain -eq $true) {
            $d = Guv-Metin $cs.Domain
            $dikkat += ((T 'guvenlik.domain_bagli') + $(if ($d) { ": $d" } else { '' }))
        }
    } catch { }

    $sabitNot = T 'guvenlik.kurumsal_sabit_not'
    if ($uyari.Count -gt 0) {
        $n = @()
        if ($dikkat.Count -gt 0) { $n += ($dikkat -join ' · ') }
        $n += T 'guvenlik.kurumsal_uyari_not'
        $n += $sabitNot
        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger ($uyari -join ' · ') -Not ($n -join ' · ')
        Guv-CihazYaz $adim (($uyari + $dikkat) -join ' · ')
    } elseif ($dikkat.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger ($dikkat -join ' · ') -Not ((T 'guvenlik.kurumsal_dikkat_not') + ' ' + $sabitNot)
        Guv-CihazYaz $adim ($dikkat -join ' · ')
    } else {
        $n = $sabitNot
        if ($bilgi.Count -gt 0) { $n = (($bilgi | Select-Object -Unique) -join ' · ') + ' · ' + $sabitNot }
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.kurumsal_yok') -Not $n
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_iz_bulunamadi')
    }
}

# ---------------------------------------------------------------------
#  4) BitLocker / cihaz sifrelemesi
# ---------------------------------------------------------------------
function Guv-BitLockerSonuc {
    # Iki okuma yolunun (WMI / kabuk ozelligi) ortak sonuc satirlari.
    # Tur: 'sifresiz' | 'sifreli' | 'cozuluyor';  Ek: sifreli durum icin ek anahtar ('' | 'guvenlik.bl_suruyor' | 'guvenlik.bl_duraklatilmis')
    param([string]$Tur, [string]$Surucu = '', [string]$EkAnahtar = '')
    $adim = 'BitLocker'
    switch ($Tur) {
        'sifresiz' {
            Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.bl_sifresiz' $Surucu)
            Guv-CihazYaz $adim (T 'guvenlik.cihaz_kapali')
        }
        'sifreli' {
            $ek = ''
            if ($EkAnahtar) { $ek = ' (' + (T $EkAnahtar) + ')' }
            Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger ((T 'guvenlik.bl_sifreli') + $ek) -Not (T 'guvenlik.bl_sifreli_not')
            Guv-CihazYaz $adim ((T 'guvenlik.cihaz_acik') + $ek)
        }
        'cozuluyor' {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.bl_cozuluyor')
            Guv-CihazYaz $adim (T 'guvenlik.cihaz_bl_cozuluyor')
        }
    }
}

function Guv-BitLocker {
    $adim = 'BitLocker'
    Write-Bolum (T 'guvenlik.bolum_bitlocker')
    $sd = $env:SystemDrive
    if (-not $sd -or $sd -notmatch '^[A-Za-z]:$') { $sd = 'C:' }
    $sd = $sd.ToUpperInvariant()

    # Yonetici: Win32_EncryptableVolume (sayisal alanlar)
    if (Guv-Yonetici) {
        $r = Guv-Cim -Sinif 'Win32_EncryptableVolume' -Namespace 'root\CIMV2\Security\MicrosoftVolumeEncryption' -Filtre "DriveLetter='$sd'" -ZamanAsimiSn 15
        if ($r.Veri.Count -gt 0) {
            $v = $r.Veri[0]
            $prot = $null; $conv = $null
            try { if ($null -ne $v.ProtectionStatus) { $prot = [int]$v.ProtectionStatus } } catch { }
            try { if ($null -ne $v.ConversionStatus) { $conv = [int]$v.ConversionStatus } } catch { }
            if ($null -ne $prot -or $null -ne $conv) {
                if ($conv -eq 0 -and $prot -ne 1) {
                    Guv-BitLockerSonuc -Tur 'sifresiz' -Surucu $sd
                    return
                }
                if ($prot -eq 1) {
                    $ek = ''
                    if ($conv -eq 2) { $ek = 'guvenlik.bl_suruyor' } elseif ($conv -eq 4) { $ek = 'guvenlik.bl_duraklatilmis' }
                    Guv-BitLockerSonuc -Tur 'sifreli' -EkAnahtar $ek
                    return
                }
                if ($conv -in 1, 2, 4 -and $prot -eq 0) {
                    Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.bl_koruma_kapali') -Not (T 'guvenlik.bl_koruma_kapali_not')
                    Guv-CihazYaz $adim (T 'guvenlik.cihaz_bl_koruma_kapali')
                    return
                }
                if ($conv -in 3, 5) {
                    Guv-BitLockerSonuc -Tur 'cozuluyor'
                    return
                }
            }
        }
    }

    # Yonetici olmadan: Kabuk ozelligi System.Volume.BitLockerProtection (sayisal, dilden bagimsiz)
    $deger = $null
    try {
        $z = Guv-ZamanAsimli -Sn 10 -Argumanlar @($sd) -Blok {
            param($Surucu)
            try {
                $sh = New-Object -ComObject Shell.Application
                $ns = $sh.NameSpace($Surucu + '\')
                if ($null -eq $ns) { return $null }
                $v = $ns.Self.ExtendedProperty('System.Volume.BitLockerProtection')
                try { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($sh) } catch { }
                return $v
            } catch { return $null }
        }
        if ($z.Tamam -and $z.Sonuc.Count -gt 0 -and $null -ne $z.Sonuc[0]) {
            $deger = [int]$z.Sonuc[0]
        }
    } catch { $deger = $null }

    switch ($deger) {
        2 {
            Guv-BitLockerSonuc -Tur 'sifresiz' -Surucu $sd
            return
        }
        { $_ -in 1, 3, 6 } {
            $ek = ''
            if ($deger -eq 3) { $ek = 'guvenlik.bl_suruyor' }
            Guv-BitLockerSonuc -Tur 'sifreli' -EkAnahtar $ek
            return
        }
        5 {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.bl_askida') -Not (T 'guvenlik.bl_askida_not')
            Guv-CihazYaz $adim (T 'guvenlik.cihaz_bl_askida')
            return
        }
        4 {
            Guv-BitLockerSonuc -Tur 'cozuluyor'
            return
        }
    }
    Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (Guv-OkunamadiMetni 'guvenlik.bl_okunamadi') -Not (T 'guvenlik.bl_okunamadi_not')
    Guv-CihazYaz $adim (T 'guvenlik.cihaz_okunamadi')
}

# ---------------------------------------------------------------------
#  5) TPM
# ---------------------------------------------------------------------
function Guv-Tpm {
    $adim = 'TPM'
    Write-Bolum 'TPM'
    $dikkatMetin = T 'guvenlik.tpm_dikkat'
    $etSurum = T 'guvenlik.tpm_surumu'

    if (Guv-Yonetici) {
        $r = Guv-Cim -Sinif 'Win32_Tpm' -Namespace 'root\CIMV2\Security\MicrosoftTpm' -ZamanAsimiSn 15
        if ($r.Veri.Count -gt 0) {
            $t = $r.Veri[0]
            $acik = $null; $aktif = $null
            try { if ($null -ne $t.IsEnabled_InitialValue) { $acik = [bool]$t.IsEnabled_InitialValue } } catch { }
            try { if ($null -ne $t.IsActivated_InitialValue) { $aktif = [bool]$t.IsActivated_InitialValue } } catch { }
            $surum = ''
            try { $surum = ((Guv-Metin $t.SpecVersion) -split ',')[0].Trim() } catch { }
            $uret = ''
            try { $uret = Guv-Metin $t.ManufacturerIdTxt } catch { }
            if ($surum) { Write-Satir $etSurum $surum }
            if ($uret) { Write-Satir (T 'guvenlik.tpm_ureticisi') $uret }
            $ver = ConvertTo-Sayi $surum
            if ($acik -eq $true -and $aktif -ne $false) {
                if ($null -ne $ver -and $ver -lt 2) {
                    Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger (T 'guvenlik.tpm_eski' $surum)
                } else {
                    Add-Sonuc -Adim $adim -Durum 'IYI' -Deger $(if ($surum) { T 'guvenlik.tpm_etkin_surum' $surum } else { T 'guvenlik.tpm_etkin' })
                }
                Guv-CihazYaz $adim (T 'guvenlik.cihaz_tpm_etkin' $(if ($surum) { $surum } else { T 'guvenlik.cihaz_tpm_var' }))
                return
            }
            if ($acik -eq $false -or $aktif -eq $false) {
                Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger $dikkatMetin -Not (T 'guvenlik.tpm_pasif_not')
                Guv-CihazYaz $adim (T 'guvenlik.cihaz_tpm_pasif')
                return
            }
        } elseif (-not $r.Hata) {
            # Yonetici olarak sorgu basarili ama TPM yok
            $pnpVar = $false
            try {
                foreach ($d in @(Get-CimGuvenli 'Win32_PnPEntity' 'root\cimv2' "PNPClass='SecurityDevices'")) {
                    $ids = (@($d.HardwareID) + @($d.CompatibleID) | Where-Object { $_ }) -join ' '
                    if ($ids -match '(?i)MSFT0101|PNP0C31') { $pnpVar = $true }
                }
            } catch { }
            if (-not $pnpVar) {
                Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger $dikkatMetin -Not (T 'guvenlik.tpm_yok_not')
                Guv-CihazYaz $adim (T 'guvenlik.cihaz_algilanmadi')
                return
            }
        }
    }

    # Yonetici olmadan: Aygit Yoneticisi kaydi (donanim kimlikleri dilden bagimsiz)
    $q = Guv-Cim -Sinif 'Win32_PnPEntity' -Filtre "PNPClass='SecurityDevices'" -ZamanAsimiSn 20
    $bulunan = $null
    foreach ($d in $q.Veri) {
        $ids = (@($d.HardwareID) + @($d.CompatibleID) | Where-Object { $_ }) -join ' '
        $s = $null
        if ($ids -match '(?i)MSFT0101') { $s = '2.0' } elseif ($ids -match '(?i)PNP0C31') { $s = '1.2' }
        if ($s) {
            $hata = $null
            try { $hata = [int]$d.ConfigManagerErrorCode } catch { }
            $bulunan = [pscustomobject]@{ Surum = $s; Hata = $hata }
            if ($hata -eq 0) { break }
        }
    }
    if ($bulunan -and $bulunan.Hata -eq 0) {
        Write-Satir $etSurum $bulunan.Surum
        if ($bulunan.Surum -eq '2.0') {
            Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.tpm20_calisiyor')
        } else {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.tpm12')
        }
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_tpm_calisiyor' $bulunan.Surum)
    } elseif ($bulunan) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.tpm_sorunlu' $bulunan.Surum) -Not (T 'guvenlik.tpm_sorunlu_not')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_tpm_belirsiz' $bulunan.Surum)
    } else {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (Guv-OkunamadiMetni 'guvenlik.tpm_okunamadi') -Not (T 'guvenlik.tpm_okunamadi_not')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_okunamadi')
    }
}

# ---------------------------------------------------------------------
#  6) Secure Boot
# ---------------------------------------------------------------------
function Guv-SecureBoot {
    $adim = 'Secure Boot'
    Write-Bolum 'Secure Boot'
    # Ürün yazilimi turu: 1 = Legacy BIOS, 2 = UEFI (kayit defteri, yonetici gerekmez)
    $fw = $null
    try { $v = Guv-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control' 'PEFirmwareType'; if ($null -ne $v) { $fw = [int]$v } } catch { }

    $durum = ''   # 'acik' / 'kapali' / 'legacy' / '' (bilinmiyor)
    if (Guv-Yonetici) {
        try {
            if (Get-Command Confirm-SecureBootUEFI -ErrorAction SilentlyContinue) {
                try {
                    $c = Confirm-SecureBootUEFI -ErrorAction Stop
                    if ($c -eq $true) { $durum = 'acik' } elseif ($c -eq $false) { $durum = 'kapali' }
                } catch [System.PlatformNotSupportedException] {
                    if ($fw -ne 2) { $durum = 'legacy' }
                } catch { }
            }
        } catch { }
    }
    if (-not $durum) {
        $r = Guv-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State' 'UEFISecureBootEnabled'
        if ($null -ne $r) {
            try { if ([int]$r -eq 1) { $durum = 'acik' } elseif ([int]$r -eq 0) { $durum = 'kapali' } } catch { }
        }
    }
    if ($fw -eq 1 -and $durum -ne 'acik') { $durum = 'legacy' }

    if ($durum -eq 'legacy') {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.sb_legacy') -Not (T 'guvenlik.sb_legacy_not')
        Guv-CihazYaz $adim 'Legacy BIOS'
    } elseif ($durum -eq 'acik') {
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'guvenlik.sb_acik')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_acik')
    } elseif ($durum -eq 'kapali') {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.sb_kapali') -Not (T 'guvenlik.sb_kapali_not')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_kapali')
    } else {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'guvenlik.sb_okunamadi')
        Guv-CihazYaz $adim (T 'guvenlik.cihaz_okunamadi')
    }
}

# ---------------------------------------------------------------------
#  Giris noktasi
# ---------------------------------------------------------------------
function Invoke-GuvenlikKontrolu {
    $ErrorActionPreference = 'Stop'
    $durum = @{ BiosAbsolute = @() }
    $kontroller = @(
        @{ Adim = (T 'guvenlik.adim_bios_sifresi'); Blok = { Guv-BiosSifresi -Durum $durum } },
        @{ Adim = 'Absolute/Computrace';            Blok = { Guv-Absolute -Durum $durum } },
        @{ Adim = (T 'guvenlik.adim_kurumsal');     Blok = { Guv-KurumsalKayit } },
        @{ Adim = 'BitLocker';                      Blok = { Guv-BitLocker } },
        @{ Adim = 'TPM';                            Blok = { Guv-Tpm } },
        @{ Adim = 'Secure Boot';                    Blok = { Guv-SecureBoot } }
    )
    foreach ($k in $kontroller) {
        try {
            $null = & $k.Blok
        } catch [System.Management.Automation.PipelineStoppedException] {
            throw
        } catch {
            try { Add-Sonuc -Adim $k.Adim -Durum 'BILGI' -Deger (T 'guvenlik.tamamlanamadi' $k.Adim) -Not (Get-KisaHata $_) } catch { }
        }
    }
}
