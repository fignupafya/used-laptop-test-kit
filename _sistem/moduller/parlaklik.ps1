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
        Write-Renkli '    Parlaklık:' 'DarkGray' -AyniSatir
        foreach ($s in $adimlar) {
            Write-Renkli (" %$s") 'White' -AyniSatir
            if (Set-ParlaklikSeviyesi -Yontem $Bilgi.Yontem -Seviye $s) {
                $ayarlandi++
                Start-Sleep -Milliseconds 300
                $oku = Get-ParlaklikDegeri -Ad $Bilgi.Ad
                if ($null -ne $oku) { $okunabildi = $true; if ($oku -ne $ozgun) { $degisimGoruldu = $true } }
                Start-Sleep -Milliseconds 900
            } else {
                Write-Renkli '(ayarlanamadı)' 'DarkGray' -AyniSatir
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
    # Adim: 'Ekran parlaklığı'. -TestTarama yalnizca gelistirme icindir (otomatik modda taramayi calistirir).
    param([switch]$TestTarama)
    $adim = 'Ekran parlaklığı'
    $elleMesaj = 'Parlaklık bu cihazda yazılımla değiştirilemiyor; klavyedeki parlaklık tuşlarıyla elle deneyin'
    $bilgi = $null
    try { $bilgi = Get-ParlaklikBilgisi } catch { $bilgi = $null }

    if ($global:TT.Otomatik) {
        if (-not $bilgi) { Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger $elleMesaj; return }
        if (-not $TestTarama) {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger "Parlaklık yazılımla ayarlanabiliyor (şu an %$($bilgi.Mevcut)); görsel kontrol etkileşimli modda yapılır"
            return
        }
        $t = Invoke-ParlaklikTaramasi -Bilgi $bilgi
        $g = $(if ($t.GeriYuklendi) { "eski seviyeye (%$($t.Ozgun)) döndürüldü" } else { "eski seviyeye (%$($t.Ozgun)) döndürülemedi" })
        if ($t.Basarili) { Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger "Parlaklık yazılımla değiştirildi ve $g" }
        else { Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger "Parlaklık yazılımla değiştirilemedi; $g" }
        return
    }

    $tarandi = $false
    if ($bilgi) {
        Write-Satir 'Şu anki parlaklık' ("%" + $bilgi.Mevcut)
        Write-Host ''
        Write-Talimat @(
            'Ekrana bak: parlaklık en düşükten en yükseğe değişecek; titreme, renk değişimi veya bir seviyede sönme olursa not et.',
            'Test yaklaşık 8 saniye sürer; sonunda parlaklık eski seviyesine döner.')
        Wait-Enter 'Hazır olunca Enter''a bas...'
        $t = Invoke-ParlaklikTaramasi -Bilgi $bilgi
        if ($t.Basarili) {
            $tarandi = $true
            if ($t.GeriYuklendi) { Write-Not "Parlaklık eski seviyesine (%$($t.Ozgun)) döndürüldü." }
            else { Write-Rozet 'BILGI' "Parlaklık eski seviyesine (%$($t.Ozgun)) döndürülemedi; klavyedeki tuşlarla ayarlayabilirsin." }
        } else {
            Write-Rozet 'BILGI' $elleMesaj
        }
    } else {
        Write-Rozet 'BILGI' $elleMesaj
    }

    Write-Host ''
    Write-Talimat @(
        'Klavyedeki parlaklık tuşlarını (genelde Fn + güneş simgeli tuşlar) birkaç kez dene; parlaklık her basışta değişmeli.',
        'En düşük ve en yüksek seviyede titreme, renk kayması veya ekranın sönmesi olmamalı.')
    $c = Read-EH 'Parlaklık her seviyede düzgün değişti mi?'
    switch ($c) {
        'E' {
            if ($tarandi) { Add-Sonuc -Adim $adim -Durum 'IYI' -Deger 'Parlaklık her seviyede düzgün değişti' }
            else { Add-Sonuc -Adim $adim -Durum 'IYI' -Deger 'Parlaklık tuşlarla düzgün değişti (yazılımla ayarlanamıyor)' }
        }
        'H' {
            $not = Read-Metin 'Kısa not (ne gözlendi?)'
            Add-Sonuc -Adim $adim -Durum 'UYARI' -Deger 'Parlaklık değişiminde sorun bildirildi' -Not $not
        }
        default {
            if ($tarandi) { Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger 'Ekran parlaklığı – kullanıcı tarafından atlandı' }
            else { Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger $elleMesaj }
        }
    }
}
