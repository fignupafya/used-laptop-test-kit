@{
    # ana_menu.ps1 - menu, turlar, adimlar ve talimatlar (Turkce)
    # Talimat listeleri dizi olarak tutulur (her eleman bir madde).

    'menu.pencere_baslik'        = 'İkinci El Laptop Test Aracı'

    # Menu
    'menu.cihaz'                 = '   Cihaz: '
    'menu.m1_ac'                 = 'sistem, güvenlik, donanım sağlığı + ekran, klavye, ses, kamera, şarj, fiziksel'
    'menu.m2_ac'                 = 'disk hızı, RAM testi, HDD taraması, CPU + GPU yük testi'
    'menu.m3_ad'                 = 'Marka Donanım Testi (isteğe bağlı)'
    'menu.m3_ac'                 = 'üreticinin kendi donanım testi; yeniden başlatma yalnızca onayla'
    'menu.m4_ad'                 = 'Raporu Göster'
    'menu.m4_ac'                 = 'son oluşturulan RAPOR.html dosyasını açar'
    'menu.m5_ad'                 = 'Araçları İndir / Güncelle'
    'menu.m5_ac'                 = 'eksik test araçlarını resmî sitelerinden indirir (internet gerekir)'
    'menu.m6_ad'                 = 'Çıkış'
    'menu.secim'                 = '  Seçimin (1-6): '
    'menu.ana_menu_enter'        = 'Ana menüye dönmek için Enter''a bas...'
    'menu.beklenmeyen'           = 'Beklenmeyen durum – {0}'
    'menu.gorusmek'              = 'Görüşmek üzere! Raporlar: raporlar\ klasöründe.'
    'menu.indir_yok'             = 'Araç indirici bu kopyada yok (_sistem\araclari_indir.ps1); araçları README''deki resmî sayfalardan indirebilirsin.'
    'menu.indir_hata'            = 'Araç indirme tamamlanamadı – {0}'

    # Tur adlari
    'menu.tur_hizli'             = 'Hızlı Tur'
    'menu.tur_stres'             = 'Stres Turu'
    'menu.tur_marka'             = 'Marka Donanım Testi'
    'menu.tur_oto'               = 'Otomatik Test'

    # Uyumluluk
    'menu.uyumluluk'             = 'Uyumluluk'
    'menu.uyum_derleme'          = ' (derleme {0})'
    'menu.uyum_eski_win'         = ' · eski Windows 10 sürümü; bazı ölçümler eksik kalabilir'
    'menu.uyum_arm64'            = 'ARM64 işlemci: donanım sürücüsü gerektiren araçlar bu cihazda çalışmaz; ilgili adımlar atlanır.'
    'menu.uyum_yetki'            = 'Yönetici: {0} · S modu: {1}'
    'menu.evet'                  = 'evet'
    'menu.hayir'                 = 'hayır'
    'menu.acik'                  = 'açık'
    'menu.kapali'                = 'kapalı'
    'menu.uyum_smodu'            = ' — .exe araçlar çalışmaz; tarayıcı sayfaları ve Windows ölçümleri kullanılır'
    'menu.uyum_yetkisiz'         = ' — disk S.M.A.R.T. ve bazı ölçümler sınırlı kalır'
    'menu.uyum_yetkisiz_not'     = 'Tam ölçüm için BASLAT.bat ile başlatıp yönetici izni sorusuna "Evet" demen önerilir.'
    'menu.uyum_hazir'            = 'Hazır araçlar: {0}'
    'menu.uyum_yonetici_isteyen' = 'Yönetici yetkisi isteyen: {0} (yerine Windows bilgisi kullanılır)'
    'menu.uyum_uyumsuz'          = 'Bu cihazda çalışmayan: {0} (adımları atlanır)'
    'menu.uyum_yok'              = 'Bulunamayan: {0} (araclar klasörü eksik olabilir)'
    'menu.uyum_indir_bilgi'      = 'Eksik araçları ana menüdeki [5] Araçları İndir / Güncelle ile indirebilirsin; resmî indirme sayfalarının listesi README dosyasında.'
    'menu.uyum_manifest_yok'     = 'Araç listesi okunamadı (_sistem\araclar.psd1); araç gerektiren adımlar atlanır.'
    'menu.uyum_ascii'            = 'Konsol sınırlı karakter modunda; bazı semboller sade gösterilir.'
    'menu.uyum_eksik_modul'      = 'Yüklenemeyen program dosyası: {0} (ilgili adımlar atlanır; _sistem\moduller klasörünü kontrol et)'
    'menu.ozet_yonetici'         = ' · yönetici: {0}'
    'menu.ozet_calismayan'       = ' · çalışmayan: {0}'
    'menu.ozet_bulunamayan'      = ' · bulunamayan: {0}'
    'menu.ozet_eksik_modul'      = ' · yüklenemeyen modül: {0}'

    # Ozet tablosu / rapor kaydi
    'menu.ozet_baslik'           = ' {0} · ÖZET '
    'menu.kayit_yok'             = 'Kayıtlı sonuç yok.'
    'menu.toplam'                = '  Toplam:  '
    'menu.modul_yok'             = 'program dosyası yüklenemedi ({0})'
    'menu.rapor_kaydedildi'      = 'Rapor kaydedildi:'
    'menu.rapor_yazilamadi'      = 'Rapor yazılamadı – {0}'
    'menu.rapor_klasoru_yok'     = 'Rapor klasörü oluşturulamadı – {0}'

    # Sayfa testleri
    'menu.sorun_var_mi'          = 'Sorun var mı?'
    'menu.sayfa_acildi'          = 'Test sayfası tarayıcıda açıldı: {0}'
    'menu.sorun_yok'             = '{0}: sorun gözlenmedi'
    'menu.kisa_not'              = 'Kısa not (ne gözlendi?)'
    'menu.sorun_bildirildi'      = '{0}: kullanıcı sorun bildirdi'
    'menu.kullanici_atladi'      = '{0} – kullanıcı tarafından atlandı'

    # Hizli Tur adimlari
    'menu.adim.sistem'           = 'Sistem Bilgisi'
    'menu.adim.guvenlik'         = 'Güvenlik'
    'menu.adim.batarya'          = 'Batarya'
    'menu.adim.disk'             = 'Disk Sağlığı'
    'menu.adim.hata_gecmisi'     = 'Donanım Hata Geçmişi'
    'menu.adim.aygit'            = 'Aygıt Yöneticisi'
    'menu.adim.ag'               = 'Wi-Fi ve Bluetooth'
    'menu.adim.ekran'            = 'Ekran'
    'menu.adim.parlaklik'        = 'Ekran Parlaklığı'
    'menu.adim.klavye'           = 'Klavye ve Touchpad'
    'menu.adim.ses'              = 'Ses'
    'menu.adim.kamera'           = 'Kamera ve Mikrofon'
    'menu.adim.sarj'             = 'Şarj Testi (adaptör tak/çıkar)'
    'menu.adim.fiziksel'         = 'Fiziksel Kontrol'

    'menu.ekran.talimat'         = @(
        'Tarayıcıda F11 ile tam ekran yap.',
        'Tıklayarak veya boşluk tuşuyla renkleri değiştir.',
        'Her renkte ölü/takılı piksel, leke, renk bozulması ve kenarlarda ışık sızması ara.',
        'Bitince F11 ile tam ekrandan çık ve bu pencereye dön.')
    'menu.klavye.talimat'        = @(
        'Tüm tuşlara tek tek bas; sayfada basılan tuşlar işaretlenir.',
        'Fn kombinasyonlarını (ses, parlaklık, klavye ışığı) dene.',
        'Touchpad ile imleci her köşeye götür; sol/sağ tık ve iki parmak kaydırmayı dene.',
        'Bitince bu pencereye dön.')
    'menu.ses.talimat'           = @(
        'Sol ve sağ hoparlör testlerini çal; sesin doğru taraftan geldiğini kontrol et.',
        'Sesi yükselterek cızırtı/titreşim olup olmadığını dinle.',
        'Varsa kulaklık girişini de dene.',
        'Bitince bu pencereye dön.')
    'menu.kamera.talimat'        = @(
        'Tarayıcı kamera/mikrofon izni isterse "İzin ver" de.',
        'Görüntünün net olduğunu ve mikrofon seviyesinin konuşunca hareket ettiğini kontrol et.',
        'Bitince bu pencereye dön.')
    'menu.kamera.uygulama_soru'  = 'Sayfada kamera açılmadıysa Windows Kamera uygulamasını açayım mı?'
    'menu.kamera.uygulama_yok'   = 'Kamera uygulaması açılamadı (bu cihazda kamera veya Kamera uygulaması olmayabilir)'
    'menu.fiziksel.talimat'      = @(
        'Açılan kontrol listesindeki maddeleri sırayla gözden geçir.',
        'Kasa, menteşe, portlar, şarj girişi, vidalar ve etiketlere bak.',
        'Bitince bu pencereye dön.')
    'menu.fiziksel.soru'         = 'Kontrol listesinde sorun görülen madde var mı?'

    # Stres Turu adimlari
    'menu.adim.sicaklik'         = 'Sıcaklık İzleme (HWiNFO)'
    'menu.adim.disk_hizi'        = 'Disk Hızı (CrystalDiskMark)'
    'menu.adim.ram'              = 'RAM Testi (TestMem5)'
    'menu.adim.hdd'              = 'HDD Yüzey Taraması (Victoria)'
    'menu.adim.yuk'              = 'CPU + GPU Yük Testi (OCCT + FurMark)'
    'menu.adim.marka'            = 'Marka Donanım Testi'

    # Sicaklik kaydi
    'menu.kayit.ek_ad'           = 'Sıcaklık / yük kaydı (5 sn aralıklı)'
    'menu.kayit.basladi'         = 'Arka planda CPU yükü / sıcaklık kaydı başladı (sicaklik_log.csv).'
    'menu.kayit.baslatilamadi'   = 'Sıcaklık kaydı başlatılamadı – {0}'
    'menu.kayit.adim'            = 'Yük kaydı'
    'menu.kayit.olcum'           = 'Kayıt: {0} ölçüm'
    'menu.kayit.cpu_yuk'         = ' · en yüksek CPU yükü %{0}'
    'menu.kayit.gpu_yuk'         = ' · en yüksek GPU yükü %{0}'
    'menu.kayit.hiz_dustu'       = ' · yük altında işlemci hızı taban hızın %{0}''ine düştü{1}'
    'menu.kayit.hiz_iyi'         = ' · yük altında işlemci hızı taban hızın %{0}''i{1}'
    'menu.kayit.not_dustu'       = 'Uzun yükte işlemci taban hızının belirgin altına indi; ısınma kaynaklı yavaşlama (throttling) olabilir. Fan ve hava kanalları kontrol edilmeli.'
    'menu.kayit.not_iyi'         = 'Uzun yükte işlemci taban hızının altına düşmedi (100 = taban hız, üstü turbo).'
    'menu.kayit.not_yetersiz'    = 'Yük altında yeterli ölçüm yok; işlemci hızı değerlendirilemedi.'
    'menu.kayit.acpi_sabit'      = 'Bu cihazın ACPI sıcaklık sensörü sabit değer veriyor (gerçek CPU sıcaklığı değil); dikkate alınmadı. Sıcaklık için OCCT/HWiNFO değerleri esas alınır.'
    'menu.kayit.acpi_max'        = 'ACPI bölge sıcaklığı en yüksek {0} °C (yaklaşık; çoğu cihazda CPU çekirdek sıcaklığından düşüktür).'
    'menu.kayit.ayrinti'         = 'Ayrıntı: sicaklik_log.csv'

    # HWiNFO
    'menu.hw.adaptor_yok'        = 'Adaptör takılı değil; yük testleri için şarj adaptörünü takmak önerilir.'
    'menu.hw.yedek_occt'         = 'Sıcaklıkları yük testi adımında OCCT''nin kendi izleme panelinden okuyacaksın.'
    'menu.hw.yedek_kayit'        = 'Bu turda sıcaklıklar arka plandaki kayıtla sınırlı kalacak.'
    'menu.hw.talimat'            = @(
        'Küçük bir HWiNFO penceresi çıkarsa "Sensors-only" kutusunu işaretle ve "Start"a bas.',
        'Ardından sıcaklık tablosu (sensör penceresi) açılır; bu birkaç saniye sürebilir.',
        'Sensör tablosu, satır satır sıcaklık / voltaj / fan değerlerinin aktığı büyük penceredir; değerler her saniye güncellenir.',
        'Tablo açıldıktan SONRA buraya dönüp Enter''a bas. Tablo tur boyunca açık kalsın.')
    'menu.hw.enter'              = 'Sensör tablosu açıldıysa Enter''a bas...'
    'menu.hw.acildi'             = 'HWiNFO sensör izleme açıldı'
    'menu.hw.acik_degil'         = 'HWiNFO açık değil (bazı ekran kartı sürücüleriyle kapanabiliyor). Sorun değil.'
    'menu.hw.acilmadi_occt'      = 'HWiNFO açılmadı; sıcaklıklar OCCT izleme panelinden okunacak'
    'menu.hw.acilmadi_kayit'     = 'HWiNFO açılmadı; sıcaklık izleme arka plandaki kayıtla sınırlı'
    'menu.hw.kapatabilirsin'     = 'HWiNFO penceresini artık kapatabilirsin.'

    # Disk hizi
    'menu.dh.adim'               = 'Disk hızı'
    'menu.dh.talimat'            = @(
        'Üst soldaki sayıyı 1, boyutu 1GiB yap; sağ üstteki listeden Windows diskini (C:) seç.',
        'Sol üstteki "All" düğmesine bas ve tüm testlerin bitmesini bekle.',
        'Test bitince 4 satırın hepsi dolar ve sol üstteki düğme tekrar ''All'' yazar (test sürerken ''Stop'' yazar).',
        'İlk satırdaki (SEQ1M Q8T1) Read ve Write değerlerini gir.',
        'Test bitince (düğme tekrar ''All'' yazınca) buraya dönüp Enter''a bas; değerleri sonra soracağım.')
    'menu.test_bitince_enter'    = 'Test bitince Enter''a bas...'
    'menu.dh.erken'              = 'Disk hızı – CrystalDiskMark beklenmedik şekilde kapandı'
    'menu.dh.kapandi'            = 'CrystalDiskMark kapandı; değerleri not ettiysen girebilirsin, etmediysen boş geçebilirsin.'
    'menu.dh.gir'                = 'İlk satırdaki (SEQ1M Q8T1) Read ve Write değerlerini gir.'
    'menu.dh.okuma_soru'         = 'SEQ1M Q8T1 okuma / Read (MB/s)'
    'menu.dh.yazma_soru'         = 'SEQ1M Q8T1 yazma / Write (MB/s)'
    'menu.dh.referans'           = 'Kaba referans: NVMe SSD genelde 1500 MB/s üzeri · SATA SSD ~500 MB/s · HDD ~100 MB/s'
    'menu.dh.girilmedi'          = 'Disk hızı değeri girilmedi'
    'menu.dh.sonuc'              = 'SEQ1M Q8T1 okuma {0} · yazma {1}'

    # RAM testi
    'menu.ram.adim'              = 'RAM testi'
    'menu.ram.talimat'           = @(
        'Diğer programları (özellikle tarayıcıyı) kapat; HWiNFO açık kalabilir.',
        'TestMem5 varsayılan ayarlarla kendiliğinden başlar; başlamazsa "Start" düğmesine bas.',
        'Test sürerken pencerede test numarası ilerler ve zaman sayacı artar; "Errors" (hata) sayacını izle.',
        'Test bittiğinde zaman sayacı durur ve testin tamamlandığı bildirilir. Bu, cihaza göre uzun sürebilir; daha önce bitirmek istersen pencereyi kapatabilirsin.',
        'Hata sayısını not et, TestMem5 penceresini kapat, sonra buraya dönüp Enter''a bas.')
    'menu.ram.erken'             = 'RAM testi – TestMem5 beklenmedik şekilde kapandı'
    'menu.ram.soru'              = 'Hata sayısı 0 mı?'
    'menu.ram.iyi'               = 'RAM testinde hata görülmedi (TestMem5)'
    'menu.ram.not_soru'          = 'Hata sayısı / not'
    'menu.ram.hata'              = 'RAM testinde hata görüldü (TestMem5)'
    'menu.ram.atlandi'           = 'RAM testi – kullanıcı tarafından atlandı'

    # HDD taramasi
    'menu.hdd.adim'              = 'HDD yüzey taraması'
    'menu.hdd.yok'               = 'Dahili HDD yok, atlandı (yalnızca SSD / eMMC algılandı)'
    'menu.hdd.talimat'           = @(
        'Sağ üstteki listeden dahili HDD''yi seç.',
        '"Tests" sekmesine geç, "Scan" (okuma) ile taramayı başlat; birkaç dakika çalıştır.',
        'Kırmızı / mavi (çok yavaş veya okunamayan) blok sayılarını izle, sonra "Stop" ile durdur.',
        'Tarama sürerken düğme "Stop" yazar; durdurduğunda tekrar "Scan" yazar — bu, taramanın durduğunu gösterir.',
        'Yazma/silme (Write, Erase, Refresh) seçeneklerini KULLANMA.',
        'Tarama durduktan sonra buraya dönüp Enter''a bas.')
    'menu.hdd.enter'             = 'Taramayı durdurunca Enter''a bas...'
    'menu.hdd.erken'             = 'HDD taraması – Victoria beklenmedik şekilde kapandı'
    'menu.hdd.soru'              = 'Kırmızı veya mavi blok görüldü mü?'
    'menu.hdd.iyi'               = 'Taranan bölümde kırmızı/mavi blok görülmedi'
    'menu.hdd.not_soru'          = 'Kaç blok / not'
    'menu.hdd.hata'              = 'Taranan bölümde kırmızı/mavi blok görüldü'
    'menu.hdd.atlandi'           = 'HDD taraması – kullanıcı tarafından atlandı'

    # Yuk testi
    'menu.yuk.adim'              = 'Yük testi'
    'menu.yuk.occt'              = 'OCCT: "CPU" testini seç ve başlat (Start / oynat düğmesi). Test sürerken düğme durdurma (Stop) düğmesine dönüşür.'
    'menu.yuk.furmark'           = 'FurMark: pencereli modda (tam ekran kapalı) bir stres testi başlat; dönen halkalı görüntü penceresi açılır.'
    'menu.yuk.calismiyor'        = 'Yük testi araçları bu cihazda çalışmıyor; adım atlandı'
    'menu.yuk.baslatilamadi'     = 'yük testi araçları başlatılamadı'
    'menu.yuk.ikisi'             = 'İki test AYNI ANDA çalışacak: önce OCCT''yi başlat, hemen ardından FurMark''ı başlat (birini bitirmeyi bekleme).'
    'menu.yuk.izle_hwinfo'       = 'Birlikte yaklaşık 5 dakika çalıştır; HWiNFO''da CPU ve GPU "Maximum" sıcaklıklarını izle.'
    'menu.yuk.izle_occt'         = 'Birlikte yaklaşık 5 dakika çalıştır; CPU ve GPU en yüksek sıcaklıklarını OCCT''nin sağdaki izleme (Monitoring) panelinden izle.'
    'menu.yuk.izle_yok'          = 'Yaklaşık 5 dakika çalıştır; sıcaklık değeri görebildiğin bir yer varsa en yüksek değeri not et.'
    'menu.yuk.gozle'             = 'Fan sesi, ani performans düşüşü (throttling), donma, kapanma veya mavi ekran olup olmadığını gözle.'
    'menu.yuk.durdur'            = 'Süre dolunca testleri durdur: OCCT''de Stop düğmesine bas (düğme tekrar başlat simgesine döner), FurMark''ın görüntü penceresini kapat.'
    'menu.yuk.don'               = 'Testler durduktan sonra buraya dönüp Enter''a bas.'
    'menu.yuk.enter'             = 'Testi durdurunca Enter''a bas...'
    'menu.yuk.ve'                = ' ve '
    'menu.yuk.kapandi_not'       = 'Araçlar senin dışında kapandıysa, aşağıdaki "donma, çökme veya kapanma" sorusuna "E" diyebilirsin.'
    'menu.yuk.cpu_soru'          = 'En yüksek CPU sıcaklığı (°C)'
    'menu.yuk.gpu_soru'          = 'En yüksek GPU sıcaklığı (°C)'
    'menu.yuk.kararlilik_soru'   = 'Test sırasında donma, çökme veya kapanma oldu mu?'
    'menu.yuk.ne_oldu'           = 'Ne oldu?'
    'menu.yuk.kararlilik'        = 'Yük testi kararlılık'
    'menu.yuk.kararsiz'          = 'Yük testinde donma/çökme/kapanma bildirildi'
    'menu.yuk.kararli'           = 'Yük testinde donma/çökme görülmedi'
    'menu.yuk.kararlilik_atlandi' = 'Kararlılık sorusu atlandı'
    'menu.yuk.cpu_adim'          = 'CPU sıcaklığı'
    'menu.yuk.gpu_adim'          = 'GPU sıcaklığı'
    'menu.yuk.cpu_sonuc'         = 'Yük altında en yüksek CPU sıcaklığı {0} °C (eşik: {1})'
    'menu.yuk.gpu_sonuc'         = 'Yük altında en yüksek GPU sıcaklığı {0} °C (eşik: {1})'
    'menu.yuk.cpu_girilmedi'     = 'CPU sıcaklığı girilmedi'
    'menu.yuk.gpu_girilmedi'     = 'GPU sıcaklığı girilmedi'
    'menu.yuk.kapat_soru'        = 'OCCT ve FurMark pencerelerini kapatayım mı?'
    'menu.yuk.kapatildi'         = 'Yük testi araçları kapatıldı.'
    'menu.yuk.elle_kapat'        = 'OCCT ve FurMark''ı elle kapatmayı unutma.'
}
