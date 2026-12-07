# =====================================================================
#  batarya.ps1  -  Batarya sagligi (powercfg XML raporu + WMI yedegi)
#  Dilden bagimsiz: powercfg /batteryreport /xml ve root\wmi sayisal alanlari.
# =====================================================================

function Get-AdaptorDurumu {
    # Doner: $true (adaptor takili), $false (pilden), $null (bilinmiyor)
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $ps = [System.Windows.Forms.SystemInformation]::PowerStatus
        if ([string]$ps.PowerLineStatus -eq 'Online')  { return $true }
        if ([string]$ps.PowerLineStatus -eq 'Offline') { return $false }
    } catch { }
    try {
        $b = Get-CimGuvenli 'Win32_Battery' | Select-Object -First 1
        if ($b) { return ([int]$b.BatteryStatus -in 2, 3, 6, 7, 8, 9, 11) }
    } catch { }
    return $null
}

function Get-GecerliMw {
    # root\wmi BatteryStatus mW / mWh / mV degerleri: 0x80000000 (bilinmiyor) ve olagan disi degerler -> $null
    param($Deger, [double]$Azami = 500000)
    if ($null -eq $Deger) { return $null }
    try {
        $d = [double]$Deger
        if ($d -lt 0 -or $d -ge 2147483648.0 -or $d -gt $Azami) { return $null }
        return $d
    } catch { return $null }
}

function Get-SarjDurumu {
    # Anlik sarj durumu (birden fazla bataryada hizlar toplanir).
    # Doner: Var, AC ($true/$false/$null), Sarj, Desarj, SarjW, DesarjW, Yuzde, Kaynak
    $r = [pscustomobject]@{ Var = $false; AC = $null; Sarj = $false; Desarj = $false; SarjW = $null; DesarjW = $null; Yuzde = $null; Kaynak = '' }
    $st = @(Get-CimGuvenli 'BatteryStatus' 'root\wmi' -ZamanAsimiSn 8)
    $st = @($st | Where-Object { $null -ne $_ -and $_.Active -ne $false })
    if ($st.Count -gt 0) {
        $r.Var = $true
        $r.Kaynak = 'BatteryStatus'
        $sarjToplam = 0.0; $sarjVar = $false
        $desToplam = 0.0; $desVar = $false
        $kalanToplam = 0.0; $kalanVar = $false
        foreach ($s in $st) {
            if ($s.PowerOnline -eq $true) { $r.AC = $true } elseif ($s.PowerOnline -eq $false -and $null -eq $r.AC) { $r.AC = $false }
            if ($s.Charging -eq $true) { $r.Sarj = $true }
            if ($s.Discharging -eq $true) { $r.Desarj = $true }
            $c = Get-GecerliMw $s.ChargeRate
            if ($null -ne $c) { $sarjToplam += $c; $sarjVar = $true }
            $dr = Get-GecerliMw $s.DischargeRate
            if ($null -ne $dr) { $desToplam += $dr; $desVar = $true }
            $k = Get-GecerliMw $s.RemainingCapacity 1000000
            if ($null -ne $k) { $kalanToplam += $k; $kalanVar = $true }
        }
        if ($sarjVar -and $sarjToplam -gt 0) { $r.SarjW = $sarjToplam / 1000.0 }
        if ($desVar -and $desToplam -gt 0) { $r.DesarjW = $desToplam / 1000.0 }
        # Yuzde: kalan / tam sarj kapasitesi (root\wmi), olmazsa Win32_Battery
        if ($kalanVar) {
            try {
                $fc = 0.0
                foreach ($f in @(Get-CimGuvenli 'BatteryFullChargedCapacity' 'root\wmi' -ZamanAsimiSn 8)) { $v = Get-GecerliMw $f.FullChargedCapacity 1000000; if ($null -ne $v) { $fc += $v } }
                if ($fc -gt 0) { $y = [Math]::Round(($kalanToplam / $fc) * 100.0, 0); if ($y -ge 0 -and $y -le 105) { $r.Yuzde = [int][Math]::Min(100, $y) } }
            } catch { }
        }
    }
    if ($null -eq $r.Yuzde) {
        foreach ($b in @(Get-CimGuvenli 'Win32_Battery' -ZamanAsimiSn 8)) {
            $r.Var = $true
            if ($null -ne $b.EstimatedChargeRemaining) { $v = [int]$b.EstimatedChargeRemaining; if ($v -ge 0 -and $v -le 100) { $r.Yuzde = $v; break } }
        }
    }
    if ($null -eq $r.AC) { $r.AC = Get-AdaptorDurumu }
    if ($r.Sarj -and $r.AC -ne $true) { $r.AC = $true }
    return $r
}

