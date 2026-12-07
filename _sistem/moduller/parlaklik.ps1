# =====================================================================
#  parlaklik.ps1  -  Ekran parlaklik testi (etkilesimli)
#  root\wmi WmiMonitorBrightness / WmiMonitorBrightnessMethods kullanilir.
#  Dahili ekran olmayan veya surucusu desteklemeyen cihazlarda kullanici
#  klavye tuslariyla elle dener. Ozgun parlaklik her durumda geri yuklenir.
# =====================================================================

function Get-ParlaklikBilgisi {
    # Doner: $null (yazilimla degistirilemiyor) veya Mevcut, Seviyeler, Yontem, Ad
    $durumlar = @(Get-CimGuvenli 'WmiMonitorBrightness' 'root\wmi' -ZamanAsimiSn 8 | Where-Object { $null -ne $_ -and $_.Active -ne $false })
    if ($durumlar.Count -eq 0) { return $null }
    $yontemler = @(Get-CimGuvenli 'WmiMonitorBrightnessMethods' 'root\wmi' -ZamanAsimiSn 8 | Where-Object { $null -ne $_ -and $_.Active -ne $false })
    if ($yontemler.Count -eq 0) { return $null }
    foreach ($d in $durumlar) {
        $y = $yontemler | Where-Object { $_.InstanceName -eq $d.InstanceName } | Select-Object -First 1
        if (-not $y -and $durumlar.Count -eq 1 -and $yontemler.Count -eq 1) { $y = $yontemler[0] }
        if (-not $y) { continue }
        $mevcut = $null
        try { $mevcut = [int]$d.CurrentBrightness } catch { }
        if ($null -eq $mevcut -or $mevcut -lt 0 -or $mevcut -gt 100) { continue }
        $sev = @()
        try { $sev = @($d.Level | ForEach-Object { [int]$_ } | Where-Object { $_ -ge 0 -and $_ -le 100 } | Sort-Object -Unique) } catch { $sev = @() }
        if ($sev.Count -lt 2) { $sev = @(0..100) }
        return [pscustomobject]@{ Mevcut = $mevcut; Seviyeler = $sev; Yontem = $y; Ad = [string]$d.InstanceName }
    }
    return $null
}

function Get-ParlaklikDegeri {
    # Belirtilen ekranin anlik parlaklik degeri; okunamazsa $null
    param([string]$Ad)
    foreach ($d in @(Get-CimGuvenli 'WmiMonitorBrightness' 'root\wmi' -ZamanAsimiSn 5)) {
        if ($null -eq $d) { continue }
        if (-not $Ad -or $d.InstanceName -eq $Ad) { try { return [int]$d.CurrentBrightness } catch { return $null } }
    }
    return $null
}

function Set-ParlaklikSeviyesi {
    # Doner: $true / $false
    param($Yontem, [int]$Seviye)
    if ($Seviye -lt 0) { $Seviye = 0 }
    if ($Seviye -gt 100) { $Seviye = 100 }
    try {
        $null = Invoke-CimMethod -InputObject $Yontem -MethodName 'WmiSetBrightness' -Arguments @{ Timeout = [uint32]1; Brightness = [byte]$Seviye } -OperationTimeoutSec 5 -ErrorAction Stop
        return $true
    } catch { return $false }
}

function Get-YakinSeviye {
    param([int[]]$Seviyeler, [int]$Hedef)
    $en = $Hedef; $fark = 999
    foreach ($s in $Seviyeler) {
        $f = [Math]::Abs($s - $Hedef)
        if ($f -lt $fark) { $fark = $f; $en = $s }
    }
    return $en
}

