# marka_testi.ps1 - Turkce metinler (UTF-8 BOM). {0}, {1} ... bicim yer tutuculari.
@{
    # --- Genel ---
    'marka_testi.adim'                 = 'Marka donanım testi'
    'marka_testi.bolum'                = 'Marka Donanım Testi'
    'marka_testi.bolum_istege'         = 'Marka Donanım Testi (isteğe bağlı)'
    'marka_testi.marka_testi'          = 'Marka testi'
    'marka_testi.okunamadi'            = '(okunamadı)'
    'marka_testi.cihaz'                = 'Cihaz'
    'marka_testi.etiket_uretici'       = 'Üretici'
    'marka_testi.etiket_model'         = 'Model'
    'marka_testi.etiket_arac'          = 'Tanılama aracı'
    'marka_testi.etiket_tus'           = 'Açılış tuşu'
    'marka_testi.etiket_oneri'         = 'Önerilen test'
    'marka_testi.adimlar_baslik'       = 'Adımlar – {0}'
    'marka_testi.not_modele_gore'      = 'Bu bilgi modele göre değişebilir; ekranda farklı bir tuş yazıyorsa ona göre davran.'
    'marka_testi.not_genel_kural'      = 'Ekranda başka tuş görünürse genel kural: {0}.'
    'marka_testi.ozet_yok'             = '{0}: bilinen yerleşik marka tanılama aracı yok'
    'marka_testi.ozet_windows'         = '{0}: marka tanılaması Windows uygulamasıyla – {1}'
    'marka_testi.ozet_uefi'            = '{0}: açılışta {1} – {2}'
    'marka_testi.secim_tekrar'         = 'Lütfen {0} yazıp Enter''a bas.'
    'marka_testi.secimin'              = 'Seçimin'
    'marka_testi.tanilamasi'           = '{0} tanılaması'

    # --- Sonucu elle kaydetme ---
    'marka_testi.sonuc_baslik'         = 'Marka testi sonucu:'
    'marka_testi.secenek_gecti'        = 'Tümü geçti (hata yok)'
    'marka_testi.secenek_hata'         = 'Hata kodu / hata mesajı verdi'
    'marka_testi.secenek_yapilmadi'    = 'Yapılmadı'
    'marka_testi.sonuc_gecti'          = '{0}: tüm testler geçti'
    'marka_testi.hata_kodu_soru'       = 'Hata kodu / mesajı (fotoğraftaki gibi)'
    'marka_testi.sonuc_hata'           = '{0}: hata kodu verdi'
    'marka_testi.sonuc_hata_not'       = 'Hata kodunun anlamı üreticinin destek sayfasından veya servisten öğrenilebilir; ekran fotoğrafını sakla.'
    'marka_testi.sonuc_yapilmadi'      = '{0}: yapılmadı'

    # --- Rapor ---
    'marka_testi.rapor_kaydedildi'     = 'Rapor kaydedildi.'
    'marka_testi.rapor_modul_yok'      = 'Rapor modülü yüklü değil; rapor kaydedilemedi.'
    'marka_testi.rapor_yazilamadi'     = 'Rapor yazılamadı – {0}'

    # --- Yeniden baslatma ---
    'marka_testi.deneme_modu'          = '[deneme modu] çalıştırılmadı: shutdown {0}'
    'marka_testi.yb_secenekler'        = 'Yeniden başlatma seçenekleri:'
    'marka_testi.yb_fw'                = 'BIOS/UEFI ekranına yeniden başlat'
    'marka_testi.yb_fw_yok'            = '(bu cihazda kullanılamıyor: eski BIOS modu)'
    'marka_testi.yb_normal'            = 'Normal yeniden başlat (tuşa kendim basacağım: {0})'
    'marka_testi.yb_iptal'             = 'İptal'
    'marka_testi.yb_not_fw'            = 'Bu markada tanılama BIOS/UEFI ekranının içinde: [1] uygun.'
    'marka_testi.yb_not_tus'           = 'Bu markada tanılama açılış tuşuyla açılıyor: [2] önerilir; yeniden başlarken {0} tuşuna bas.'
    'marka_testi.yb_eski_bios'         = 'Bu cihaz eski BIOS modunda; doğrudan BIOS ekranına başlatma desteklenmiyor. Normal yeniden başlatma kullanılabilir.'
    'marka_testi.yb_secim_2_3'         = 'Normal yeniden başlatma için 2, iptal için 3'
    'marka_testi.yb_uyari'             = 'Açık tüm programlar kapanacak; kaydedilmemiş işler kaybolur. Bu pencere de kapanacak.'
    'marka_testi.yb_onay'              = 'Şimdi yeniden başlatılsın mı?'
    'marka_testi.yb_soru'              = 'Yeniden başlatmak istiyor musun?'
    'marka_testi.yol_fw'               = 'BIOS/UEFI ekranına'
    'marka_testi.yol_normal'           = 'normal'
    'marka_testi.not_yol'              = ' · yeniden başlatma: {0}'
    'marka_testi.fw_basarisiz'         = 'Doğrudan BIOS/UEFI ekranına yeniden başlatılamadı (cihaz desteklemiyor veya yetki gerekli).'
    'marka_testi.normal_soru'          = 'Normal yeniden başlatma yapılsın mı? (açılışta {0} tuşuna sen basacaksın)'
    'marka_testi.not_kendin'           = 'İstersen Windows''u kendin yeniden başlatıp açılışta yukarıdaki tuşa basabilirsin.'
    'marka_testi.birazdan'             = 'Bilgisayar birkaç saniye içinde yeniden başlayacak.'
    'marka_testi.ekran_karardiginda'   = 'Ekran karardığı anda {0} tuşuna art arda basmaya başla.'
    'marka_testi.bios_acilinca'        = 'BIOS/UEFI ekranı açılınca yukarıdaki adımları izle.'
    'marka_testi.test_bitince'         = 'Test bitince Windows açıldığında aracı yeniden başlatıp "{0}" bölümünde sonucu girebilirsin.'
    'marka_testi.deger_iptal'          = 'Marka testi talimatları gösterildi (yeniden başlatma iptal edildi)'
    'marka_testi.deger_onaylanmadi'    = 'Marka testi talimatları gösterildi (yeniden başlatma onaylanmadı)'
    'marka_testi.deger_yapilmadi'      = 'Marka testi talimatları gösterildi (yeniden başlatma yapılmadı)'
    'marka_testi.deger_basladi'        = 'Marka testi yeniden başlatma ile başlatıldı; sonuç cihaz ekranında'

    # --- Ana akis ---
    'marka_testi.oto_talimat'          = 'Talimat: {0} (otomatik modda yeniden başlatma yapılmaz)'
    'marka_testi.giris_not'            = 'Üreticinin kendi donanım testi, Windows dışında çalışır ve bazı arızaları daha net gösterir.'
    'marka_testi.once_soru'            = 'Marka testini zaten yaptın mı?'
    'marka_testi.windows_not'          = 'Bu markada test Windows içinden yapılır; yeniden başlatma gerekmez.'
    'marka_testi.uygulama_soru'        = 'Testi şimdi uygulamayla yapacak mısın?'
    'marka_testi.test_bitince_enter'   = 'Test bitince buraya dönüp Enter''a bas...'
    'marka_testi.deger_gosterildi'     = 'Marka testi talimatları gösterildi'
    'marka_testi.deger_atlandi'        = 'Marka testi – kullanıcı tarafından atlandı'
    'marka_testi.hata_on'              = 'Marka testi – {0}'
    'marka_testi.bilmen_gerekenler'    = 'Bilmen gerekenler'
    'marka_testi.bilgi1'               = 'Bu test için bilgisayarın yeniden başlatılması gerekir; önce satıcının iznini al.'
    'marka_testi.bilgi2'               = 'Yeniden başlatınca bu pencere ve açık tüm programlar kapanır.'
    'marka_testi.bilgi3'               = 'Test sonucu laptopun kendi ekranında görünür; sonucu telefonla fotoğrafla.'
    'marka_testi.bilgi4'               = 'Windows tekrar açılınca aracı yeniden başlatıp bu bölümde "zaten yaptım" diyerek sonucu girebilirsin.'

    # --- Marka tablosu: ortak metinler ---
    'marka_testi.sarj_tak'             = 'Şarj adaptörünü tak.'
    'marka_testi.foto_kod'             = 'Sonuç ekranını telefonla fotoğrafla; hata kodu varsa not et.'
    'marka_testi.foto_ekran'           = 'Sonuç ekranını telefonla fotoğrafla.'
    'marka_testi.foto_sonuc'           = 'Sonucu telefonla fotoğrafla.'
    'marka_testi.arac_windows'         = '{0} (Windows uygulaması)'
    'marka_testi.oneri_varsa'          = '{0} (varsa).'
    'marka_testi.tus_genel'            = 'genelde F2 / F10 / F12 / Esc'
    'marka_testi.tus_uefi_bilinmiyor'  = '(yerleşik UEFI testi bilinmiyor)'
    'marka_testi.tus_uefi_genelde_yok' = '(yerleşik UEFI testi genellikle yok)'

    # Lenovo ThinkPad / ThinkCentre
    'marka_testi.lenovo_think_arac'    = 'Lenovo UEFI Diagnostics (yerleşik)'
    'marka_testi.lenovo_think_adim2'   = 'Bilgisayar açılırken (işletim sistemi yüklenmeden) hemen F10 tuşuna art arda bas.'
    'marka_testi.lenovo_think_adim3'   = 'Lenovo UEFI Diagnostics ekranı açılır; ekrandaki yönergelerle tüm cihazlar için hızlı testi başlat.'
    'marka_testi.lenovo_think_adim4'   = 'Zaman varsa kapsamlı (extended) testi de seçebilirsin.'
    'marka_testi.lenovo_think_adim6'   = 'Esc ile çık; bilgisayar kendiliğinden yeniden başlar.'
    'marka_testi.lenovo_think_oneri'   = 'Önce hızlı test; vakit varsa kapsamlı test.'
    'marka_testi.lenovo_think_not1'    = 'F10 açmazsa açılışta F12 (Boot Menu) içinde "Diagnostics" seçeneğine bak.'

    # Lenovo IdeaPad / Legion / Yoga / ThinkBook
    'marka_testi.lenovo_idea_arac'     = 'Lenovo UEFI Diagnostics (modele göre)'
    'marka_testi.lenovo_idea_tus'      = 'F11 (genellikle)'
    'marka_testi.lenovo_idea_adim2'    = 'Bilgisayar açılırken hemen F11 tuşuna art arda bas (Lenovo belgelerine göre Idea ailesinde tanılama tuşu genellikle F11).'
    'marka_testi.lenovo_idea_adim3'    = 'Tanılama ekranı açılırsa tüm cihazlar için hızlı testi başlat.'
    'marka_testi.lenovo_idea_oneri'    = 'Hızlı test yeterli; vakit varsa kapsamlı test.'
    'marka_testi.lenovo_idea_not1'     = 'Bazı modellerde F11 çalışmayabilir; o durumda F10 dene.'
    'marka_testi.lenovo_idea_not2'     = 'Yerleşik tanılama yoksa Windows''ta Lenovo Vantage uygulamasındaki donanım taraması kullanılabilir.'
    'marka_testi.lenovo_idea_not3'     = 'Novo düğmesi menüsü (küçük delik/düğme) BIOS ve kurtarma içindir; "System Recovery" seçme.'

    # HP
    'marka_testi.hp_adim1'             = 'Bilgisayar açılırken Esc tuşuna art arda bas; Başlangıç Menüsü (Startup Menu) açılır.'
    'marka_testi.hp_adim2'             = 'F2 ile "System Diagnostics" (HP PC Hardware Diagnostics UEFI) seç.'
    'marka_testi.hp_adim3'             = 'Bileşen testleri veya sistem testleri altından hızlı testi (Quick Test) başlat; vakit varsa kapsamlı testi seç.'
    'marka_testi.hp_adim4'             = 'Hata bulunursa 24 haneli bir arıza kimliği (Failure ID) gösterilir; telefonla fotoğrafla.'
    'marka_testi.hp_adim5'             = 'Testi durdurmak için Esc.'
    'marka_testi.hp_oneri'             = 'Sistem testleri > hızlı test.'

    # Dell / Alienware
    'marka_testi.dell_arac'            = 'SupportAssist ön yükleme tanılaması (ePSA)'
    'marka_testi.dell_adim1'           = 'Dell logosu görünürken F12 tuşuna art arda bas (tek seferlik önyükleme menüsü).'
    'marka_testi.dell_adim2'           = 'Listeden "Diagnostics" seç; hızlı test kendiliğinden başlar.'
    'marka_testi.dell_adim3'           = 'Ekrandaki soruları (ekran, fan vb.) yanıtla; isterseniz gelişmiş (Advanced) testlere geçebilirsin.'
    'marka_testi.dell_adim4'           = 'Hata olursa hata kodunu (error code) ve doğrulama kodunu (validation code) telefonla fotoğrafla.'
    'marka_testi.dell_oneri'           = 'Hızlı test (otomatik başlar).'
    'marka_testi.dell_not1'            = 'Bazı Latitude modellerinde tanılama güç düğmesi kombinasyonuyla da açılabiliyor; en genel yol F12.'

    # ASUS
    'marka_testi.asus_arac'            = 'ASUS System Diagnostics (UEFI BIOS içinde) / MyASUS'
    'marka_testi.asus_tus'             = 'F2 (veya Esc > Enter Setup)'
    'marka_testi.asus_adim1'           = 'Açılışta F2''ye art arda bas (veya Esc > "Enter Setup") ve UEFI BIOS ekranına gir.'
    'marka_testi.asus_adim2'           = 'Tüketici modellerinde "System Diagnostics"; kurumsal modellerde F5 / "ADT"; oyun modellerinde F7 > Advanced > "ASUS System Diagnostics" seç.'
    'marka_testi.asus_adim3'           = 'Önce hızlı testleri (SSD, bellek, fan, güç) çalıştır.'
    'marka_testi.asus_oneri'           = 'Hızlı testler (SSD, bellek, fan, güç).'
    'marka_testi.asus_not1'            = 'Bu menü genellikle Intel 12. nesil / AMD Ryzen 6000 ve sonrası modellerde bulunur.'
    'marka_testi.asus_not2'            = 'Yoksa yeniden başlatma gerekmez: Windows''ta MyASUS > Sistem Tanılama > Donanım Kontrolü (tek tıkla tanılama).'

    # Huawei
    'marka_testi.huawei_arac'          = 'HUAWEI yerleşik tanılama (F10 kurtarma ekranı > Diagnosis)'
    'marka_testi.huawei_adim1'         = 'Yalnızca şarj adaptörü takılı kalsın (diğer çevre birimlerini çıkar).'
    'marka_testi.huawei_adim2'         = 'Güç düğmesine bas ve hemen F10''u basılı tut; HUAWEI kurtarma ekranı açılır.'
    'marka_testi.huawei_adim3'         = 'Kısa ön kontrolden sonra "Diagnosis" (Tanılama) seçeneği etkinleşir; ona tıkla, sonra sağ üstte "Start"a bas.'
    'marka_testi.huawei_adim4'         = 'Sol üstteki sayaç 100''e ulaşınca sağ üstte "Complete" = sorun bulunmadı, "Error" = olası donanım arızası.'
    'marka_testi.huawei_adim5'         = 'Sonucu telefonla fotoğrafla; "Back" > "Continue" ile Windows''a dön.'
    'marka_testi.huawei_oneri'         = 'Diagnosis > Start (tek test).'
    'marka_testi.huawei_not1'          = 'ÖNEMLİ: "Recovery" (Kurtarma) seçeneğine BASMA – fabrika ayarlarına döner ve cihazdaki veriler silinir.'

    # Honor
    'marka_testi.honor_arac'           = 'Yerleşik tanılama (Huawei''ye benzer, modele göre)'
    'marka_testi.honor_tus'            = 'F10 (genellikle)'
    'marka_testi.honor_adim1'          = 'Yalnızca şarj adaptörü takılı kalsın.'
    'marka_testi.honor_adim2'          = 'Güç düğmesine bas ve hemen F10''u basılı tut; kurtarma/tanılama ekranı açılabilir.'
    'marka_testi.honor_adim3'          = 'Ekranda "Diagnosis" / tanılama seçeneği varsa onu seç ve testi başlat.'
    'marka_testi.honor_oneri'          = 'Tanılama seçeneği varsa tek test.'
    'marka_testi.honor_not1'           = 'ÖNEMLİ: "Recovery" / fabrika ayarlarına dönüş seçeneklerine BASMA – veriler silinir.'
    'marka_testi.honor_not2'           = 'Açılmazsa Windows''taki Honor PC Manager uygulamasında donanım kontrolü olabilir.'

    # Samsung
    'marka_testi.samsung_tus'          = 'F5 (veya F2 > Advanced > PC UEFI Diagnostics)'
    'marka_testi.samsung_adim1'        = 'Güç düğmesine bastıktan sonra Samsung logosu çıkmadan F5''e art arda bas; PC Diagnostics açılır.'
    'marka_testi.samsung_adim2'        = 'Açılmazsa F2 ile BIOS''a gir > Advanced > "PC UEFI Diagnostics".'
    'marka_testi.samsung_adim3'        = '"Test all" (tümünü test et) seç; başarısız öğeler turuncu işaretlenir.'
    'marka_testi.samsung_not1'         = 'Eski modellerde bu menü olmayabilir; Windows''taki Samsung PC Diagnostics uygulaması kullanılabilir.'

    # Microsoft Surface
    'marka_testi.surface_tus'          = '(UEFI: kapalıyken Ses Açma + Güç)'
    'marka_testi.surface_adim1'        = 'Surface UEFI ekranı (kapalıyken Ses Açma tuşunu basılı tutup Güç''e bas) genellikle yalnızca ayarları ve donanım bilgisini gösterir; yerleşik donanım testi yoktur.'
    'marka_testi.surface_adim2'        = 'Donanım testi için Microsoft''un "Surface Diagnostic Toolkit" uygulaması kullanılır (indirme gerektirir).'
    'marka_testi.surface_adim3'        = 'Windows''taki "Surface" uygulamasından cihaz bilgisine ve garanti durumuna bakılabilir.'

    # Apple
    'marka_testi.apple_marka'          = 'Apple (Boot Camp ile Windows)'
    'marka_testi.apple_tus'            = 'D (basılı tut)'
    'marka_testi.apple_adim1'          = 'Yalnızca Intel işlemcili Mac donanımında: yeniden başlarken D tuşunu basılı tut.'
    'marka_testi.apple_adim2'          = 'Apple Diagnostics kendiliğinden çalışır; sonunda bir referans kodu gösterir.'
    'marka_testi.apple_adim3'          = 'Referans kodunu telefonla fotoğrafla.'
    'marka_testi.apple_oneri'          = 'Apple Diagnostics (otomatik).'
    'marka_testi.apple_not1'           = 'Windows açılışta seçiliyse Option tuşuyla diskin seçilmesi gerekebilir.'

    # Fujitsu
    'marka_testi.fujitsu_arac'         = 'Fujitsu tanılama programı (Boot Menu)'
    'marka_testi.fujitsu_adim1'        = 'FUJITSU logosu görünürken F12''ye art arda bas; önyükleme menüsü (Boot Menu) açılır.'
    'marka_testi.fujitsu_adim2'        = 'Listeden tanılama programını (Diagnostic Program) seç.'
    'marka_testi.fujitsu_adim3'        = 'Donanım kontrolü çalışır; bittiğinde sonucu telefonla fotoğrafla, hata kodu varsa not et.'
    'marka_testi.fujitsu_oneri'        = 'Tanılama programı (tek test).'
    'marka_testi.fujitsu_not1'         = 'Menü ilk denemede çıkmazsa yeniden başlatıp F12''ye birkaç kez bas.'

    # Toshiba / Dynabook
    'marka_testi.dynabook_adim1'       = 'Başlat menüsünde "PC Diagnostic Tool" ara (yüklüyse).'
    'marka_testi.dynabook_adim2'       = 'Test edilecek bileşenleri seç ve testi başlat (Start Diagnostic).'
    'marka_testi.dynabook_oneri'       = 'Tüm bileşenler.'
    'marka_testi.dynabook_not1'        = 'Yeni Dynabook modellerinde bu uygulama yüklü olmayabilir.'

    # Acer
    'marka_testi.acer_adim1'           = 'Acer''ın çoğu modelinde açılışta çalışan yerleşik bir donanım testi bulunmuyor gibi görünüyor.'
    'marka_testi.acer_adim2'           = 'Windows''ta Acer Care Center (yeni modellerde AcerSense) uygulaması varsa "Checkup" / kontrol bölümünü çalıştır.'

    # MSI
    'marka_testi.msi_adim1'            = 'MSI dizüstülerinde açılışta çalışan yerleşik donanım testi genellikle bulunmuyor.'
    'marka_testi.msi_adim2'            = 'Windows''ta MSI Center (eski modellerde Dragon Center) varsa destek (Support) bölümündeki tanılama araçlarına bak.'

    # Bilinen araci olmayan markalar (Medion, Xiaomi, Casper, Monster)
    'marka_testi.yok_arac'             = '(bilinen yerleşik tanılama aracı yok)'
    'marka_testi.yok_adim1'            = 'Bu marka için yerleşik bir donanım tanılama aracı bilinmiyor.'
    'marka_testi.yok_adim2'            = 'Bu araç setinin kendi testleri (disk, batarya, RAM, yük testi) bu boşluğu büyük ölçüde kapatır.'
    'marka_testi.yok_oneri'            = 'Araç setinin kendi testleri.'
    'marka_testi.yok_not1'             = 'İstersen BIOS''a girip (genelde F2 veya Del) disk, bellek ve bataryanın tanındığını kontrol edebilirsin.'

    # Bilinmeyen marka (genel yonerge)
    'marka_testi.genel_marka'          = 'Bilinmeyen marka'
    'marka_testi.genel_arac'           = 'Üreticinin yerleşik tanılaması (varsa)'
    'marka_testi.genel_adim1'          = 'Açılışta ekranda yazan tuşlara bak; {0}.'
    'marka_testi.genel_adim2'          = 'Önyükleme menüsünde (genelde F12 veya Esc) "Diagnostics" / "Tanılama" seçeneği varsa onu seç.'
    'marka_testi.genel_adim3'          = 'Yoksa BIOS''ta (genelde F2 veya Del) "Diagnostics" adlı bir bölüm olup olmadığına bak.'
    'marka_testi.genel_adim4'          = 'Test sonucu ekranını telefonla fotoğrafla.'
    'marka_testi.genel_oneri'          = 'Varsa hızlı test.'
    'marka_testi.genel_not1'           = '"Recovery", "Reset" veya fabrika ayarlarına dönüş seçeneklerine BASMA – veriler silinebilir.'
}