function Format-Watt {
    param($W)
    if ($null -eq $W) { return '?' }
    return ((Format-Sayi $W 1) + ' W')
}

function Get-SarjDurumMetni {
    param($S)
    if ($S.Sarj) {
        if ($null -ne $S.SarjW) { return ('Şarj oluyor: ' + (Format-Watt $S.SarjW)) }
        return 'Şarj oluyor (şarj gücü bildirilmiyor)'
    }
    if ($S.AC -eq $true) { return 'Adaptör takılı, şarj olmuyor (pil dolu veya şarj sınırı/koruma modu açık)' }
    if ($S.Desarj -or $S.AC -eq $false) {
        if ($null -ne $S.DesarjW) { return ('Pilden çalışıyor: ' + (Format-Watt $S.DesarjW) + ' tüketim') }
        return 'Pilden çalışıyor'
    }
    return ''
}

function Invoke-SarjTesti {
    # Etkilesimli adaptor / sarj testi (Adim: 'Şarj testi'). Otomatik modda calismaz.
    $adim = 'Şarj testi'
    if ($global:TT.Otomatik) {
        Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger 'Şarj testi – otomatik modda yapılmaz (adaptörü takıp çıkarmak gerekir)'
        return
    }
    $s0 = Get-SarjDurumu
    if (-not $s0.Var) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Batarya algılanmadı; şarj testi yapılmadı'
        return
    }
    $durumTxt = Get-SarjDurumMetni $s0
    if ($durumTxt) { Write-Satir 'Şu anki durum' $durumTxt }
    if ($null -ne $s0.Yuzde) { Write-Satir 'Şarj seviyesi' ("%" + $s0.Yuzde) }
    Write-Host ''

    $parcalar = @()    # @{ D = durum; T = metin; N = not }

    # --- 1) Adaptor takili: sarj algilaniyor mu? ---
    if ($s0.AC -ne $true) {
        Write-Talimat @('Şarj adaptörünü prize ve laptopa tak.', 'Takınca aşağıdaki soruya "E" ile cevap ver; şarjın başlaması birkaç saniye sürebilir.')
        $c = Read-EH 'Adaptörü taktın mı?'
        if ($c -ne 'E') {
            Add-Sonuc -Adim $adim -Durum 'ATLANDI' -Deger 'Şarj testi – adaptör takılmadı / kullanıcı tarafından atlandı'
            return
        }
    } else {
        Write-Not 'Adaptör takılı görünüyor; şarj ölçülüyor...'
    }

    Write-Renkli '    Şarj algılanması bekleniyor (en fazla 20 sn) ' 'DarkGray' -AyniSatir
    $acGoruldu = $false; $sarjGoruldu = $false; $enYuksekW = $null; $sonYuzde = $s0.Yuzde
    $sarjSayac = 0
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($sw.Elapsed.TotalSeconds -lt 20) {
        $s = Get-SarjDurumu
        if ($null -ne $s.Yuzde) { $sonYuzde = $s.Yuzde }
        if ($s.AC -eq $true) { $acGoruldu = $true }
        if ($s.Sarj) {
            $sarjGoruldu = $true; $acGoruldu = $true
            if ($null -ne $s.SarjW) {
                $sarjSayac++
                if ($null -eq $enYuksekW -or $s.SarjW -gt $enYuksekW) { $enYuksekW = $s.SarjW }
            }
        }
        Write-Renkli '.' 'DarkGray' -AyniSatir
        # Sarj gucu en az 3 olcumde okunduysa yeterli; adaptor gorulup sarj yoksa 10 sn bekle (pil dolu olabilir)
        if ($sarjSayac -ge 3) { break }
        if ($acGoruldu -and -not $sarjGoruldu -and $sw.Elapsed.TotalSeconds -ge 10) { break }
        if ($sarjGoruldu -and $null -eq $enYuksekW -and $sw.Elapsed.TotalSeconds -ge 10) { break }
        Start-Sleep -Milliseconds 2000
    }
    Write-Renkli ''

    if (-not $acGoruldu) {
        $parcalar += @{ D = 'UYARI'; T = 'Adaptör takılıyken şarj algılanmadı'; N = 'Adaptör, kablo, priz veya şarj girişi kontrol edilmeli; başka bir prizle tekrar denenebilir.' }
    } elseif ($sarjGoruldu -and $null -ne $enYuksekW) {
        if ($enYuksekW -lt 10 -and $null -ne $sonYuzde -and $sonYuzde -lt 80) {
            $parcalar += @{ D = 'DIKKAT'; T = ('Şarj gücü düşük: ' + (Format-Watt $enYuksekW)); N = "Şarj seviyesi %$sonYuzde iken 10 W altı şarj; düşük güçlü / uyumsuz adaptör, yıpranmış kablo veya şarj girişi olabilir." }
        } else {
            $n = ''
            if ($enYuksekW -lt 10 -and $null -ne $sonYuzde) { $n = "Pil %$sonYuzde dolu; dolmaya yakın pillerde şarj gücü doğal olarak azalır." }
            $parcalar += @{ D = 'IYI'; T = ('Adaptör algılandı, şarj oluyor: ' + (Format-Watt $enYuksekW)); N = $n }
        }
    } elseif ($sarjGoruldu) {
        $parcalar += @{ D = 'IYI'; T = 'Adaptör algılandı, şarj oluyor (şarj gücü bildirilmiyor)'; N = '' }
    } else {
        if ($null -ne $sonYuzde -and $sonYuzde -ge 95) {
            $parcalar += @{ D = 'BILGI'; T = 'Adaptör algılandı; pil dolu olduğu için şarj hızı ölçülemedi'; N = '' }
        } elseif ($null -ne $sonYuzde -and $sonYuzde -lt 40) {
            $parcalar += @{ D = 'DIKKAT'; T = "Adaptör algılandı ama pil %$sonYuzde iken şarj başlamadı"; N = 'Pil koruma / şarj sınırı ayarı açık olabilir; ayar kapalıyken de şarj olmuyorsa batarya veya şarj devresi kontrol edilmeli.' }
        } else {
            $yz = $(if ($null -ne $sonYuzde) { " (pil %$sonYuzde)" } else { '' })
            $parcalar += @{ D = 'BILGI'; T = "Adaptör algılandı, şarj olmuyor$yz"; N = 'Pil koruma / şarj sınırı ayarı açık olabilir (bazı üreticilerde %60–80''de durur); bu durumda normaldir.' }
        }
    }

    # --- 2) Adaptor cikarilinca pile geciyor mu? ---
    if ($acGoruldu) {
        Write-Host ''
        Write-Talimat @('Şimdi şarj adaptörünü laptoptan çıkar.', 'Çıkarınca aşağıdaki soruya "E" ile cevap ver.')
        $c = Read-EH 'Adaptörü çıkardın mı?'
        if ($c -eq 'E') {
            Write-Renkli '    Pile geçiş bekleniyor (en fazla 15 sn) ' 'DarkGray' -AyniSatir
            $pileGecti = $false; $desW = $null
            $sw = [Diagnostics.Stopwatch]::StartNew()
            while ($sw.Elapsed.TotalSeconds -lt 15) {
                $s = Get-SarjDurumu
                if ($s.AC -eq $false -or ($s.Desarj -and -not $s.Sarj)) {
                    $pileGecti = $true
                    if ($null -ne $s.DesarjW) { $desW = $s.DesarjW; break }
                }
                Write-Renkli '.' 'DarkGray' -AyniSatir
                # Pile gecis goruldu ama tuketim henuz bildirilmediyse birkac olcum daha bekle
                if ($pileGecti -and $sw.Elapsed.TotalSeconds -ge 8) { break }
                Start-Sleep -Milliseconds 2000
            }
            Write-Renkli ''
            if ($pileGecti) {
                $t = 'adaptör çıkarılınca pile geçti, cihaz çalışmaya devam etti'
                if ($null -ne $desW) { $t += ' (' + (Format-Watt $desW) + ' tüketim)' }
                $parcalar += @{ D = 'IYI'; T = $t; N = '' }
            } else {
                $parcalar += @{ D = 'UYARI'; T = 'Adaptör çıkarılınca pile geçiş algılanmadı'; N = 'Adaptörün gerçekten çıkarıldığından emin ol; pil bağlantısı veya algılama sorunu olabilir.' }
            }
            if ($pileGecti) {
                Write-Host ''
                Wait-Enter 'Adaptörü tekrar tak ve Enter''a bas...'
            }
        } else {
            Write-Not 'Adaptörü çıkarma adımı atlandı.'
        }
    }

    # --- Tek sonuc: en olumsuz durum + tum parcalar ---
    $durum = 'BILGI'; $enSira = 99
    foreach ($p in $parcalar) {
        $sira = (Get-RozetBilgi $p.D).Sira
        if ($sira -lt $enSira) { $enSira = $sira; $durum = $p.D }
    }
    $deger = (@($parcalar | ForEach-Object { $_.T }) -join ' · ')
    if ($deger) { try { $deger = $deger.Substring(0, 1).ToUpper([Globalization.CultureInfo]::GetCultureInfo('tr-TR')) + $deger.Substring(1) } catch { } }
    $not = (@($parcalar | Where-Object { $_.N } | ForEach-Object { $_.N }) -join ' · ')
    Add-Sonuc -Adim $adim -Durum $durum -Deger $deger -Not $not
}

