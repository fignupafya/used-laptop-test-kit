# =====================================================================
#  saglik_gecmisi.ps1  -  Donanim hata gecmisi (Sistem olay gunlugu) ve
#                         Aygit Yoneticisi'nde arizali gorunen aygitlar
#  Dilden bagimsiz: yalnizca saglayici adi + olay kimligi + sayisal/yapisal
#  olay alanlari kullanilir; olay mesaj metni hicbir zaman ayristirilmaz.
#  Yonetici yetkisi gerektirmez. Soru sormaz (OtoTest ile uyumlu).
#  Windows PowerShell 5.1 uyumlu. UTF-8 BOM ile kaydedilmelidir.
# =====================================================================
#
#  Kullanilan olaylar (System gunlugu):
#    Microsoft-Windows-WER-SystemErrorReporting / BugCheck 1001 : mavi ekran sonrasi yeniden baslama
#    Microsoft-Windows-Kernel-Power 41 : temiz kapanmadan yeniden baslama
#        (BugcheckCode <> 0 ise cokme; PowerButtonTimestamp / LongPowerButtonPressDetected ise guc tusu)
#    Microsoft-Windows-WHEA-Logger : saglayici bildirimine gore
#        olumcul / duzeltilemeyen (Hata duzeyi): 1,16,18,20,22,24,26,40,42,44,46,48
#        duzeltilmis (Uyari duzeyi)            : 2,17,19,21,23,25,27,28,41,43,45,47,49
#        (29 ve digerleri belirsiz -> degerlendirmeye alinmaz)
#    disk 7 (bozuk blok), disk 51 (sayfalama sirasinda hata), disk 153 (G/C yeniden denendi)
#    stornvme / storahci / iaStor* 129 (aygit sifirlama)
#    Ntfs 55 (dosya sistemi bozulmasi; yalnizca sistem surucusu)
# =====================================================================

function Sgl-Tarih {
    param($Zaman)
    if ($null -eq $Zaman) { return '-' }
    try { return ([datetime]$Zaman).ToString('dd.MM.yyyy', [Globalization.CultureInfo]::InvariantCulture) } catch { return '-' }
}

function Sgl-SonZaman {
    param($Olaylar)
    $s = $null
    foreach ($o in @($Olaylar)) {
        if ($null -eq $o -or $null -eq $o.Zaman) { continue }
        if ($null -eq $s -or $o.Zaman -gt $s) { $s = $o.Zaman }
    }
    return $s
}

function Sgl-GunIcinde {
    # Son $Gun gun icindeki olay sayisi
    param($Olaylar, [int]$Gun)
    $sinir = (Get-Date).AddDays(-$Gun)
    $n = 0
    foreach ($o in @($Olaylar)) {
        if ($null -eq $o -or $null -eq $o.Zaman) { continue }
        if ($o.Zaman -ge $sinir) { $n++ }
    }
    return $n
}

function Sgl-Ozellik {
    # Olay ozelligini guvenle dondurur (yoksa $null)
    param($Olay, [int]$Sira)
    try {
        $p = @($Olay.Ozellik)
        if ($p.Count -gt $Sira) { return $p[$Sira] }
    } catch { }
    return $null
}

