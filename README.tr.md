# İkinci El Laptop Test Seti

USB bellekten çalışan, kurulum gerektirmeyen ve ikinci el bir Windows dizüstü bilgisayarı satın almadan önce satıcının yanında kontrol etmeye yarayan taşınabilir test seti.

🇬🇧 [English](README.md)

Araç seti, Windows'un zaten sahip olduğu donanım, güvenlik ve sağlık bilgilerini okur; kısa uygulamalı testlerde (ekran, klavye, hoparlör, kamera, şarj adaptörü) size adım adım yol gösterir ve sonuçların hepsini tek bir HTML raporda toplar. Arayüz Türkçe ve İngilizcedir.

## Ekran görüntüleri

| Ana menü | Stres Turu raporu |
|---|---|
| ![Ana menü ve uyumluluk bölümü](docs/screenshots/console-menu-tr.png) | ![Öne çıkanlar kutusunda bir DİKKAT bulgusu olan rapor](docs/screenshots/report-stress-tr.png) |
| **Otomatik kontroller: özet (İngilizce)** | **Rapor: sonuç tablosu (İngilizce)** |
| ![Otomatik kontroller sonrası özet tablo](docs/screenshots/auto-test-summary-en.png) | ![REPORT.html sonuç tablosu](docs/screenshots/report-results-en.png) |
| **Klavye ve touchpad test sayfası** | **Fiziksel kontrol listesi** |
| ![Klavye ve touchpad test sayfası](docs/screenshots/page-keyboard-en.png) | ![Fiziksel kontrol listesi](docs/screenshots/page-checklist-en.png) |

<details>
<summary>Diğer ekran görüntüleri</summary>

Konsolda güvenlik ve batarya adımları:

![Güvenlik ve batarya adımları](docs/screenshots/auto-test-steps-en.png)

Raporun üst kısmı (öne çıkanlar, özet, cihaz bilgisi):

![REPORT.html üst kısmı](docs/screenshots/report-top-en.png)

Ekran testi (başlangıç ekranı), hoparlör testi, kamera ve mikrofon testi:

![Ekran testi](docs/screenshots/page-display-en.png)
![Hoparlör testi](docs/screenshots/page-audio-en.png)
![Kamera ve mikrofon testi](docs/screenshots/page-camera-en.png)

</details>

Konsol görüntüleri yönetici izni olmadan alındı; bu yüzden bazı satırlar sınırlı modu gösteriyor. Test sayfalarının sağ üstündeki TR | EN düğmesiyle dil değiştirilebilir. Seri numarası ve yerel klasör yolları gizlenmiştir.

## Özellikler

**Ana menü**

| | Seçenek | Ne yapar |
|---|---|---|
| 1 | Hızlı Tur | Otomatik kontroller, ardından adım adım uygulamalı testler |
| 2 | Stres Turu | Disk hızı, RAM testi, HDD yüzey taraması, arka planda işlemci hızı kaydıyla CPU + GPU yük testi |
| 3 | Marka Donanım Testi (isteğe bağlı) | Algılanan markanın kendi yerleşik donanım testini gösterir |
| 4 | Raporu Göster | Son oluşturulan `RAPOR.html` dosyasını açar (İngilizcede `REPORT.html`) |
| 5 | Araçları İndir / Güncelle | Üçüncü taraf araçları resmî kaynaklarından indirir |
| 6 | Çıkış | |

**Hızlı Tur, otomatik bölüm**
- Sistem bilgisi: model, seri numarası, BIOS, işlemci, RAM (lehimli ya da yuvalı), ekran kartı, ekran paneli, diskler, Windows sürümü ve etkinleştirme, garanti sorgulama adresi
- Güvenlik: BIOS şifresi, Absolute / Computrace, kurumsal kayıt (Autopilot, MDM, Entra ID, etki alanı), BitLocker / cihaz şifreleme, TPM, Secure Boot
- Batarya: tasarım kapasitesi ile tam şarj kapasitesi (yıpranma), şarj döngüsü, anlık şarj durumu
- Disk sağlığı: S.M.A.R.T., SSD kullanılan ömür, toplam yazılan veri, çalışma saati
- Olay günlüğünden donanım hata geçmişi: mavi ekran, WHEA hataları, beklenmedik kapanma, bozuk blok, dosya sistemi bozulması
- Aygıt Yöneticisi hataları, Wi-Fi ve Bluetooth bağdaştırıcıları