function Get-XmlMetin {
    param($Dugum, [string]$Ad)
    try {
        $v = $Dugum.$Ad
        if ($v -is [System.Xml.XmlElement]) { return [string]$v.InnerText }
        return [string]$v
    } catch { return '' }
}

function Invoke-Batarya {
    $adim = 'Batarya'
    $rd = $global:TT.RaporDizini

    $wmiBat = @(Get-CimGuvenli 'Win32_Battery')

    # --- powercfg raporlari (rapor klasoru yoksa XML gecici klasore) ---
    $bataryalar = @()
    $htmlYol = $null
    $geciciDizin = $null
    try { $geciciDizin = [IO.Path]::GetTempPath() } catch { }
    $xmlYol = $null
    if ($rd) {
        $htmlYol = Join-Path $rd 'battery-report.html'
        $xmlYol  = Join-Path $rd 'battery-report.xml'
    } elseif ($geciciDizin) {
        $xmlYol = Join-Path $geciciDizin ('tt_battery_' + $PID + '.xml')
    }
    if ($xmlYol) {
        Write-Renkli '    powercfg ile batarya raporu oluşturuluyor...' 'DarkGray'
        if ($htmlYol) {
            $null = Invoke-Yerel -Komut 'powercfg.exe' -Argumanlar @('/batteryreport', '/output', $htmlYol) -ZamanAsimiSn 60
            if (Test-Path -LiteralPath $htmlYol) { Add-Ek 'Batarya raporu (powercfg)' 'battery-report.html' }
        }
        $null = Invoke-Yerel -Komut 'powercfg.exe' -Argumanlar @('/batteryreport', '/xml', '/output', $xmlYol) -ZamanAsimiSn 60
        if (Test-Path -LiteralPath $xmlYol) {
            try {
                $x = New-Object System.Xml.XmlDocument
                $x.XmlResolver = $null
                $x.Load($xmlYol)
                foreach ($b in @($x.SelectNodes("//*[local-name()='Batteries']/*[local-name()='Battery']"))) {
                    if ($null -eq $b) { continue }
                    $tas = ConvertTo-Sayi (Get-XmlMetin $b 'DesignCapacity')
                    $tam = ConvertTo-Sayi (Get-XmlMetin $b 'FullChargeCapacity')
                    $goreli = (Get-XmlMetin $b 'RelativeCapacity')
                    $bataryalar += [pscustomobject]@{
                        Ad      = ((Get-XmlMetin $b 'Manufacturer') + ' ' + (Get-XmlMetin $b 'Id')).Trim()
                        Tasarim = $(if ($null -ne $tas) { $tas } else { 0 })
                        Tam     = $(if ($null -ne $tam) { $tam } else { 0 })
                        Dongu   = (Get-XmlMetin $b 'CycleCount').Trim()
                        Birim   = $(if ($goreli -match '^(1|true)$') { '' } else { 'mWh' })
                        Kaynak  = 'powercfg'
                    }
                }
            } catch { }
            try { Remove-Item -LiteralPath $xmlYol -Force -ErrorAction SilentlyContinue } catch { }
        }
    }

    # --- WMI yedegi (root\wmi) — InstanceName ile eslestirilir ---
    if (@($bataryalar | Where-Object { $_.Tasarim -gt 0 -and $_.Tam -gt 0 }).Count -eq 0) {
        try {
            $st = @(Get-CimGuvenli 'BatteryStaticData' 'root\wmi')
            $fc = @(Get-CimGuvenli 'BatteryFullChargedCapacity' 'root\wmi')
            $cc = @(Get-CimGuvenli 'BatteryCycleCount' 'root\wmi')
            if ($st.Count -gt 0) {
                $bataryalar = @()
                for ($i = 0; $i -lt $st.Count; $i++) {
                    $s = $st[$i]
                    $f = $fc | Where-Object { $_.InstanceName -eq $s.InstanceName } | Select-Object -First 1
                    $c = $cc | Where-Object { $_.InstanceName -eq $s.InstanceName } | Select-Object -First 1
                    if (-not $f -and $st.Count -eq $fc.Count) { $f = $fc[$i] }
                    if (-not $c -and $st.Count -eq $cc.Count) { $c = $cc[$i] }
                    $bataryalar += [pscustomobject]@{
                        Ad      = (([string]$s.ManufactureName + ' ' + [string]$s.DeviceName).Trim())
                        Tasarim = [double]$s.DesignedCapacity
                        Tam     = $(if ($f) { [double]$f.FullChargedCapacity } else { 0 })
                        Dongu   = $(if ($c) { [string]$c.CycleCount } else { '' })
                        Birim   = 'mWh'
                        Kaynak  = 'WMI'
                    }
                }
            }
        } catch { }
    }

    if ($bataryalar.Count -eq 0 -and $wmiBat.Count -eq 0) {
        $tas = Get-Tasinabilir
        $m = 'Batarya algılanmadı (masaüstü sistem veya batarya takılı değil)'
        if ($tas -eq $true) {
            Add-Sonuc -Adim $adim -Durum 'DIKKAT' -Deger 'Batarya algılanmadı' -Not 'Taşınabilir bir cihaz için beklenmez; batarya çıkarılmış veya bağlantısı kopuk olabilir.'
        } else {
            Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger $m
        }
        Set-Cihaz 'Batarya' 'algılanmadı'
        return
    }

    # --- Anlik sarj / adaptor ---
    try {
        $sarj = $null
        foreach ($b in $wmiBat) { if ($null -ne $b.EstimatedChargeRemaining) { $sarj = [int]$b.EstimatedChargeRemaining; break } }
        $ac = Get-AdaptorDurumu
        $acTxt = 'bilinmiyor'
        if ($ac -eq $true) { $acTxt = 'adaptör takılı' } elseif ($ac -eq $false) { $acTxt = 'pilden çalışıyor' }
        $sTxt = 'Şarj: ' + $(if ($null -ne $sarj) { "%$sarj" } else { '?' }) + " · $acTxt"
        Write-Satir 'Anlık durum' $sTxt
        Set-Cihaz 'Batarya anlık' $sTxt
    } catch { }

    # --- Anlik sarj / tuketim gucu (root\wmi BatteryStatus) ---
    try {
        $sd = Get-SarjDurumu
        $sdTxt = Get-SarjDurumMetni $sd
        if ($sdTxt) {
            $sdNot = ''
            if ($sd.Sarj -and $null -ne $sd.SarjW -and $null -ne $sd.Yuzde -and $sd.Yuzde -ge 80) { $sdNot = 'Dolmaya yakın pillerde şarj gücü doğal olarak azalır.' }
            Add-Sonuc -Adim 'Şarj durumu' -Durum 'BILGI' -Deger $sdTxt -Not $sdNot
            Set-Cihaz 'Şarj durumu' $sdTxt
        }
    } catch { }

    if ($bataryalar.Count -eq 0) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Batarya var, ancak kapasite bilgisi okunamadı' -Not 'Yönetici yetkisiyle tekrar denenebilir; ayrıntı için BatteryInfoView aracı kullanılabilir.'
        Set-Cihaz 'Batarya' 'kapasite okunamadı'
        return
    }

    # --- Her batarya icin gecerlilik ---
    $gecerli = @()
    $notlar = @()
    $no = 0
    foreach ($b in $bataryalar) {
        $no++
        $etiket = $(if ($bataryalar.Count -gt 1) { "Batarya $no" } else { 'Batarya' })
        $dTxt = 'bildirilmiyor'
        if ($b.Dongu -and $b.Dongu -ne '0') { $dTxt = $b.Dongu }
        $birim = $(if ($b.Birim) { ' ' + $b.Birim } else { '' })
        $sorun = ''
        if ($b.Tasarim -le 0 -or $b.Tam -le 0) { $sorun = 'kapasite okunamadı' }
        elseif ($b.Tam -gt ($b.Tasarim * 1.5)) { $sorun = 'bildirilen değerler tutarsız (tam şarj, tasarım kapasitesinin çok üzerinde)' }
        elseif ($b.Birim -eq 'mWh' -and ($b.Tasarim -lt 2000 -or $b.Tasarim -gt 250000)) { $sorun = 'bildirilen tasarım kapasitesi olağan dışı' }

        if ($bataryalar.Count -gt 1) { Write-Renkli ("    $etiket" + $(if ($b.Ad) { " ($($b.Ad))" } else { '' })) 'Gray' }
        if ($b.Tasarim -gt 0) { Write-Satir 'Tasarım kapasitesi' ((Format-Sayi $b.Tasarim) + $birim) }
        if ($b.Tam -gt 0) { Write-Satir 'Tam şarj kapasitesi' ((Format-Sayi $b.Tam) + $birim) }
        Write-Satir 'Döngü sayısı' $dTxt

        if ($sorun) {
            $notlar += "${etiket}: $sorun"
        } else {
            $gecerli += $b
            if ($bataryalar.Count -gt 1) {
                $y = [Math]::Max(0, [Math]::Round((1.0 - ($b.Tam / $b.Tasarim)) * 100.0, 0))
                $notlar += "${etiket}: yıpranma %$y, döngü $dTxt"
            }
        }
    }

    if ($gecerli.Count -eq 0) {
        Add-Sonuc -Adim $adim -Durum 'BILGI' -Deger 'Batarya kapasitesi güvenilir şekilde okunamadı; yıpranma hesaplanmadı' -Not (($notlar -join ' · ') + ' · Kontrol için BatteryInfoView veya üreticinin batarya aracı kullanılabilir.')
        Set-Cihaz 'Batarya' 'kapasite güvenilir okunamadı'
        return
    }

    # --- Yipranma (birden fazla bataryada kapasiteler toplanir) ---
    $topTas = 0.0; $topTam = 0.0
    foreach ($b in $gecerli) { $topTas += $b.Tasarim; $topTam += $b.Tam }
    $yip = (1.0 - ($topTam / $topTas)) * 100.0
    $ekNot = ''
    if ($yip -lt 0) { $ekNot = ' (tam şarj kapasitesi tasarım değerinin üzerinde)'; $yip = 0 }
    $yipR = [Math]::Round($yip, 0)
    $saglik = [Math]::Round(100 - $yip, 0)
    $birim = $(if ($gecerli[0].Birim) { ' ' + $gecerli[0].Birim } else { '' })
    $dongu = @($gecerli | ForEach-Object { if ($_.Dongu -and $_.Dongu -ne '0') { $_.Dongu } else { 'bildirilmiyor' } }) -join ' / '

    $durum = 'IYI'; $esik = '%20'
    if ($yip -gt 40) { $durum = 'UYARI'; $esik = '%40' }
    elseif ($yip -gt 20) { $durum = 'DIKKAT'; $esik = '%20' }
    $not = "Tasarım $(Format-Sayi $topTas)$birim · tam şarj $(Format-Sayi $topTam)$birim · döngü $dongu · kalan sağlık %$saglik"
    if ($gecerli.Count -gt 1) { $not = "$($gecerli.Count) batarya toplamı: " + $not }
    if ($notlar.Count -gt 0) { $not += ' · ' + ($notlar -join ' · ') }
    Add-Sonuc -Adim $adim -Durum $durum -Deger ("Batarya yıpranması %$yipR (eşik: $esik)$ekNot") -Not $not
    Set-Cihaz 'Batarya' ("yıpranma %$yipR · döngü $dongu")

    if ($htmlYol -and (Test-Path -LiteralPath $htmlYol)) {
        Write-Not 'Ayrıntılı rapor: battery-report.html (rapor klasöründe)'
    }
}