# ---------------------------------------------------------------------
#  Olay gunlugu okuma (ayri calisma alaninda, zaman asimli)
# ---------------------------------------------------------------------
function Sgl-OlaylariOku {
    param([int]$Gun = 180, [int]$ZamanAsimiSn = 20)

    $ms = [int64]$Gun * 86400000
    $zf = "TimeCreated[timediff(@SystemTime) <= $ms]"
    $wheaCiddi = '(EventID=1 or EventID=16 or EventID=18 or EventID=20 or EventID=22 or EventID=24 or EventID=26 or EventID=40 or EventID=42 or EventID=44 or EventID=46 or EventID=48)'
    $wheaDuz   = '(EventID=2 or EventID=17 or EventID=19 or EventID=21 or EventID=23 or EventID=25 or EventID=27 or EventID=28 or EventID=41 or EventID=43 or EventID=45 or EventID=47 or EventID=49)'
    $sorgular = @(
        [pscustomobject]@{ Ad = 'Cokme';     Azami = 200; Ozellik = $true;  XPath = "*[System[Provider[@Name='Microsoft-Windows-WER-SystemErrorReporting' or @Name='BugCheck'] and (EventID=1001) and $zf]]" }
        [pscustomobject]@{ Ad = 'KP41';      Azami = 500; Ozellik = $true;  XPath = "*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and (EventID=41) and $zf]]" }
        [pscustomobject]@{ Ad = 'WheaCiddi'; Azami = 200; Ozellik = $false; XPath = "*[System[Provider[@Name='Microsoft-Windows-WHEA-Logger'] and $wheaCiddi and $zf]]" }
        [pscustomobject]@{ Ad = 'WheaDuz';   Azami = 999; Ozellik = $false; XPath = "*[System[Provider[@Name='Microsoft-Windows-WHEA-Logger'] and $wheaDuz and $zf]]" }
        [pscustomobject]@{ Ad = 'Disk';      Azami = 500; Ozellik = $true;  XPath = "*[System[Provider[@Name='disk'] and (EventID=7 or EventID=51 or EventID=153) and $zf]]" }
        [pscustomobject]@{ Ad = 'Depolama';  Azami = 500; Ozellik = $false; XPath = "*[System[Provider[@Name='stornvme' or @Name='storahci' or @Name='iaStorAC' or @Name='iaStorA' or @Name='iaStorAVC' or @Name='iaStorV'] and (EventID=129) and $zf]]" }
        [pscustomobject]@{ Ad = 'Ntfs';      Azami = 200; Ozellik = $true;  XPath = "*[System[Provider[@Name='Ntfs'] and (EventID=55) and $zf]]" }
    )

    $blok = {
        param([object[]]$Sorgular)
        $sonuc = @{ Eski = $null; Kume = @{}; Hatalar = @() }
        $lt = [System.Diagnostics.Eventing.Reader.PathType]::LogName
        # Gunlukteki en eski kayit
        try {
            $q = New-Object System.Diagnostics.Eventing.Reader.EventLogQuery('System', $lt, '*')
            $r = New-Object System.Diagnostics.Eventing.Reader.EventLogReader($q)
            try {
                $e = $r.ReadEvent()
                if ($e) { try { $sonuc.Eski = $e.TimeCreated } finally { $e.Dispose() } }
            } finally { $r.Dispose() }
        } catch { $sonuc.Hatalar += ('Eski:' + $_.Exception.GetType().Name) }

        foreach ($s in $Sorgular) {
            $liste = New-Object System.Collections.ArrayList
            $tamam = $true
            try {
                $q = New-Object System.Diagnostics.Eventing.Reader.EventLogQuery('System', $lt, [string]$s.XPath)
                $q.ReverseDirection = $true
                $r = New-Object System.Diagnostics.Eventing.Reader.EventLogReader($q)
                try {
                    while ($liste.Count -lt [int]$s.Azami) {
                        $e = $r.ReadEvent()
                        if ($null -eq $e) { break }
                        try {
                            $p = @()
                            if ($s.Ozellik) { try { $p = @($e.Properties | ForEach-Object { $_.Value }) } catch { $p = @() } }
                            $v = 0
                            try { if ($null -ne $e.Version) { $v = [int]$e.Version } } catch { }
                            [void]$liste.Add([pscustomobject]@{
                                Id        = [int]$e.Id
                                Saglayici = [string]$e.ProviderName
                                Zaman     = $e.TimeCreated
                                Surum     = $v
                                Ozellik   = $p
                            })
                        } finally { $e.Dispose() }
                    }
                } finally { $r.Dispose() }
            } catch {
                $tamam = $false
                $sonuc.Hatalar += ([string]$s.Ad + ':' + $_.Exception.GetType().Name)
            }
            $sonuc.Kume[[string]$s.Ad] = [pscustomobject]@{ Olaylar = $liste.ToArray(); Tamam = $tamam; Sinirda = ($liste.Count -ge [int]$s.Azami) }
        }
        return $sonuc
    }

    $veri = [pscustomobject]@{ Durum = 'hata'; Eski = $null; Kume = @{}; Hatalar = @() }
    $rs = $null; $ps = $null; $bitti = $false
    try {
        $rs = [runspacefactory]::CreateRunspace()
        $rs.Open()
        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($blok.ToString()).AddArgument($sorgular)
        $as = $ps.BeginInvoke()
        $sw = [Diagnostics.Stopwatch]::StartNew()
        while (-not $as.IsCompleted -and $sw.Elapsed.TotalSeconds -lt $ZamanAsimiSn) {
            [void]$as.AsyncWaitHandle.WaitOne(250)
        }
        if ($as.IsCompleted) {
            $bitti = $true
            $cikti = @($ps.EndInvoke($as))
            $h = $null
            foreach ($c in $cikti) {
                $b = $c
                try { if ($null -ne $c -and $c -isnot [hashtable]) { $b = $c.psobject.BaseObject } } catch { }
                if ($b -is [hashtable]) { $h = $b; break }
            }
            if ($h) {
                $veri.Durum = 'tamam'
                $veri.Eski = $h.Eski
                $veri.Kume = $h.Kume
                $veri.Hatalar = @($h.Hatalar)
            }
        } else {
            $veri.Durum = 'zamanasimi'
            try { [void]$ps.BeginStop($null, $null) } catch { }
        }
    } catch {
        $veri.Durum = 'hata'
    } finally {
        if ($bitti) {
            try { if ($ps) { $ps.Dispose() } } catch { }
            try { if ($rs) { $rs.Dispose() } } catch { }
        }
    }
    return $veri
}