**Hızlı Tur, uygulamalı bölüm**
- Ekran: ölü / takılı piksel ve ışık sızması için düz renkler, renk geçişleri ve desenler
- Ekran parlaklığı taraması
- Klavye ve touchpad (TR Q / US / DE düzenleri)
- Hoparlör: sol / sağ, frekans taraması, bas ton
- Kamera ve mikrofon
- Şarj testi: adaptörü çıkarıp takarsınız, araç şarj durumunu izler
- Fiziksel kontrol listesi: kasa, menteşeler, portlar, vidalar, etiketler, BIOS, belgeler

**Stres Turu**
- CrystalDiskMark (disk hızı), TestMem5 (RAM), Victoria yüzey taraması (yalnızca mekanik HDD varsa)
- OCCT (işlemci) ve FurMark (ekran kartı) birlikte çalışır; OCCT ya da HWiNFO'da gördüğünüz en yüksek sıcaklıkları girersiniz
- Arka planda işlemci yükü ve temel hıza göre işlemci hızı kaydedilir (`sicaklik_log.csv`); sürekli yükte hız düşüşü (throttling) buradan anlaşılır

**Sağlamlık**
- Hiçbir şey kurulmaz; test edilen bilgisayarda kalıcı bir değişiklik yapılmaz
- Çalıştırılamayan adım ATLANDI olarak işaretlenir ve tur devam eder
- Yönetici izni olmadan da çalışır, daha az veriyle (uyumluluk bölümü neyin sınırlı olduğunu söyler)
- S modunu ve ARM64 işlemciyi algılar, orada çalışamayan araçları atlar
- Windows hangi dilde olursa olsun çalışır
- Test sayfaları internet gerektirmeyen HTML dosyalarıdır, TR | EN dil düğmesi vardır

Her sonuç beş durumdan birini alır: **İYİ**, **DİKKAT**, **UYARI**, **BİLGİ**, **ATLANDI**. Raporun en üstündeki "Öne çıkanlar" kutusu UYARI ve DİKKAT bulgularını bir arada gösterir.

## Hızlı başlangıç

**Evde, bir kez**

1. Depoyu ZIP olarak indirip açın (Code → Download ZIP) ya da klonlayın:
   ```
   git clone https://github.com/fignupafya/used-laptop-test-kit.git
   ```
