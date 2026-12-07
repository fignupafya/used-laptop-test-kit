# =====================================================================
#  ag.ps1  -  Kablosuz ag (Wi-Fi) ve Bluetooth kontrolu
#  Dilden bagimsiz: MSFT_NetAdapter / Win32_PnPEntity sayisal alanlari ve
#  aygit kimlikleri. netsh ciktisindan yalnizca dile bagli olmayan
#  parcalar ("SSID n :", "%" degeri) okunur.
# =====================================================================

function Get-WifiAdaptorleri {
    # Doner: Ad, Durum ('Up' | 'Disconnected' | 'Disabled' | '?')
    $liste = @()
    foreach ($a in (Get-CimGuvenli 'MSFT_NetAdapter' 'root\StandardCimv2')) {
        try {
            if ([int]$a.NdisPhysicalMedium -ne 9) { continue }          # 9 = Native 802.11
            if (-not ($a.HardwareInterface -or $a.ConnectorPresent)) { continue }   # Wi-Fi Direct sanal adaptorleri haric
            if ($a.Virtual -eq $true) { continue }
            $st = '?'
            if ([int]$a.State -eq 3) { $st = 'Disabled' }
            elseif ([int]$a.MediaConnectState -eq 1) { $st = 'Up' }
            else { $st = 'Disconnected' }
            $liste += [pscustomobject]@{ Ad = ([string]$a.InterfaceDescription).Trim(); Durum = $st }
        } catch { }
    }
    if ($liste.Count -gt 0) { return $liste }
    # Yedek: Win32_NetworkAdapter (AdapterTypeId 9 = kablosuz) veya ad
    foreach ($a in (Get-CimGuvenli 'Win32_NetworkAdapter' 'root\cimv2' 'PhysicalAdapter = TRUE')) {
        try {
            $kablosuz = ([int]$a.AdapterTypeId -eq 9) -or ([regex]::IsMatch([string]$a.Name, 'Wi-?Fi|Wireless|WLAN|802\.11', 'IgnoreCase, CultureInvariant'))
            if (-not $kablosuz) { continue }
            $st = 'Disconnected'
            if ([int]$a.ConfigManagerErrorCode -eq 22) { $st = 'Disabled' }
            elseif ($a.NetEnabled -eq $true -and [int]$a.NetConnectionStatus -eq 2) { $st = 'Up' }
            $liste += [pscustomobject]@{ Ad = ([string]$a.Name).Trim(); Durum = $st }
        } catch { }
    }
    return $liste
}

function Test-KonumIzni {
    # Windows 11 24H2+ masaustu uygulamalarinin (netsh) Wi-Fi ag listesi icin konum izni gerekir.
    # Doner: $true (izinli / gerekmiyor), $false (kapali), $null (bilinmiyor)
    if ($global:TT.Derleme -gt 0 -and $global:TT.Derleme -lt 26100) { return $true }
    $kok = 'Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'
    $okundu = $false
    foreach ($k in @("HKLM:\$kok", "HKCU:\$kok", "HKCU:\$kok\NonPackaged")) {
        try {
            $v = [string](Get-ItemProperty -LiteralPath $k -Name 'Value' -ErrorAction Stop).Value
            $okundu = $true
            if ($v -eq 'Deny') { return $false }
        } catch { }
    }
    if ($okundu) { return $true }
    return $null
}