function Sgl-DahiliDiskler {
    # Dahili disk numaralari (Harddisk<N>). Belirlenemezse $null.
    $h = @{}
    $ok = $false
    try {
        $dl = @(Get-CimInstance -Namespace 'root\Microsoft\Windows\Storage' -ClassName 'MSFT_Disk' -OperationTimeoutSec 15 -ErrorAction Stop)
        foreach ($d in $dl) {
            if ($null -eq $d.Number) { continue }
            # 1 SCSI, 2 ATAPI, 3 ATA, 8 RAID, 10 SAS, 11 SATA, 17 NVMe  (7 USB, 12 SD, 13 MMC, 14/15 sanal: dahil degil)
            if (@(1, 2, 3, 8, 10, 11, 17) -contains [int]$d.BusType) { $h[[int]$d.Number] = $true }
        }
        if ($dl.Count -gt 0) { $ok = $true }
    } catch { }
    if (-not $ok) {
        try {
            $dl = @(Get-CimInstance -ClassName 'Win32_DiskDrive' -OperationTimeoutSec 15 -ErrorAction Stop)
            foreach ($d in $dl) {
                if ($null -eq $d.Index) { continue }
                if ([string]$d.InterfaceType -match 'USB|1394') { continue }
                if ([string]$d.PNPDeviceID -match '^(USBSTOR|SD)\\') { continue }
                if ([string]$d.MediaType -match 'Removable|External') { continue }
                $h[[int]$d.Index] = $true
            }
            if ($dl.Count -gt 0) { $ok = $true }
        } catch { }
    }
    if ($ok) { return $h }
    return $null
}