2. `BASLAT.bat` (Türkçe) ya da `START.bat` (İngilizce) dosyasına çift tıklayın.
3. **[5] Araçları İndir / Güncelle** seçeneğini seçin. Araçlar resmî kaynaklarından `araclar\` klasörüne iner (internet gerekir).
4. Otomatik indirilemeyen araçları elle indirin ve her birini gösterilen klasöre açın. Program dosyası (ör. `HWiNFO64.exe`) doğrudan o klasörün içinde olmalıdır.

   | Araç | Resmî sayfa | Hedef klasör |
   |---|---|---|
   | HWiNFO | <https://www.hwinfo.com/download/> | `araclar\HWiNFO64\` |
   | CrystalDiskInfo | <https://crystalmark.info/en/software/crystaldiskinfo/> | `araclar\CrystalDiskInfo\` |
   | CrystalDiskMark | <https://crystalmark.info/en/software/crystaldiskmark/> | `araclar\CrystalDiskMark\` |
   | GPU-Z | <https://www.techpowerup.com/download/techpowerup-gpu-z/> | `araclar\GPU-Z\` |

   HWiNFO, CrystalDiskInfo ve CrystalDiskMark şu anda otomatik indirmeye izin vermiyor; GPU-Z'nin doğrudan indirme bağlantısı yok. Araçların tam listesi: [`araclar/README.md`](araclar/README.md).
5. Cihaz başında nelerle karşılaşacağınızı görmek için kendi bilgisayarınızda bir prova yapın.
6. Klasörün **tamamını** bir USB belleğe kopyalayın. Klasör yapısını değiştirmeyin.

**Satıcının yanında**

1. USB belleği bilgisayara takın.
2. `BASLAT.bat` dosyasına çift tıklayın.
3. Yönetici izni sorusuna (UAC) "Evet" deyin. İzin verilmezse araç sınırlı modda çalışır.
4. Önce **[1] Hızlı Tur**, ardından **[2] Stres Turu** seçeneğini çalıştırın.
5. **[4] Raporu Göster** ile raporu açın. Raporlar USB bellekte `raporlar\` klasörüne kaydedilir.

`KONTROL_LISTESI.html` (fiziksel kontrol listesi) telefonun tarayıcısında tek başına da açılır; işaretler telefonda saklanır.

## Neler test edilir

| Kontrol | Nasıl | Değerlendirme |
|---|---|---|
| Windows etkinleştirme | Windows lisans bilgisi (WMI), BIOS'taki OEM anahtarı | Etkinse İYİ |
| BIOS şifresi | Üretici WMI'ı (HP, Lenovo, Dell) | Şifre tanımlıysa UYARI; okunamıyorsa BİLGİ (kontrol listesinde yer alır) |
| Absolute / Computrace | Ajan süreçleri ve dosyaları, üretici WMI'ından BIOS ayarı | İz bulunursa UYARI |
| Kurumsal kayıt | Autopilot, MDM, Entra ID, etki alanı izleri | Bulunursa UYARI ya da DİKKAT (yalnızca yerel izler görülebilir) |
| BitLocker | Birim şifreleme durumu | Disk şifreliyse DİKKAT |
| TPM / Secure Boot | Windows TPM ve Secure Boot durumu | Eski, kapalı ya da olmayan TPM için DİKKAT |
| Batarya yıpranması | `powercfg /batteryreport`: tasarım ve tam şarj kapasitesi | ≤ %20 İYİ, > %20 DİKKAT, > %40 UYARI |
| Şarj durumu / adaptör | Adaptörü çıkarıp takarken anlık şarj durumu | Gözleme göre raporlanır |
| Disk sağlığı | CrystalDiskInfo (yönetici) ya da Windows depolama güvenilirlik verisi | Kötü sağlık, yeniden atanmış / bekleyen sektör, NVMe kritik uyarısı için DİKKAT / UYARI |
| SSD kullanılan ömür | NVMe "Percentage Used" / S.M.A.R.T. | ≤ %20 İYİ, ≤ %50 BİLGİ, ≤ %80 DİKKAT, üstü UYARI |
| Donanım hata geçmişi | Olay günlüğü, son 180 gün | Son 90 günde mavi ekran ya da ölümcül WHEA hatası UYARI; tekrarlayan çökme, beklenmedik kapanma, bozuk blok, dosya sistemi hatası DİKKAT |
| Aygıt Yöneticisi | Hata kodu olan aygıtlar | Sorunlu aygıt için DİKKAT / UYARI |
| Wi-Fi / Bluetooth | Bağdaştırıcı durumu, görünen ağlar, sinyal | Çalışıyorsa İYİ |
| Ekran, klavye, ses, kamera, fiziksel | Test sayfaları, sizin cevabınız | Sorun bildirirseniz UYARI |
| RAM (TestMem5) | Test sonrası sizin cevabınız | Hata görüldüyse UYARI |
| Yükte CPU / GPU sıcaklığı | OCCT / HWiNFO'dan okuduğunuz en yüksek değerler | CPU: ≥ 90 °C DİKKAT, ≥ 98 °C UYARI. GPU: ≥ 87 °C DİKKAT, ≥ 95 °C UYARI |
| Hız düşüşü (throttling) | Temel hıza göre işlemci hızının arka plan kaydı | Sürekli yükte hız temel hızın %80'inin altına inerse DİKKAT |
| Yükte kararlılık | Sizin cevabınız (donma / çökme / kapanma) | Kararsızsa UYARI |

## Gereksinimler

- Windows 10 ya da 11 (x64 veya ARM64)
- Windows PowerShell 5.1 (Windows ile birlikte gelir)
- Tüm araçlarla birlikte USB bellekte yaklaşık 1,4 GB (bunun yaklaşık 1,1 GB'ı MemTest86 görüntüsüdür)
- İnternet yalnızca araçları indirmek için gerekir; testler çevrimdışı çalışır

## Gizlilik

- Raporlarda seri numarası, donanım bilgileri ve notlarınız bulunur. Raporlar USB bellekte `raporlar\` klasöründe kalır.
- Hiçbir şey bir yere yüklenmez. Araç seti, [5] ile sizin başlattığınız araç indirmeleri dışında ağ bağlantısı kurmaz.
- `raporlar/` klasörü `.gitignore` içindedir; depoyu çatallarsanız ya da katkıda bulunursanız raporlar depoya eklenmez.

## Güvenlik notları

- Stres testleri bilgisayarı ısıtır. Testleri kısa tutun, sıcaklıkları izleyin ve bir terslik görürseniz durdurun. Önce şarj adaptörünü takın.
- Marka donanım testi, bilgisayarı yalnızca sizin açık onayınızdan sonra yeniden başlatır. Önce cihaz sahibine sorun.
- MemTest86'nın `imageUSB` programı yazdığı USB belleği tamamen siler. Ayrı ve boş bir USB bellek kullanın; araç setinin bulunduğu belleği asla seçmeyin.

## Sınırlamalar

- Gerçek işlemci sıcaklığını sürücü olmadan okumanın bir yolu yoktur. Sıcaklığı OCCT ya da HWiNFO'da okuyup sorulduğunda girin.
- Windows'un bildirdiği ACPI termal bölge sıcaklığı çoğu cihazda sabit ya da yaklaşık bir değerdir; değer değişmiyorsa araç onu dikkate almaz.
- Kurumsal kayıt (Autopilot) bulutta tutulur; araç yalnızca yerel izleri görebilir.
- Otomatik indirmeler, üretici yeni sürüm yayımlayınca bozulabilen doğrudan bağlantılar kullanır. Bağlantıları [`_sistem/araclar.psd1`](_sistem/araclar.psd1) dosyasında güncelleyin ya da aracı elle indirin.
- Bazı tuşlar (Fn, medya tuşları) tarayıcıya sinyal göndermez; bu tuşları işlevine bakarak kontrol edin.
- Bir antivirüs programı ya da SmartScreen bir aracı engelleyebilir; o adım atlanır ve raporda belirtilir.
- Windows S modunda `.exe` araçlar çalışmaz; tarayıcı test sayfaları ve Windows'un kendi ölçümleri yine kullanılabilir.

## Satın aldıktan sonra

Evde yapılacak uzun testler (MemTest86, tam HDD yüzey taraması, uzun batarya testi, temiz Windows kurulumu, BIOS güncellemesi) [`satin_aldiktan_sonra/README.md`](satin_aldiktan_sonra/README.md) dosyasında anlatılır.

## Proje yapısı

```
BASLAT.bat / START.bat     başlatıcılar (Türkçe / İngilizce)
KONTROL_LISTESI.html       fiziksel kontrol listesi (telefonda da açılır)
_sistem/
  baslat.cmd               ortak başlatıcı: yönetici izni, PowerShell kontrolleri
  ana_menu.ps1             menü ve turlar (-Dil tr|en)
  araclari_indir.ps1       araç indirici
  araclar.psd1             araç listesi: klasörler, resmî sayfalar, indirme bağlantıları
  moduller/                kontrol modülleri (güvenlik, batarya, disk, rapor, ...)
  dil/                     arayüz metinleri (*.tr.psd1 / *.en.psd1)
  test_sayfalari/          çevrimdışı test sayfaları (ekran, klavye, ses, kamera)
