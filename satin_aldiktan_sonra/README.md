# After purchase: long tests at home / Satın aldıktan sonra: evde yapılacak uzun testler

[English](#english) | [Türkçe](#türkçe)

## English

These tests can take a long time; run them at home after buying the laptop, without hurry. If you find a problem, contact the seller or the service before the return / warranty period ends.

### 1) Memory (RAM) test: MemTest86

The `MemTest86\` folder in this directory holds the PassMark MemTest86 USB image and the `imageUSB.exe` program (downloaded with menu option [5] Download / Update Tools, or manually from <https://www.memtest86.com/download.htm>).

> **Warning:** Use a **separate** USB stick for this. Writing the image **erases all data** on that stick. Never select the USB stick that holds this toolkit.

1. Plug in an empty USB stick (one that can be erased).
2. Run `imageUSB.exe` from the `MemTest86\` folder as administrator.
3. In the list, tick **only** that empty USB stick.
4. Select the `.img` file in the folder (e.g. `memtest86-usb.img`) as the image and write it with "Write".
5. Restart the laptop and press the boot menu key at startup. Usually, by brand:

   | Brand | Boot menu key |
   |---|---|
   | Dell / Lenovo / Acer / Toshiba | F12 |
   | HP | F9 (or Esc, then F9) |
   | Asus | Esc or F8 |
   | MSI | F11 |
   | Lenovo (some models) | Novo button / F12 |

6. Select the USB stick in the list. MemTest86 starts by itself.
7. Wait until at least 1 full pass is completed. Depending on the amount of memory this can take a few hours.
8. Expected result: 0 errors (`Errors: 0`). Even a single error points to a memory problem.

Note: If the laptop does not boot from USB while Secure Boot is on, you can turn Secure Boot off temporarily in the BIOS and turn it back on after the test.

### 2) Full disk surface scan (only for a mechanical HDD)

If the laptop has a spinning (mechanical) hard disk, run a full surface scan with Victoria from the toolkit's `araclar\Victoria\` folder.

1. Run Victoria as administrator.
2. Select the disk to test in the list on the right.
3. On the "Tests" tab choose the "Verify" (read-only) mode. **Do not** use "Write" or "Erase"; they delete data.
4. Start with "Scan" and wait until the scan finishes.
5. Red / orange blocks and an "Err" count are signs of a problem. On the SMART tab, "Reallocated Sectors" and "Pending Sectors" should be 0.

SSDs do not need a surface scan; the SMART / health percentage is enough (it is in the Quick Tour report).

### 3) Long battery test

1. Charge the battery to 100%.
2. Unplug the adapter; set the screen brightness to a medium level.
3. Use the laptop normally (web, video, office).
4. Note the start time; when the battery drops to 5–10%, note the end time.
5. Compare the result with the model's value when new.
6. In addition, this command in a command prompt creates a detailed report:
   ```
   powercfg /batteryreport
   ```
   The difference between "Design Capacity" and "Full Charge Capacity" in the report shows the battery wear.
7. There should be no sudden shutdown or large jump in the percentage during the test.

### 4) Clean Windows install (recommended)

A clean install is recommended to get rid of the previous owner's software and settings:

1. If there is no important data, prepare an installation USB on another computer with Microsoft's official Media Creation Tool.
2. During setup, delete all partitions and install clean.
3. On most devices the Windows product key is stored in the BIOS and activates automatically.
4. After installing, download the drivers from the manufacturer's support site (using the serial number).

### 5) BIOS update

1. Go to the manufacturer's support site with the serial number or the model.
2. Compare the installed BIOS version (in the BIOS screen or the Quick Tour report) with the latest version on the site.
3. If you update, keep the adapter plugged in and the battery charged; never turn the laptop off during the update.
4. You can also check the warranty status there.

---

## Türkçe

Bu testler uzun sürebilir; cihazı aldıktan sonra evde, acele etmeden yapın. Bir sorun bulursanız iade / garanti süresi dolmadan satıcı veya servis ile iletişime geçebilirsiniz.

### 1) Bellek (RAM) testi: MemTest86

Bu klasördeki `MemTest86\` klasöründe PassMark MemTest86'nın USB görüntüsü ve `imageUSB.exe` programı bulunur (menüdeki [5] Araçları İndir / Güncelle seçeneğiyle ya da <https://www.memtest86.com/download.htm> adresinden elle indirilir).

> **Dikkat:** Bu işlem için **ayrı** bir USB bellek kullanın. Yazma işlemi o USB bellekteki **tüm verileri siler**. Araç setinin bulunduğu USB belleği kesinlikle seçmeyin.

1. Boş (silinmesi sorun olmayan) bir USB bellek takın.
2. `MemTest86\` klasöründeki `imageUSB.exe` programını yönetici olarak çalıştırın.
3. Listeden **yalnızca** o boş USB belleği işaretleyin.
4. Görüntü dosyası olarak klasördeki `.img` dosyasını seçin (ör. `memtest86-usb.img`) ve "Write" ile yazdırın.
5. Bilgisayarı yeniden başlatın ve açılışta önyükleme (boot) menüsü tuşuna basın. Markaya göre genellikle:

   | Marka | Önyükleme menüsü tuşu |
   |---|---|
   | Dell / Lenovo / Acer / Toshiba | F12 |
   | HP | F9 (veya Esc, ardından F9) |
   | Asus | Esc veya F8 |
   | MSI | F11 |
   | Lenovo (bazı modeller) | Novo düğmesi / F12 |

6. Listeden USB belleği seçin. MemTest86 kendiliğinden başlar.
7. En az 1 tam geçiş (Pass) tamamlanana kadar bekleyin. Bellek miktarına göre bu birkaç saat sürebilir.
8. Beklenen sonuç: 0 hata (`Errors: 0`). Tek bir hata bile bellekte sorun olduğunu gösterir.

Not: Secure Boot açıkken USB'den açılmazsa BIOS'ta Secure Boot'u geçici olarak kapatıp test sonrasında tekrar açabilirsiniz.

### 2) Disk tam yüzey taraması (yalnızca mekanik HDD varsa)

Cihazda dönen (mekanik) bir sabit disk varsa, araç setindeki `araclar\Victoria\` klasöründeki Victoria programıyla tam yüzey taraması yapın.

1. Victoria'yı yönetici olarak çalıştırın.
2. Sağdaki listeden test edilecek diski seçin.
3. "Tests" sekmesinde "Verify" (salt okuma) modunu seçin. "Write" veya "Erase" seçeneklerini **kullanmayın**; veri siler.
4. "Scan" ile başlatın ve tarama bitene kadar bekleyin.
5. Kırmızı / turuncu bloklar ve "Err" sayısı sorun belirtisidir. SMART sekmesinde "Reallocated Sectors" ve "Pending Sectors" değerlerinin 0 olması beklenir.

SSD'lerde yüzey taraması gerekmez; SMART / sağlık yüzdesi yeterlidir (Hızlı Tur raporunda yer alır).

### 3) Uzun batarya testi

1. Bataryayı %100'e kadar şarj edin.
2. Adaptörü çıkarın; ekran parlaklığını orta düzeye ayarlayın.
3. Normal kullanım yapın (web, video, ofis).
4. Başlangıç saatini not alın; batarya %5-10'a düşünce bitiş saatini not alın.
5. Sonucu modelin yeni haldeki değeriyle kıyaslayın.
6. Ek olarak komut isteminde şu komut ayrıntılı bir rapor üretir:
   ```
   powercfg /batteryreport
   ```
   Rapordaki "Design Capacity" ile "Full Charge Capacity" arasındaki fark batarya yıpranmasını gösterir.
7. Test sırasında ani kapanma veya yüzdede büyük sıçrama olmamalıdır.

### 4) Temiz Windows kurulumu (önerilir)

Önceki sahibin yazılımlarından ve ayarlarından arınmak için temiz kurulum önerilir:

1. Önemli bir veriniz yoksa başka bir bilgisayarda Microsoft'un resmî "Medya Oluşturma Aracı" ile kurulum USB'si hazırlayın.
2. Kurulumda tüm bölümleri silip temiz kurun.
3. Windows ürün anahtarı çoğu cihazda BIOS'ta kayıtlıdır ve otomatik etkinleşir.
4. Kurulumdan sonra sürücüleri üreticinin destek sitesinden (seri numarasıyla) indirin.

### 5) BIOS güncellemesi

1. Üreticinin destek sitesine seri numarası veya model ile girin.
2. Yüklü BIOS sürümünü (BIOS ekranında veya Hızlı Tur raporunda) sitedeki en güncel sürümle karşılaştırın.
3. Güncelleme yapacaksanız adaptör takılı ve batarya dolu olsun; işlem sırasında cihazı kesinlikle kapatmayın.
4. Bu sırada garanti durumunu da sorgulayabilirsiniz.