# ---------------------------------------------------------------------
#  A) Donanim hata gecmisi
# ---------------------------------------------------------------------
function Sgl-HataGecmisiDegerlendir {
    param($Veri, $DahiliDiskler, [string]$SistemSurucusu = 'C:', $KurulumTarihi = $null)
    $adim = 'Donanım hata geçmişi'
    $tr = [Globalization.CultureInfo]::InvariantCulture

    if ($Veri.Durum -eq 'zamanasimi') {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Olay kayıtları zamanında okunamadı; bu kontrol yapılamadı' -Not 'Windows olay günlüğü hizmeti yanıt vermedi.'
        return
    }
    $kume = $Veri.Kume
    if ($Veri.Durum -ne 'tamam' -or $null -eq $kume) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Olay kayıtları okunamadı; bu kontrol yapılamadı'
        return
    }
    $adlar = @('Cokme', 'KP41', 'WheaCiddi', 'WheaDuz', 'Disk', 'Depolama', 'Ntfs')
    $okunan = 0
    $eksik = $false
    foreach ($a in $adlar) {
        if ($kume.ContainsKey($a) -and $kume[$a].Tamam) { $okunan++ } else { $eksik = $true }
    }
    if ($okunan -eq 0) {
        $erisim = (@($Veri.Hatalar) -join ' ') -match 'Unauthorized'
        if ($erisim) {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Olay kayıtları okunamadı (erişim izni yok); bu kontrol yapılamadı'
        } else {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Olay kayıtları okunamadı; bu kontrol yapılamadı'
        }
        return
    }
    function Sgl-K { param([string]$A) if ($kume.ContainsKey($A) -and $kume[$A].Tamam) { return @($kume[$A].Olaylar | Where-Object { $null -ne $_ }) } return @() }
    function Sgl-Sinir { param([string]$A) return ($kume.ContainsKey($A) -and [bool]$kume[$A].Sinirda) }

    # --- Kayit gecmisi derinligi ---
    $simdi = Get-Date
    $kapsamGun = $null
    if ($Veri.Eski) { try { $kapsamGun = [int][Math]::Floor(($simdi - [datetime]$Veri.Eski).TotalDays) } catch { } }
    $kisaGecmis = ($null -ne $kapsamGun -and $kapsamGun -lt 14)
    if ($Veri.Eski) {
        $t = (Sgl-Tarih $Veri.Eski) + ' tarihinden beri'
        if ($null -ne $kapsamGun) { $t += " ($kapsamGun gün)" }
        Write-Satir 'Kayıt geçmişi' $t
    }
    if ($KurulumTarihi) { Write-Satir 'Windows kurulumu' ((Sgl-Tarih $KurulumTarihi) + ' (kurulum veya sürüm yükseltmesi)') }

    # --- Mavi ekran: WER 1001 + (eslesen 1001'i olmayan) Kernel-Power 41 BugcheckCode ---
    $cokmeler = New-Object System.Collections.ArrayList
    foreach ($o in (Sgl-K 'Cokme')) {
        $kod = ''
        $p0 = Sgl-Ozellik $o 0
        if ($p0 -and ([string]$p0) -match '^\s*0x([0-9a-fA-F]{1,16})') {
            try { $kod = '0x' + ([Convert]::ToUInt64($Matches[1], 16)).ToString('X8', $tr) } catch { $kod = '' }
        }
        [void]$cokmeler.Add([pscustomobject]@{ Zaman = $o.Zaman; Kod = $kod })
    }
    $werZamanlar = @($cokmeler | ForEach-Object { $_.Zaman })
    $kpDuz = New-Object System.Collections.ArrayList     # cokme olmayan 41
    $kpTus = 0
    $kpYalin = New-Object System.Collections.ArrayList   # guc tusu / cokme izi olmayan 41
    foreach ($o in (Sgl-K 'KP41')) {
        $bc = [uint64]0; $pbt = [uint64]0; $uzun = $false
        try { $v = Sgl-Ozellik $o 0; if ($null -ne $v) { $bc = [uint64]$v } } catch { }
        if ($o.Surum -ge 2) { try { $v = Sgl-Ozellik $o 6; if ($null -ne $v) { $pbt = [uint64]$v } } catch { } }
        if ($o.Surum -ge 8) { try { $v = Sgl-Ozellik $o 15; if ($null -ne $v) { $uzun = [bool]$v } } catch { } }
        if ($bc -ne 0) {
            $eslesen = $false
            foreach ($wz in $werZamanlar) {
                if ($null -ne $wz -and $null -ne $o.Zaman -and [Math]::Abs(($wz - $o.Zaman).TotalMinutes) -le 30) { $eslesen = $true; break }
            }
            if (-not $eslesen) { [void]$cokmeler.Add([pscustomobject]@{ Zaman = $o.Zaman; Kod = ('0x' + $bc.ToString('X8', $tr)) }) }
            continue
        }
        [void]$kpDuz.Add($o)
        if ($pbt -ne 0 -or $uzun) { $kpTus++ } else { [void]$kpYalin.Add($o) }
    }

    # --- WHEA ---
    $wheaCiddi = @(Sgl-K 'WheaCiddi')
    $wheaDuz = @(Sgl-K 'WheaDuz')

    # --- Disk olaylari: yalnizca dahili disklere ait olanlar ---
    $bozukBlok = New-Object System.Collections.ArrayList
    $erisim = New-Object System.Collections.ArrayList
    $harici = 0
    foreach ($o in (Sgl-K 'Disk')) {
        $no = $null
        foreach ($p in @($o.Ozellik)) {
            if ($p -is [string] -and $p -match '\\Harddisk(\d+)\\') { $no = [int]$Matches[1]; break }
        }
        $dahili = $false
        if ($null -eq $DahiliDiskler) { $dahili = $true }   # belirlenemedi: hepsi sayilir, sonuc BILGI ile sinirli
        elseif ($null -ne $no -and $DahiliDiskler.ContainsKey($no)) { $dahili = $true }
        if (-not $dahili) { $harici++; continue }
        if ($o.Id -eq 7) { [void]$bozukBlok.Add($o) } else { [void]$erisim.Add($o) }
    }
    foreach ($o in (Sgl-K 'Depolama')) { [void]$erisim.Add($o) }
    $ntfs = New-Object System.Collections.ArrayList
    $sd = ([string]$SistemSurucusu).TrimEnd('\').ToUpperInvariant()
    foreach ($o in (Sgl-K 'Ntfs')) {
        $p0 = Sgl-Ozellik $o 0
        if ($p0 -and ([string]$p0).Trim().TrimEnd('\').ToUpperInvariant() -eq $sd) { [void]$ntfs.Add($o) }
    }

    # --- Satirlar ve durumlar ---
    $satirlar = New-Object System.Collections.ArrayList
    $nedenU = @(); $nedenD = @(); $notlar = @()

    # 1) Mavi ekran
    $c90 = Sgl-GunIcinde $cokmeler 90
    $cTop = $cokmeler.Count
    $dC = 'IYI'
    if ($c90 -ge 1) { $dC = 'UYARI'; $nedenU += "Son 90 günde $c90 mavi ekran (sistem çökmesi) kaydı" }
    elseif ($cTop -ge 2) { $dC = 'DIKKAT'; $nedenD += "Son 180 günde $cTop mavi ekran (sistem çökmesi) kaydı" }
    elseif ($cTop -eq 1) { $dC = 'BILGI' }
    if ($cTop -gt 0) {
        $son = $cokmeler | Sort-Object Zaman -Descending | Select-Object -First 1
        $n = 'Mavi ekran sürücü veya donanım kaynaklı olabilir; son çökme ' + (Sgl-Tarih $son.Zaman)
        if ($son.Kod) { $n += " (kod $($son.Kod))" }
        $notlar += $n
    }
    [void]$satirlar.Add([pscustomobject]@{ Ad = 'Mavi ekran (sistem çökmesi)'; Sayi = $cTop; Sinir = (Sgl-Sinir 'Cokme'); Son = (Sgl-SonZaman $cokmeler); Durum = $dC })

    # 2) Olumcul / duzeltilemeyen WHEA
    $w90 = Sgl-GunIcinde $wheaCiddi 90
    $dW = 'IYI'
    if ($w90 -ge 1) { $dW = 'UYARI'; $nedenU += "$w90 ölümcül donanım hatası kaydı (WHEA, son 90 gün)" }
    elseif ($wheaCiddi.Count -ge 1) { $dW = 'DIKKAT'; $nedenD += "$($wheaCiddi.Count) ölümcül donanım hatası kaydı (WHEA, 90 günden eski)" }
    [void]$satirlar.Add([pscustomobject]@{ Ad = 'Ölümcül donanım hatası (WHEA)'; Sayi = $wheaCiddi.Count; Sinir = (Sgl-Sinir 'WheaCiddi'); Son = (Sgl-SonZaman $wheaCiddi); Durum = $dW })

    # 3) Duzeltilmis WHEA (yalnizca bilgi)
    $dWd = 'IYI'
    if ($wheaDuz.Count -gt 0) { $dWd = 'BILGI'; $notlar += 'Düzeltilmiş donanım uyarıları çoğu cihazda görülebilir; tek başına sorun göstermez' }
    [void]$satirlar.Add([pscustomobject]@{ Ad = 'Düzeltilmiş donanım uyarısı (WHEA)'; Sayi = $wheaDuz.Count; Sinir = (Sgl-Sinir 'WheaDuz'); Son = (Sgl-SonZaman $wheaDuz); Durum = $dWd })

    # 4) Beklenmeyen kapanma
    $k30 = Sgl-GunIcinde $kpYalin 30
    $dK = 'IYI'
    if ($k30 -ge 10) { $dK = 'DIKKAT'; $nedenD += "Son 30 günde $k30 beklenmeyen kapanma" }
    elseif ($kpDuz.Count -gt 0) { $dK = 'BILGI' }
    if ($kpDuz.Count -gt 0) {
        $n = 'Beklenmeyen kapanma kaydı; güç tuşuna basılı tutarak kapatma, pilin tamamen bitmesi veya donma sonrası da oluşur'
        if ($kpTus -gt 0) { $n += " ($kpTus tanesinde güç tuşu kullanılmış)" }
        $notlar += $n
    }
    [void]$satirlar.Add([pscustomobject]@{ Ad = 'Beklenmeyen kapanma'; Sayi = $kpDuz.Count; Sinir = (Sgl-Sinir 'KP41'); Son = (Sgl-SonZaman $kpDuz); Durum = $dK })

    # 5) Dahili diskte bozuk blok
    $dB = 'IYI'
    if ($bozukBlok.Count -ge 3 -and $null -ne $DahiliDiskler) { $dB = 'DIKKAT'; $nedenD += "Dahili diskte $($bozukBlok.Count) bozuk blok kaydı" }
    elseif ($bozukBlok.Count -gt 0) { $dB = 'BILGI' }
    $bbAd = 'Disk bozuk blok (dahili disk)'
    if ($null -eq $DahiliDiskler) { $bbAd = 'Disk bozuk blok (tüm diskler)'; if ($bozukBlok.Count -gt 0) { $notlar += 'Disk kayıtlarının hangi diske ait olduğu belirlenemedi (USB bellekler de dahil olabilir)' } }
    [void]$satirlar.Add([pscustomobject]@{ Ad = $bbAd; Sayi = $bozukBlok.Count; Sinir = (Sgl-Sinir 'Disk'); Son = (Sgl-SonZaman $bozukBlok); Durum = $dB })

    # 6) Dosya sistemi bozulmasi (sistem surucusu)
    $dN = 'IYI'
    if ($ntfs.Count -ge 3) { $dN = 'DIKKAT'; $nedenD += "$sd sürücüsünde $($ntfs.Count) dosya sistemi bozulması kaydı" }
    elseif ($ntfs.Count -gt 0) { $dN = 'BILGI' }
    [void]$satirlar.Add([pscustomobject]@{ Ad = "Dosya sistemi bozulması ($sd)"; Sayi = $ntfs.Count; Sinir = (Sgl-Sinir 'Ntfs'); Son = (Sgl-SonZaman $ntfs); Durum = $dN })

    # 7) Disk erisim yeniden denemesi / sifirlama (yalnizca bilgi)
    $dE = 'IYI'
    if ($erisim.Count -gt 0) { $dE = 'BILGI' }
    [void]$satirlar.Add([pscustomobject]@{ Ad = 'Disk erişimi yeniden deneme/sıfırlama'; Sayi = $erisim.Count; Sinir = ((Sgl-Sinir 'Disk') -or (Sgl-Sinir 'Depolama')); Son = (Sgl-SonZaman $erisim); Durum = $dE })
    if ($harici -gt 0) { $notlar += "Harici/çıkarılabilir disklere ait $harici kayıt değerlendirmeye alınmadı" }

    # --- Tablo ---
    $gen = Get-KonsolGenislik
    $adG = 40
    $tarihVar = ($gen -ge 80)
    Write-Host ''
    $bas = '    ' + 'Kategori'.PadRight($adG) + 'Son 180 gün'.PadRight(13)
    if ($tarihVar) { $bas += 'Son kayıt'.PadRight(12) }
    $bas += 'Durum'
    Write-Renkli $bas 'DarkGray'
    foreach ($s in $satirlar) {
        $ad = [string]$s.Ad
        if ($ad.Length -gt ($adG - 1)) { $ad = $ad.Substring(0, $adG - 2) + '…' }
        $sayi = [string]$s.Sayi
        if ($s.Sinir) { $sayi += '+' }
        $renk = 'White'
        if ($s.Sayi -eq 0) { $renk = 'DarkGray' }
        Write-Renkli ('    ' + $ad.PadRight($adG)) $renk -AyniSatir
        Write-Renkli ($sayi.PadRight(13)) $renk -AyniSatir
        if ($tarihVar) { Write-Renkli ((Sgl-Tarih $s.Son).PadRight(12)) $renk -AyniSatir }
        $rb = Get-RozetBilgi $s.Durum
        Write-Renkli ('[ ' + ([string]$rb.Metin).PadRight(7) + ' ]') $rb.Renk
    }
    Write-Host ''

    # --- Sonuc ---
    if ($kisaGecmis) { $notlar += 'Kayıt geçmişi kısa (Windows yeni kurulmuş veya kayıtlar temizlenmiş olabilir); bu kontrol sınırlı bilgi verir' }
    if ($eksik) { $notlar += 'Bazı kayıt türleri okunamadı' }
    if ($Veri.Eski) { $notlar += ('Kayıtlar ' + (Sgl-Tarih $Veri.Eski) + ' tarihinden beri') }
    $not = ($notlar -join ' · ')

    if ($nedenU.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger (($nedenU + $nedenD) -join '; ') -Not $not
    } elseif ($nedenD.Count -gt 0) {
        Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger ($nedenD -join '; ') -Not $not
    } elseif ($kisaGecmis) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Ciddi hata kaydı yok; ancak kayıt geçmişi kısa' -Not $not
    } elseif ($eksik) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Okunabilen kayıtlarda donanım kaynaklı ciddi hata yok' -Not $not
    } else {
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger 'Kayıtlarda donanım kaynaklı ciddi hata yok' -Not $not
    }
}