araclar/                   üçüncü taraf araçlar (depoda yer almaz)
satin_aldiktan_sonra/      satın aldıktan sonraki testler; MemTest86 buraya iner
raporlar/                  raporlar (çalışırken oluşur, depoda yer almaz)
docs/screenshots/          bu dosyadaki ekran görüntüleri
```

## Üçüncü taraf araçlar

Araçlar bu depoda **yer almaz**. Her biri kendi sahibine aittir ve kendi lisansına tabidir; resmî sayfalarından indirin:

- [HWiNFO](https://www.hwinfo.com/download/)
- [CrystalDiskInfo](https://crystalmark.info/en/software/crystaldiskinfo/)
- [CrystalDiskMark](https://crystalmark.info/en/software/crystaldiskmark/)
- [TestMem5](https://testmem.tz.ru/testmem5.htm)
- [Victoria](https://hdd.by/victoria/)
- [OCCT](https://www.ocbase.com/download)
- [FurMark](https://geeks3d.com/furmark/downloads/)
- [CPU-Z](https://www.cpuid.com/softwares/cpu-z.html)
- [GPU-Z](https://www.techpowerup.com/download/techpowerup-gpu-z/)
- [BatteryInfoView](https://www.nirsoft.net/utils/battery_information_view.html)
- [MemTest86](https://www.memtest86.com/download.htm)

## Lisans

MIT. Ayrıntılar için [LICENSE](LICENSE) dosyasına bakın. Lisans bu araç setinin kendi betiklerini ve sayfalarını kapsar, üçüncü taraf araçları kapsamaz.
