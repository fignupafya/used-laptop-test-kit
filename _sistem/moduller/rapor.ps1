# =====================================================================
#  rapor.ps1  -  Rapor klasoru, RAPOR.html ve RAPOR.txt
# =====================================================================

function ConvertTo-DosyaAdi {
    param([string]$Metin)
    $t = [string]$Metin
    $kaynak = 'çÇğĞıİöÖşŞüÜ'
    $hedef  = 'cCgGiIoOsSuU'
    for ($i = 0; $i -lt $kaynak.Length; $i++) { $t = $t.Replace($kaynak[$i], $hedef[$i]) }
    $t = $t -creplace '[^A-Za-z0-9_\-]+', '-'
    $t = $t -replace '-{2,}', '-'
    $t = $t.Trim('-')
    if ($t.Length -gt 50) { $t = $t.Substring(0, 50).Trim('-') }
    if (-not $t) { $t = 'Cihaz' }
    return $t
}

function Initialize-RaporDizini {
    # Ayni oturumda bir kez olusturulur, sonraki turlarda yeniden kullanilir.
    if ($global:TT.RaporDizini -and (Test-Path -LiteralPath $global:TT.RaporDizini)) { return $global:TT.RaporDizini }
    $k = Get-CihazKimligi
    $global:TT.UreticiModel = "$($k.Uretici) $($k.Model)"
    # Takvim/kultur ayarindan bagimsiz (Tayland, Arap takvimi vb.) klasor adi
    $ad = (Get-Date).ToString('yyyy-MM-dd_HHmm', [Globalization.CultureInfo]::InvariantCulture) + '_' + (ConvertTo-DosyaAdi ("$($k.Uretici)-$($k.Model)"))

    $adaylar = @()
    if (-not $global:TT.TestSaltOkunur) { $adaylar += (Join-Path $global:TT.RaporKok $ad) }
    $gecici = @()
    foreach ($g in @($env:TEMP, $env:LOCALAPPDATA, $(try { [IO.Path]::GetTempPath() } catch { '' }))) {
        if ($g) { $gecici += (Join-Path (Join-Path $g 'laptop_test_raporlari') $ad) }
    }
    $adaylar += $gecici
    foreach ($aday in $adaylar) {
        try {
            # Ayni dakikada baslatilan baska bir oturumun raporunun uzerine yazma
            $hedef = $aday
            $n = 2
            while ((Test-Path -LiteralPath $hedef) -and $n -lt 100) { $hedef = $aday + '_' + $n; $n++ }
            [void][IO.Directory]::CreateDirectory($hedef)
            # yazilabilir mi?
            $dene = Join-Path $hedef '.yazma_testi'
            [IO.File]::WriteAllText($dene, 'x')
            [IO.File]::Delete($dene)
            if ($gecici -contains $aday) {
                Write-Rozet 'DIKKAT' 'USB belleğe yazılamadı (salt okunur olabilir); rapor bu bilgisayarın geçici klasörüne kaydedilecek:'
                Write-Not $hedef
            }
            $global:TT.RaporDizini = $hedef
            return $hedef
        } catch { }
    }
    throw 'rapor klasörü oluşturulamadı (USB bellek ve geçici klasör yazılamıyor)'
}

function Get-HtmlKod {
    param($Metin)
    if ($null -eq $Metin) { return '' }
    return [System.Net.WebUtility]::HtmlEncode([string]$Metin)
}

function Get-DurumSayilari {
    param($Liste)
    $s = [ordered]@{ IYI = 0; DIKKAT = 0; UYARI = 0; BILGI = 0; ATLANDI = 0 }
    foreach ($r in @($Liste)) { if ($s.Contains($r.Durum)) { $s[$r.Durum]++ } }
    return $s
}

# Rapordaki bolum (grup) sirasi
$script:TT_GrupSirasi = @('Cihaz bilgisi', 'Güvenlik', 'Donanım sağlığı', 'Etkileşimli testler', 'Yük testleri', 'Marka testi')