function Invoke-DonanimHataGecmisi {
    Write-Renkli '    Windows olay kayıtları inceleniyor (son 180 gün)...' 'DarkGray'
    $veri = Sgl-OlaylariOku -Gun 180 -ZamanAsimiSn 20
    $dahili = $null
    $kurulum = $null
    if ($veri.Durum -eq 'tamam') {
        $dahili = Sgl-DahiliDiskler
        try {
            $os = Get-CimGuvenli 'Win32_OperatingSystem' -ZamanAsimiSn 10 | Select-Object -First 1
            if ($os -and $os.InstallDate -is [datetime]) { $kurulum = $os.InstallDate }
        } catch { }
    }
    $sd = [string]$env:SystemDrive
    if (-not $sd) { $sd = 'C:' }
    Sgl-HataGecmisiDegerlendir -Veri $veri -DahiliDiskler $dahili -SistemSurucusu $sd -KurulumTarihi $kurulum
}

# ---------------------------------------------------------------------
#  B) Aygit Yoneticisi: arizali gorunen aygitlar
# ---------------------------------------------------------------------
function Sgl-SinifAdi {
    param([string]$Sinif)
    $h = @{
        'Camera' = 'Kamera'; 'Image' = 'Kamera'; 'AudioEndpoint' = 'Ses'; 'MEDIA' = 'Ses'; 'Net' = 'Ağ'
        'USB' = 'USB'; 'USBDevice' = 'USB'; 'HIDClass' = 'Giriş aygıtı'; 'Bluetooth' = 'Bluetooth'
        'Display' = 'Ekran kartı'; 'Monitor' = 'Ekran'; 'DiskDrive' = 'Disk'; 'Biometric' = 'Parmak izi / biyometrik'
        'Keyboard' = 'Klavye'; 'Mouse' = 'Fare / touchpad'; 'Battery' = 'Batarya'; 'System' = 'Sistem aygıtı'
        'SCSIAdapter' = 'Depolama denetleyicisi'; 'HDC' = 'Depolama denetleyicisi'; 'Sensor' = 'Sensör'
        'SmartCardReader' = 'Kart okuyucu'; 'SDHost' = 'SD kart okuyucu'; 'Ports' = 'Bağlantı noktası'
        'Firmware' = 'Ürün yazılımı'; 'Processor' = 'İşlemci'; 'SecurityDevices' = 'Güvenlik aygıtı (TPM)'
        'UCM' = 'USB-C'; 'UcmCx' = 'USB-C'; 'Modem' = 'Modem'; 'Infrared' = 'Kızılötesi'; 'Proximity' = 'NFC'
        'MTD' = 'Bellek aygıtı'; 'Computer' = 'Bilgisayar'; 'Volume' = 'Birim'; 'CDROM' = 'Optik sürücü'
    }
    if ($Sinif -and $h.ContainsKey($Sinif)) { return $h[$Sinif] }
    if ($Sinif) { return $Sinif }
    return 'Diğer'
}

