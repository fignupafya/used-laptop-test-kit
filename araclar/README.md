# araclar/

**TR** - Bu klasör test setinin kullandığı üçüncü taraf araçları içerir. Araçların program dosyaları depoya eklenmez; resmî sayfalarından indirilir.

- Otomatik: ana menüdeki araç indirme seçeneği ya da `powershell -NoProfile -ExecutionPolicy Bypass -File _sistem\araclari_indir.ps1` (`-Sadece HWiNFO,OCCT`, `-Zorla`, `-Dil en`).
- Elle: aracı aşağıdaki resmî sayfadan indirin ve tablodaki klasöre açın; program dosyası (ör. `HWiNFO64.exe`) doğrudan klasörün içinde olmalı.

**EN** - This folder holds the third-party tools used by the test kit. Their binaries are not committed to the repository; download them from the official pages.

- Automatic: the tool download option in the main menu, or `powershell -NoProfile -ExecutionPolicy Bypass -File _sistem\araclari_indir.ps1` (`-Sadece HWiNFO,OCCT`, `-Zorla`, `-Dil en`).
- Manual: download the tool from the official page below and extract it into the folder shown; the program file (e.g. `HWiNFO64.exe`) must be directly inside that folder.

| Araç / Tool | Klasör / Folder | Program dosyası / Program file | Resmî sayfa / Official page | Otomatik / Automatic |
|---|---|---|---|---|
| HWiNFO | `araclar/HWiNFO64/` | `HWiNFO_ARM64.exe, HWiNFO64.exe, HWiNFO32.exe` | <https://www.hwinfo.com/download/> | denenir; site engelleyebilir, gerekirse elle / tried; site may block it, then manual |
| CrystalDiskInfo | `araclar/CrystalDiskInfo/` | `DiskInfoA64.exe, DiskInfo64.exe, DiskInfo32.exe` | <https://crystalmark.info/en/software/crystaldiskinfo/> | denenir; site engelleyebilir, gerekirse elle / tried; site may block it, then manual |
| CrystalDiskMark | `araclar/CrystalDiskMark/` | `DiskMarkA64.exe, DiskMark64.exe, DiskMark32.exe` | <https://crystalmark.info/en/software/crystaldiskmark/> | denenir; site engelleyebilir, gerekirse elle / tried; site may block it, then manual |
| TestMem5 | `araclar/TestMem5/` | `TM5.exe` | <https://testmem.tz.ru/testmem5.htm> | evet / yes |
| Victoria | `araclar/Victoria/` | `Victoria.exe` | <https://hdd.by/victoria/> | evet / yes |
| OCCT | `araclar/OCCT/` | `OCCT.exe` | <https://www.ocbase.com/download> | evet / yes |
| FurMark | `araclar/FurMark/` | `FurMark_GUI.exe` | <https://geeks3d.com/furmark/downloads/> | evet / yes |
| CPU-Z | `araclar/CPU-Z/` | `cpuz_x64.exe` | <https://www.cpuid.com/softwares/cpu-z.html> | evet / yes |
| GPU-Z | `araclar/GPU-Z/` | `GPU-Z*.exe` | <https://www.techpowerup.com/download/techpowerup-gpu-z/> | hayır, elle / no, manual |
| BatteryInfoView | `araclar/BatteryInfoView/` | `BatteryInfoView.exe` | <https://www.nirsoft.net/utils/battery_information_view.html> | evet / yes |
| MemTest86 | `satin_aldiktan_sonra/MemTest86/` | `imageUSB.exe` | <https://www.memtest86.com/download.htm> | evet / yes |

MemTest86 `satin_aldiktan_sonra/MemTest86/` klasörüne iner (satın aldıktan sonra yapılacak uzun bellek testi). / MemTest86 goes to `satin_aldiktan_sonra/MemTest86/` (long memory test to run after purchase).

Doğrudan bağlantılar sürüme bağlıdır; üretici yeni sürüm yayımlayınca otomatik indirme başarısız olabilir. Bu durumda resmî sayfadan elle indirin. / Direct links are version-specific; when a vendor publishes a new version the automatic download may fail. Download manually from the official page in that case.

Liste kaynağı / Source of this list: `_sistem/araclar.psd1`.