function Get-RaporGrubu {
    # Sonuc satirinin rapordaki bolumu. Adimda atanmis grup yoksa adim adina gore tahmin edilir.
    param($Kayit)
    try {
        $g = [string]$Kayit.Grup
        if ($g) { return $g }
        $tur = [string]$Kayit.Tur
        if ($tur -eq 'Stres Turu') { return 'Yük testleri' }
        if ($tur -eq 'Marka Donanım Testi') { return 'Marka testi' }
        $a = [string]$Kayit.Adim
        if (@('Sistem Bilgisi', 'RAM', 'Windows etkinleştirme', 'Garanti sorgusu') -contains $a) { return 'Cihaz bilgisi' }
        if (@('BIOS şifresi', 'Absolute/Computrace', 'Kurumsal kayıt', 'BitLocker', 'TPM', 'Secure Boot', 'Güvenlik') -contains $a) { return 'Güvenlik' }
        if (@('Batarya', 'Şarj durumu', 'Disk Sağlığı', 'SSD ömrü', 'Donanım hata geçmişi', 'Aygıt Yöneticisi', 'Wi-Fi', 'Bluetooth', 'Wi-Fi ve Bluetooth') -contains $a) { return 'Donanım sağlığı' }
        if (@('Ekran', 'Ekran parlaklığı', 'Klavye ve Touchpad', 'Ses', 'Kamera ve Mikrofon', 'Şarj testi', 'Fiziksel Kontrol') -contains $a) { return 'Etkileşimli testler' }
        if ($a -eq 'Marka donanım testi') { return 'Marka testi' }
    } catch { }
    return 'Diğer'
}

function Get-GrupluSonuclar {
    # Bir turun sonuclarini bolum sirasina gore gruplar (bolum icinde tur sirasi korunur).
    # Doner: @( @{ Grup = '...'; Satirlar = @(...) }, ... )
    param($Liste)
    $gruplar = [ordered]@{}
    foreach ($r in @($Liste)) {
        $g = Get-RaporGrubu $r
        if (-not $gruplar.Contains($g)) { $gruplar[$g] = New-Object System.Collections.ArrayList }
        [void]$gruplar[$g].Add($r)
    }
    $sira = @($script:TT_GrupSirasi | Where-Object { $gruplar.Contains($_) })
    foreach ($g in $gruplar.Keys) { if ($sira -notcontains $g) { $sira += $g } }
    $sonuc = @()
    foreach ($g in $sira) { $sonuc += ,@{ Grup = $g; Satirlar = @($gruplar[$g]) } }
    return ,$sonuc
}

function Get-OneCikanlar {
    # Tum UYARI satirlari, ardindan tum DIKKAT satirlari (her biri kendi icinde tur sirasinda)
    param($Liste)
    $l = @($Liste)
    return ,@(@($l | Where-Object { $_.Durum -eq 'UYARI' }) + @($l | Where-Object { $_.Durum -eq 'DIKKAT' }))
}

$script:TT_OneCikanYok = 'Uyarı veya dikkat gerektiren bulgu yok'