function Sgl-KodAciklama {
    param([int]$Kod)
    switch ($Kod) {
        1  { return 'Aygıt doğru yapılandırılmamış' }
        3  { return 'Aygıt sürücüsü bozuk olabilir veya sistem kaynağı yetersiz' }
        10 { return 'Aygıt başlatılamıyor (sürücü veya donanım sorunu olabilir)' }
        12 { return 'Aygıt için yeterli boş kaynak yok (kaynak çakışması)' }
        19 { return 'Aygıtın yapılandırma bilgileri eksik veya bozuk' }
        31 { return 'Aygıt düzgün çalışmıyor; sürücüsü yüklenemedi' }
        38 { return 'Sürücünün önceki örneği hâlâ bellekte olduğu için sürücü yüklenemedi' }
        39 { return 'Sürücü bozuk veya eksik olabilir' }
        43 { return 'Aygıt sorun bildirdiği için Windows tarafından durduruldu (çoğu zaman donanım veya kablo arızası)' }
        52 { return 'Sürücünün dijital imzası doğrulanamadı' }
    }
    return "Hata kodu $Kod"
}

function Sgl-YazilimAygitiMi {
    # Sanal / yazilim aygitlari ve eslestirilmis cihaz profilleri: degerlendirmeye alinmaz
    param($Aygit)
    $id = ([string]$Aygit.PNPDeviceID).ToUpperInvariant()
    $ad = [string]$Aygit.Name
    $sinif = [string]$Aygit.PNPClass
    if ($id -match '^(ROOT|SWD|SW|UMB|HTREE|BTHENUM|BTHLE|BTHLEDEVICE|BTHHFENUM|TSBUS|RDPBUS|PRINTENUM|WPDBUSENUMROOT|STORAGE\\VOLUME|VMBUS|ACPI_HAL|COMPOSITEBUS|\{)') { return $true }
    if ($id -match '^BTH\\MS_') { return $true }
    if (@('SoftwareDevice', 'SoftwareComponent', 'Extension', 'Printer', 'PrintQueue', 'WSDPrintDevice', 'WPD', 'LegacyDriver', 'Volume', 'VolumeSnapshot', 'SoftwareDevices') -contains $sinif) { return $true }
    if ([regex]::IsMatch($ad, 'virtual|sanal|vpn|hyper-v|vmware|virtualbox|wan miniport|kernel debug|hata ayıklama|wi-fi direct|teredo|isatap|6to4|ip-https|tap-windows|wireguard|openvpn|npcap|loopback|geri döngü|remote desktop|uzak masaüstü', 'IgnoreCase, CultureInvariant')) { return $true }
    return $false
}