function Invoke-ParlaklikTaramasi {
    # Parlakligi en dusukten en yuksege adim adim degistirir; sonunda ozgun seviyeye dondurur.
    # Doner: Basarili (en az bir seviye ayarlandi ve degisim okundu), GeriYuklendi, Ozgun
    param($Bilgi)
    $sonuc = [pscustomobject]@{ Basarili = $false; GeriYuklendi = $false; Ozgun = $Bilgi.Mevcut }
    $ozgun = [int]$Bilgi.Mevcut
    $adimlar = @(0, 10, 25, 50, 75, 100 | ForEach-Object { Get-YakinSeviye -Seviyeler $Bilgi.Seviyeler -Hedef $_ } | Select-Object -Unique)
    $ayarlandi = 0
    $degisimGoruldu = $false
    $okunabildi = $false
    try {
        Write-Renkli ('    ' + (T 'parlaklik.tarama_etiket')) 'DarkGray' -AyniSatir
        foreach ($s in $adimlar) {
            Write-Renkli (' ' + (T 'parlaklik.yuzde' ([string]$s))) 'White' -AyniSatir
            if (Set-ParlaklikSeviyesi -Yontem $Bilgi.Yontem -Seviye $s) {
                $ayarlandi++
                Start-Sleep -Milliseconds 300
                $oku = Get-ParlaklikDegeri -Ad $Bilgi.Ad
                if ($null -ne $oku) { $okunabildi = $true; if ($oku -ne $ozgun) { $degisimGoruldu = $true } }
                Start-Sleep -Milliseconds 900
            } else {
                Write-Renkli (T 'parlaklik.ayarlanamadi') 'DarkGray' -AyniSatir
                Start-Sleep -Milliseconds 200
            }
        }
        Write-Renkli ''
    } finally {
        # Her durumda (Ctrl+C dahil) ozgun parlakliga don
        $geri = Set-ParlaklikSeviyesi -Yontem $Bilgi.Yontem -Seviye $ozgun
        Start-Sleep -Milliseconds 400
        $oku = Get-ParlaklikDegeri -Ad $Bilgi.Ad
        if ($null -ne $oku -and [Math]::Abs($oku - $ozgun) -gt 1) {
            Start-Sleep -Milliseconds 400
            $geri = Set-ParlaklikSeviyesi -Yontem $Bilgi.Yontem -Seviye $ozgun
            Start-Sleep -Milliseconds 400
            $oku = Get-ParlaklikDegeri -Ad $Bilgi.Ad
        }
        $sonuc.GeriYuklendi = ($geri -and ($null -eq $oku -or [Math]::Abs($oku - $ozgun) -le 1))
    }
    $sonuc.Basarili = ($ayarlandi -gt 0 -and ($degisimGoruldu -or -not $okunabildi))
    return $sonuc
}

function Invoke-ParlaklikTesti {
    # Adim: T 'parlaklik.adim'. -TestTarama yalnizca gelistirme icindir (otomatik modda taramayi calistirir).
    param([switch]$TestTarama)
    $adim = T 'parlaklik.adim'
    $elleMesaj = T 'parlaklik.elle'
    $bilgi = $null
    try { $bilgi = Get-ParlaklikBilgisi } catch { $bilgi = $null }

    if ($global:TT.Otomatik) {
        if (-not $bilgi) { Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger $elleMesaj; return }
        if (-not $TestTarama) {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T 'parlaklik.oto_ayarlanabiliyor' ([string]$bilgi.Mevcut))
            return
        }
        $t = Invoke-ParlaklikTaramasi -Bilgi $bilgi
        $g = T $(if ($t.GeriYuklendi) { 'parlaklik.geri_tamam' } else { 'parlaklik.geri_hata' }) ([string]$t.Ozgun)
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger (T $(if ($t.Basarili) { 'parlaklik.tarama_basarili' } else { 'parlaklik.tarama_basarisiz' }) $g)
        return
    }

    $tarandi = $false
    if ($bilgi) {
        Write-Satir (T 'parlaklik.simdiki') (T 'parlaklik.yuzde' ([string]$bilgi.Mevcut))
        Write-Host ''
        Write-Talimat @((T 'parlaklik.talimat_tarama1'), (T 'parlaklik.talimat_tarama2'))
        Wait-Enter (T 'parlaklik.hazir')
        $t = Invoke-ParlaklikTaramasi -Bilgi $bilgi
        if ($t.Basarili) {
            $tarandi = $true
            if ($t.GeriYuklendi) { Write-Not (T 'parlaklik.geri_tamam_not' ([string]$t.Ozgun)) }
            else { Write-Rozet 'BILGI' (T 'parlaklik.geri_hata_not' ([string]$t.Ozgun)) }
        } else {
            Write-Rozet 'BILGI' $elleMesaj
        }
    } else {
        Write-Rozet 'BILGI' $elleMesaj
    }

    Write-Host ''
    Write-Talimat @((T 'parlaklik.talimat_tus1'), (T 'parlaklik.talimat_tus2'))
    $c = Read-EH (T 'parlaklik.soru')
    switch ($c) {
        'E' {
            if ($tarandi) { Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'parlaklik.iyi_tarama') }
            else { Add-Sonuc -Adim $adim -Durum 'IYI' -Deger (T 'parlaklik.iyi_tus') }
        }
        'H' {
            $not = Read-Metin (T 'parlaklik.not_soru')
            Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger (T 'parlaklik.uyari') -Not $not
        }
        default {
            if ($tarandi) { Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger (T 'parlaklik.atlandi') }
            else { Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger $elleMesaj }
        }
    }
}