function Save-Rapor {
    $rd = $global:TT.RaporDizini
    if (-not $rd) { $rd = Initialize-RaporDizini }
    $simdi = Get-Date
    $sonuclar = @($global:TT.Sonuclar)
    $sayilar = Get-DurumSayilari $sonuclar
    $cihazAd = $global:TT.UreticiModel
    if (-not $cihazAd) { $cihazAd = 'Cihaz' }

    $renk = @{
        IYI     = @{ Arka = '#e6f6ec'; Yazi = '#137a3a'; Kenar = '#2fb463' }
        DIKKAT  = @{ Arka = '#fff6dc'; Yazi = '#8a6100'; Kenar = '#f0b400' }
        UYARI   = @{ Arka = '#fde8e8'; Yazi = '#a61b1b'; Kenar = '#e04343' }
        BILGI   = @{ Arka = '#e5f3fb'; Yazi = '#0f6390'; Kenar = '#2a9fd6' }
        ATLANDI = @{ Arka = '#efefef'; Yazi = '#666666'; Kenar = '#a0a0a0' }
    }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<!DOCTYPE html>')
    [void]$sb.AppendLine('<html lang="tr"><head><meta charset="utf-8">')
    [void]$sb.AppendLine('<meta name="viewport" content="width=device-width, initial-scale=1">')
    [void]$sb.AppendLine('<title>Test Raporu - ' + (Get-HtmlKod $cihazAd) + '</title>')
    [void]$sb.AppendLine(@'
<style>
*{box-sizing:border-box}
body{margin:0;font-family:"Segoe UI",Tahoma,Arial,sans-serif;background:#f3f5f9;color:#1d2433;line-height:1.45}
.ust{background:linear-gradient(120deg,#1e3c72,#2a5298 55%,#3aa0c8);color:#fff;padding:28px 36px}
.ust h1{margin:0 0 6px;font-size:26px;font-weight:600}
.ust .alt{opacity:.85;font-size:14px}
.kap{max-width:1080px;margin:0 auto;padding:24px 20px 40px}
.kart{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(20,40,80,.08);padding:20px 24px;margin-bottom:22px}
.kart h2{margin:0 0 14px;font-size:18px;color:#1e3c72;border-bottom:2px solid #e6ebf3;padding-bottom:8px}
table{width:100%;border-collapse:collapse;font-size:14px}
td,th{padding:8px 10px;border-bottom:1px solid #edf0f5;vertical-align:top;text-align:left}
th{background:#f6f8fb;color:#4a5670;font-weight:600}
.etiket{width:230px;color:#4a5670;font-weight:600}
.rozet{display:inline-block;min-width:78px;text-align:center;padding:3px 10px;border-radius:999px;font-weight:700;font-size:12px;letter-spacing:.4px;border:1px solid}
.ozet{display:flex;gap:12px;flex-wrap:wrap}
.ozet div{flex:1;min-width:120px;border-radius:10px;padding:12px 14px;border-left:5px solid}
.ozet b{display:block;font-size:24px}
.not{color:#5b6478;font-size:12.5px;margin-top:3px}
.tur{font-size:12px;color:#7a849a}
a{color:#2a5298}
.alt-bilgi{text-align:center;color:#8a93a6;font-size:12px;margin-top:20px}
.grup td{background:#eef2f9;color:#1e3c72;font-weight:700;font-size:13px;letter-spacing:.3px;padding:7px 10px}
.one{border-left:6px solid #f0b400}
.one.temiz{border-left-color:#2fb463}
.one ul{margin:0;padding:0;list-style:none}
.one li{padding:7px 0;border-bottom:1px solid #edf0f5;font-size:14px}
.one li:last-child{border-bottom:0}
.one .ad{font-weight:600;margin:0 6px 0 8px}
.one .bos{color:#137a3a;font-weight:600}
</style></head><body>
'@)
    [void]$sb.AppendLine('<div class="ust"><h1>İkinci El Laptop Test Raporu</h1>')
    [void]$sb.AppendLine('<div class="alt">' + (Get-HtmlKod $cihazAd) + ' &nbsp;·&nbsp; Oluşturulma: ' + $simdi.ToString('dd.MM.yyyy HH:mm') + '</div></div>')
    [void]$sb.AppendLine('<div class="kap">')

    # One cikanlar: tum UYARI ve DIKKAT satirlari
    $one = Get-OneCikanlar $sonuclar
    $turSayisi = @($sonuclar | ForEach-Object { $_.Tur } | Select-Object -Unique).Count
    if ($one.Count -eq 0) {
        [void]$sb.AppendLine('<div class="kart one temiz"><h2>Öne çıkanlar</h2><div class="bos">' + (Get-HtmlKod $script:TT_OneCikanYok) + '</div></div>')
    } else {
        [void]$sb.AppendLine('<div class="kart one"><h2>Öne çıkanlar</h2><ul>')
        foreach ($r in $one) {
            $rb = Get-RozetBilgi $r.Durum; $c = $renk[[string]$r.Durum]
            $rozet = ('<span class="rozet" style="background:{0};color:{1};border-color:{2}">{3}</span>' -f $c.Arka, $c.Yazi, $c.Kenar, (Get-HtmlKod $rb.Metin))
            $turEk = ''
            if ($turSayisi -gt 1 -and $r.Tur) { $turEk = ' <span class="tur">(' + (Get-HtmlKod $r.Tur) + ')</span>' }
            [void]$sb.AppendLine('<li>' + $rozet + '<span class="ad">' + (Get-HtmlKod $r.Adim) + ':</span>' + (Get-HtmlKod $r.Deger) + $turEk + '</li>')
        }
        [void]$sb.AppendLine('</ul></div>')
    }

    # Ozet kutulari
    [void]$sb.AppendLine('<div class="kart"><h2>Özet</h2><div class="ozet">')
    foreach ($k in $sayilar.Keys) {
        $r = Get-RozetBilgi $k; $c = $renk[$k]
        [void]$sb.AppendLine(('<div style="background:{0};border-color:{1};color:{2}"><b>{3}</b>{4}</div>' -f $c.Arka, $c.Kenar, $c.Yazi, $sayilar[$k], (Get-HtmlKod $r.Metin)))
    }
    [void]$sb.AppendLine('</div></div>')

    # Cihaz bilgisi
    [void]$sb.AppendLine('<div class="kart"><h2>Cihaz Bilgisi</h2><table>')
    if ($global:TT.Cihaz.Count -eq 0) { [void]$sb.AppendLine('<tr><td>Cihaz bilgisi toplanmadı.</td></tr>') }
    foreach ($k in $global:TT.Cihaz.Keys) {
        $v = [string]$global:TT.Cihaz[$k]
        $vHtml = (Get-HtmlKod $v) -replace ' \| ', '<br>'
        if ($v -match '^https?://') { $vHtml = '<a href="' + (Get-HtmlKod $v) + '">' + (Get-HtmlKod $v) + '</a>' }
        [void]$sb.AppendLine('<tr><td class="etiket">' + (Get-HtmlKod $k) + '</td><td>' + $vHtml + '</td></tr>')
    }
    [void]$sb.AppendLine('</table></div>')

    # Test sonuclari (tur bazinda)
    $turlar = @($sonuclar | ForEach-Object { $_.Tur } | Select-Object -Unique)
    foreach ($tur in $turlar) {
        $baslik = $tur; if (-not $baslik) { $baslik = 'Testler' }
        [void]$sb.AppendLine('<div class="kart"><h2>' + (Get-HtmlKod $baslik) + '</h2><table>')
        [void]$sb.AppendLine('<tr><th style="width:110px">Durum</th><th style="width:200px">Kontrol</th><th>Sonuç</th><th style="width:70px">Saat</th></tr>')
        $gruplar = Get-GrupluSonuclar @($sonuclar | Where-Object { $_.Tur -eq $tur })
        foreach ($gr in $gruplar) {
            [void]$sb.AppendLine('<tr class="grup"><td colspan="4">' + (Get-HtmlKod $gr.Grup) + '</td></tr>')
            foreach ($r in @($gr.Satirlar)) {
                $rb = Get-RozetBilgi $r.Durum; $c = $renk[[string]$r.Durum]
                if (-not $c) { $c = $renk['BILGI'] }
                $rozet = ('<span class="rozet" style="background:{0};color:{1};border-color:{2}">{3}</span>' -f $c.Arka, $c.Yazi, $c.Kenar, (Get-HtmlKod $rb.Metin))
                $not = ''
                if ($r.Not) { $not = '<div class="not">' + (Get-HtmlKod $r.Not) + '</div>' }
                $saat = ''
                try { $saat = $r.Zaman.ToString('HH:mm', [Globalization.CultureInfo]::InvariantCulture) } catch { }
                [void]$sb.AppendLine('<tr><td>' + $rozet + '</td><td>' + (Get-HtmlKod $r.Adim) + '</td><td>' + (Get-HtmlKod $r.Deger) + $not + '</td><td class="tur">' + $saat + '</td></tr>')
            }
        }
        [void]$sb.AppendLine('</table></div>')
    }
    if ($turlar.Count -eq 0) { [void]$sb.AppendLine('<div class="kart"><h2>Testler</h2>Henüz test sonucu yok.</div>') }

    # Ekler
    $ekler = @($global:TT.Ekler | Where-Object { Test-Path -LiteralPath (Join-Path $rd $_.Yol) })
    if ($ekler.Count -gt 0) {
        [void]$sb.AppendLine('<div class="kart"><h2>Ek Dosyalar</h2><table>')
        foreach ($e in $ekler) {
            $href = [Uri]::EscapeDataString([string]$e.Yol)
            [void]$sb.AppendLine('<tr><td class="etiket">' + (Get-HtmlKod $e.Ad) + '</td><td><a href="' + $href + '">' + (Get-HtmlKod $e.Yol) + '</a></td></tr>')
        }
        [void]$sb.AppendLine('</table></div>')
    }

    [void]$sb.AppendLine('<div class="alt-bilgi">Bu rapor ölçülen değerleri ve kullanıcı gözlemlerini içerir. Oturum başlangıcı: ' + $global:TT.Baslangic.ToString('dd.MM.yyyy HH:mm') + '</div>')
    [void]$sb.AppendLine('</div></body></html>')

    $utf8 = New-Object System.Text.UTF8Encoding($true)
    $htmlYol = Join-Path $rd 'RAPOR.html'
    [IO.File]::WriteAllText($htmlYol, $sb.ToString(), $utf8)

    # ---- RAPOR.txt ----
    $t = New-Object System.Text.StringBuilder
    [void]$t.AppendLine('İKİNCİ EL LAPTOP TEST RAPORU')
    [void]$t.AppendLine('==========================================================')
    [void]$t.AppendLine("Cihaz      : $cihazAd")
    [void]$t.AppendLine('Oluşturulma: ' + $simdi.ToString('dd.MM.yyyy HH:mm'))
    [void]$t.AppendLine('')
    [void]$t.AppendLine('ÖNE ÇIKANLAR')
    [void]$t.AppendLine('----------------------------------------------------------')
    if ($one.Count -eq 0) { [void]$t.AppendLine($script:TT_OneCikanYok) }
    foreach ($r in $one) {
        $rb = Get-RozetBilgi $r.Durum
        $turEk = ''
        if ($turSayisi -gt 1 -and $r.Tur) { $turEk = '  (' + $r.Tur + ')' }
        [void]$t.AppendLine(('[ ' + ([string]$rb.Metin).PadRight(7) + ' ] ' + $r.Adim + ': ' + $r.Deger + $turEk))
    }
    [void]$t.AppendLine('')
    [void]$t.AppendLine('ÖZET: ' +(($sayilar.Keys | ForEach-Object { (Get-RozetBilgi $_).Metin + ' ' + $sayilar[$_] }) -join '  ·  '))
    [void]$t.AppendLine('')
    [void]$t.AppendLine('CİHAZ BİLGİSİ')
    [void]$t.AppendLine('----------------------------------------------------------')
    foreach ($k in $global:TT.Cihaz.Keys) { [void]$t.AppendLine(([string]$k).PadRight(24) + ': ' + $global:TT.Cihaz[$k]) }
    foreach ($tur in $turlar) {
        [void]$t.AppendLine('')
        [void]$t.AppendLine(([string]$tur).ToUpper([Globalization.CultureInfo]'tr-TR'))
        [void]$t.AppendLine('----------------------------------------------------------')
        foreach ($gr in (Get-GrupluSonuclar @($sonuclar | Where-Object { $_.Tur -eq $tur }))) {
            [void]$t.AppendLine('  » ' + $gr.Grup)
            foreach ($r in @($gr.Satirlar)) {
                $rb = Get-RozetBilgi $r.Durum
                [void]$t.AppendLine(('[ ' + ([string]$rb.Metin).PadRight(7) + ' ] ' + $r.Adim + ': ' + $r.Deger))
                if ($r.Not) { [void]$t.AppendLine('            ' + $r.Not) }
            }
        }
    }
    if ($ekler.Count -gt 0) {
        [void]$t.AppendLine('')
        [void]$t.AppendLine('EK DOSYALAR')
        foreach ($e in $ekler) { [void]$t.AppendLine(' - ' + $e.Yol + '  (' + $e.Ad + ')') }
    }
    [IO.File]::WriteAllText((Join-Path $rd 'RAPOR.txt'), $t.ToString(), $utf8)
    return $htmlYol
}

function Open-SonRapor {
    $yol = $null
    try {
        if ($global:TT.RaporDizini) {
            $a = Join-Path $global:TT.RaporDizini 'RAPOR.html'
            if (Test-Path -LiteralPath $a) { $yol = $a }
        }
        if (-not $yol) {
            $adaylar = @()
            foreach ($kok in @($global:TT.RaporKok, (Join-Path $env:TEMP 'laptop_test_raporlari'))) {
                if (Test-Path -LiteralPath $kok) {
                    $adaylar += @(Get-ChildItem -LiteralPath $kok -Recurse -Filter 'RAPOR.html' -File -ErrorAction SilentlyContinue)
                }
            }
            $son = $adaylar | Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($son) { $yol = $son.FullName }
        }
    } catch { }
    if (-not $yol) {
        Write-Rozet 'BILGI' 'Henüz oluşturulmuş bir rapor yok. Önce bir tur çalıştır.'
        return
    }
    try {
        Open-Sayfa $yol
        Write-Rozet 'BILGI' ("Rapor açıldı: " + $yol)
    } catch {
        Write-Rozet 'ATLANDI' ('Rapor açılamadı – ' + (Get-KisaHata $_))
    }
}