function Sgl-AygitDegerlendir {
    param($Aygitlar)
    $adim = 'Aygıt Yöneticisi'
    if ($null -eq $Aygitlar) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Aygıt listesi okunamadı; bu kontrol yapılamadı' -Not 'Aygıt Yöneticisi (devmgmt.msc) elle açılarak bakılabilir.'
        return
    }
    $isaretKod = @(1, 3, 10, 12, 19, 31, 38, 39, 43)
    $agirKod = @(10, 43)
    $fizikselSinif = @('Camera', 'Image', 'AudioEndpoint', 'MEDIA', 'Net', 'USB', 'USBDevice', 'HIDClass', 'Bluetooth', 'Display', 'DiskDrive', 'Biometric', 'Keyboard', 'Mouse', 'Battery')
    $sorunlu = New-Object System.Collections.ArrayList
    $devreDisi = 0; $imzasiz = 0
    foreach ($a in @($Aygitlar)) {
        if ($null -eq $a) { continue }
        try { if ($a.Present -eq $false) { continue } } catch { }
        $kod = 0
        try { $kod = [int]$a.ConfigManagerErrorCode } catch { continue }
        if ($kod -eq 0) { continue }
        if (Sgl-YazilimAygitiMi $a) { continue }
        if ($kod -in 22, 29) { $devreDisi++; continue }
        if ($kod -eq 52) { $imzasiz++; continue }
        if ($isaretKod -notcontains $kod) { continue }   # 28 surucu yok, 45 bagli degil, 24, 14, 18, 21, 37, 47 ... : donanim arizasi gostermez
        $sinif = [string]$a.PNPClass
        $ad = ([string]$a.Name).Trim()
        if (-not $ad) { $ad = ([string]$a.Description).Trim() }
        if (-not $ad) { $ad = [string]$a.PNPDeviceID }
        $agir = (($agirKod -contains $kod) -and ($fizikselSinif -contains $sinif))
        [void]$sorunlu.Add([pscustomobject]@{ Sinif = (Sgl-SinifAdi $sinif); Ad = $ad; Kod = $kod; Agir = $agir })
    }

    $ekNot = @()
    if ($devreDisi -gt 0) { $ekNot += "Devre dışı bırakılmış aygıt: $devreDisi" }
    if ($imzasiz -gt 0) { $ekNot += "Sürücü imzası doğrulanamayan aygıt: $imzasiz" }

    if ($sorunlu.Count -eq 0) {
        Add-Sonuc -Adim $adim -Durum 'IYI' -Deger 'Arızalı görünen aygıt yok' -Not ($ekNot -join ' · ')
        return
    }

    Write-Renkli '    Sorunlu görünen aygıtlar:' 'Gray'
    foreach ($s in ($sorunlu | Sort-Object @{ Expression = { -not $_.Agir } }, Sinif)) {
        $renk = 'Yellow'
        if ($s.Agir) { $renk = 'Red' }
        Write-Renkli ('    • ' + $s.Sinif + ' – ' + $s.Ad + ' (kod ' + $s.Kod + ')') $renk
        Write-Renkli ('      ' + (Sgl-KodAciklama $s.Kod)) 'DarkGray'
    }
    $agirlar = @($sorunlu | Where-Object { $_.Agir })
    $ozet = @($sorunlu | Sort-Object @{ Expression = { -not $_.Agir } } | ForEach-Object { $_.Sinif + ' (' + $_.Ad + ', kod ' + $_.Kod + ')' })
    $ekNot = @("Aygıt Yöneticisi'nden (devmgmt.msc) ayrıntı görülebilir; yeniden başlatma veya sürücü kurulumu sonrası düzeliyorsa sorun sürücü kaynaklıdır") + $ekNot
    if ($agirlar.Count -gt 0) {
        $deger = 'Arızalı görünen aygıt: ' + ($ozet -join '; ')
        Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger $deger -Not ($ekNot -join ' · ')
    } else {
        $deger = 'Sorun bildiren aygıt: ' + ($ozet -join '; ')
        Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger $deger -Not ($ekNot -join ' · ')
    }
}

function Invoke-AygitHatalari {
    $liste = $null
    try {
        $liste = @(Get-CimInstance -ClassName 'Win32_PnPEntity' -Filter 'ConfigManagerErrorCode <> 0' -OperationTimeoutSec 20 -ErrorAction Stop)
    } catch {
        $liste = $null
    }
    Sgl-AygitDegerlendir -Aygitlar $liste
}