function Invoke-Ag {
    $tasinabilir = Get-Tasinabilir

    # ---------------- Wi-Fi ----------------
    Write-Bolum 'Wi-Fi'
    $wifi = @(Get-WifiAdaptorleri)

    if ($wifi.Count -eq 0) {
        if ($tasinabilir -eq $false) {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'BILGI' -Deger 'Wi-Fi adaptörü algılanmadı (masaüstü sistemlerde olağandır)'
        } else {
            $hatali = @(Get-CimGuvenli 'Win32_PnPEntity' 'root\cimv2' "PNPClass='Net' AND ConfigManagerErrorCode<>0")
            $not = 'Wi-Fi kartı yok, BIOS''ta kapatılmış ya da sürücüsü kurulu değil olabilir.'
            if ($hatali.Count -gt 0) { $not = 'Sürücüsü çalışmayan ağ aygıtı var: ' + ((@($hatali | ForEach-Object { [string]$_.Name }) | Select-Object -First 2) -join ', ') }
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'DIKKAT' -Deger 'Wi-Fi adaptörü algılanmadı' -Not $not
        }
        Set-Cihaz 'Wi-Fi' 'algılanmadı'
    } else {
        $a = @($wifi | Sort-Object @{ Expression = { switch ($_.Durum) { 'Up' { 0 } 'Disconnected' { 1 } default { 2 } } } }) | Select-Object -First 1
        $ad = $a.Ad
        $st = [string]$a.Durum
        Write-Satir 'Adaptör' $ad
        $stTr = switch ($st) { 'Up' { 'bağlı' } 'Disconnected' { 'açık, bağlı değil' } 'Disabled' { 'devre dışı' } default { 'bilinmiyor' } }
        Write-Satir 'Durum' $stTr
        Set-Cihaz 'Wi-Fi' $ad

        $servis = $true
        try {
            $s = Get-Service -Name 'WlanSvc' -ErrorAction Stop
            if ([string]$s.Status -ne 'Running') { $servis = $false }
        } catch { }

        # Sinyal (bagliysa): "%" ile biten tek satir sinyal satiridir (etiket dile gore degisir)
        $sinyal = ''
        $ssidSayisi = 0
        $konumMetni = $false
        if ($servis -and $st -ne 'Disabled') {
            $arayuz = @(Invoke-Yerel -Komut 'netsh.exe' -Argumanlar @('wlan', 'show', 'interfaces') -ZamanAsimiSn 20)
            foreach ($s in $arayuz) {
                # "Signal : 88%" (en/de) veya "Sinyal : %88" (tr) bicimleri
                if ($s -match ':\s*(?:%\s*(\d{1,3})|(\d{1,3})\s*%)\s*$') { $sinyal = $(if ($Matches[1]) { $Matches[1] } else { $Matches[2] }); break }
            }
            if ($sinyal) { Write-Satir 'Sinyal' "%$sinyal" }

            # Gorunen aglar (radyonun calistigina kanit)
            $aglar = @(Invoke-Yerel -Komut 'netsh.exe' -Argumanlar @('wlan', 'show', 'networks') -ZamanAsimiSn 20)
            $ssidSayisi = @($aglar | Where-Object { $_ -match '^\s*SSID\s+\d+\s*:' }).Count
            $konumMetni = (@($aglar | Where-Object { $_ -match 'privacy-location|location|konum|Standort' }).Count -gt 0)
        }
        $konum = Test-KonumIzni

        if ($st -eq 'Disabled') {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'DIKKAT' -Deger "Wi-Fi adaptörü devre dışı: $ad" -Not 'Ayarlar > Ağ ve İnternet bölümünden açılıp tekrar denenebilir.'
        } elseif ($ssidSayisi -gt 0) {
            $n = "Görünen ağ sayısı: $ssidSayisi"
            if ($sinyal) { $n += " · bağlı ağ sinyali: %$sinyal" }
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'IYI' -Deger "Wi-Fi çalışıyor, $ssidSayisi ağ görünüyor" -Not $n
        } elseif ($st -eq 'Up') {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'IYI' -Deger 'Wi-Fi bir ağa bağlı' -Not $(if ($sinyal) { "Sinyal: %$sinyal" } else { '' })
        } elseif (-not $servis) {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'BILGI' -Deger 'Wi-Fi adaptörü var; kablosuz ağ hizmeti (WLAN AutoConfig) çalışmıyor, ağ listesi alınamadı' -Not 'Görev çubuğundaki Wi-Fi simgesinden ağların listelenip listelenmediğine bakılabilir.'
        } elseif ($konum -eq $false -or $konumMetni) {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'BILGI' -Deger 'Wi-Fi adaptörü açık; ağ listesi için Windows konum izni gerekiyor' -Not 'Görev çubuğundaki Wi-Fi simgesinden ağların listelenip listelenmediğine bakılabilir.'
        } elseif ($konum -eq $true) {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'DIKKAT' -Deger 'Wi-Fi adaptörü var, ancak çevrede ağ görünmedi' -Not 'Uçak modu veya Wi-Fi kapalı olabilir; görev çubuğundaki Wi-Fi simgesinden ağ listesi kontrol edilebilir.'
        } else {
            Add-Sonuc -Adim 'Wi-Fi' -Durum 'BILGI' -Deger 'Wi-Fi adaptörü var; ağ listesi alınamadı' -Not 'Görev çubuğundaki Wi-Fi simgesinden ağların listelenip listelenmediğine bakılabilir.'
        }
    }

    # ---------------- Bluetooth ----------------
    Write-Bolum 'Bluetooth'
    $bt = @(Get-CimGuvenli 'Win32_PnPEntity' 'root\cimv2' "PNPClass='Bluetooth'")
    # Asil radyo: donanim veri yolu uzerindeki aygit (USB\, PCI\, ACPI\, SD\ ...);
    # BTH\ / BTHENUM\ / BTHLE\ ile baslayanlar eslestirilmis cihazlar ve yazilim numaralandiricilaridir.
    $radyo = @($bt | Where-Object { [string]$_.PNPDeviceID -notmatch '^(BTH|BTHENUM|BTHLE|BTHLEDEVICE|BTHHFENUM|BTHMODEM|BTHPAN|SWD|ROOT)\\' })
    if ($radyo.Count -eq 0) {
        if ($tasinabilir -eq $false) {
            Add-Sonuc -Adim 'Bluetooth' -Durum 'BILGI' -Deger 'Bluetooth donanımı algılanmadı (masaüstü sistemlerde olağandır)'
        } else {
            Add-Sonuc -Adim 'Bluetooth' -Durum 'DIKKAT' -Deger 'Bluetooth donanımı algılanmadı' -Not 'Donanım yok, BIOS''ta kapatılmış ya da sürücüsü kurulu değil olabilir.'
        }
        Set-Cihaz 'Bluetooth' 'algılanmadı'
        return
    }
    $r = @($radyo | Sort-Object @{ Expression = { if ([int]$_.ConfigManagerErrorCode -eq 0) { 0 } else { 1 } } }) | Select-Object -First 1
    $ad = ([string]$r.Name).Trim()
    $calisiyor = ([int]$r.ConfigManagerErrorCode -eq 0)
    Write-Satir 'Adaptör' $ad
    Write-Satir 'Durum' $(if ($calisiyor) { 'çalışıyor' } else { "sorunlu (aygıt hata kodu $($r.ConfigManagerErrorCode))" })
    Set-Cihaz 'Bluetooth' $ad
    $hatali = @($bt | Where-Object { [int]$_.ConfigManagerErrorCode -ne 0 })
    if ($calisiyor) {
        $n = "Bluetooth aygıt sayısı: $($bt.Count)"
        if ($hatali.Count -gt 0) { $n += " · sorunlu aygıt: $($hatali.Count)" }
        Add-Sonuc -Adim 'Bluetooth' -Durum 'IYI' -Deger "Bluetooth adaptörü çalışıyor: $ad" -Not $n
    } else {
        Add-Sonuc -Adim 'Bluetooth' -Durum 'DIKKAT' -Deger "Bluetooth adaptörü sorunlu: $ad" -Not "Aygıt Yöneticisi hata kodu: $($r.ConfigManagerErrorCode) (22 = devre dışı bırakılmış, 28/10 = sürücü sorunu)"
    }
}
