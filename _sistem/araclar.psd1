@{
    # =================================================================
    #  Third-party tool manifest - the SINGLE source of truth for tools.
    #  Used by: ortak.ps1 (tool lookup / compatibility), araclari_indir.ps1
    #  (downloader) and the README tool table.
    #  Binaries are never committed to the repository.
    #
    #  Klasor   : folder under the toolkit root where the tool lives
    #  Patterns : executable names, in order of preference (ARM64 > x64 > x86)
    #  Adlar    : process names used to detect whether the tool is running
    #  Surucu   : needs a kernel driver / direct hardware access (not on ARM64)
    #  Yonetici : meaningless without administrator rights
    #  Adimda   : used by a test step (otherwise only bundled for manual use)
    #  Sayfa    : official download page (shown to the user for manual download)
    #  Url      : direct download link (may change when the vendor releases a
    #             new version; the downloader falls back to Sayfa)
    #  Arsiv    : zip | rar | exe
    #  DosyaAdi : (optional, Arsiv = exe) file name to save the download as
    #  EngelOlabilir : (optional) the vendor site may block automated downloads;
    #             the downloader still tries, the README marks it as possibly manual
    #  Sha256   : (optional) expected SHA-256 of the downloaded file; the
    #             downloader rejects the file if it does not match. Only
    #             useful for version-pinned Url values.
    #  An empty Url means "manual download only" (e.g. GPU-Z needs a form).
    # =================================================================
    Araclar = @(
        @{ Anahtar = 'HWiNFO';          Ad = 'HWiNFO';          Klasor = 'araclar\HWiNFO64';        Patterns = @('HWiNFO_ARM64.exe', 'HWiNFO64.exe', 'HWiNFO32.exe', 'HWiNFO*.exe'); Adlar = @('HWiNFO64', 'HWiNFO32', 'HWiNFO_ARM64'); Surucu = $false; Yonetici = $false; Adimda = $true; EngelOlabilir = $true
           Sayfa = 'https://www.hwinfo.com/download/';                                  Url = 'https://www.hwinfo.com/files/hwi_860.zip'; Arsiv = 'zip' }
        @{ Anahtar = 'CrystalDiskInfo'; Ad = 'CrystalDiskInfo'; Klasor = 'araclar\CrystalDiskInfo'; Patterns = @('DiskInfoA64.exe', 'DiskInfo64.exe', 'DiskInfo32.exe', 'DiskInfo*.exe'); Adlar = @('DiskInfoA64', 'DiskInfo64', 'DiskInfo32'); Surucu = $false; Yonetici = $true; Adimda = $true; EngelOlabilir = $true
           Sayfa = 'https://crystalmark.info/en/software/crystaldiskinfo/';             Url = 'https://downloads.sourceforge.net/project/crystaldiskinfo/9.9.5/CrystalDiskInfo9_9_5.zip'; Arsiv = 'zip' }
        @{ Anahtar = 'CrystalDiskMark'; Ad = 'CrystalDiskMark'; Klasor = 'araclar\CrystalDiskMark'; Patterns = @('DiskMarkA64.exe', 'DiskMark64.exe', 'DiskMark32.exe', 'DiskMark*.exe'); Adlar = @('DiskMarkA64', 'DiskMark64', 'DiskMark32'); Surucu = $false; Yonetici = $false; Adimda = $true; EngelOlabilir = $true
           Sayfa = 'https://crystalmark.info/en/software/crystaldiskmark/';             Url = 'https://downloads.sourceforge.net/project/crystaldiskmark/9.0.3/CrystalDiskMark9_0_3.zip'; Arsiv = 'zip' }
        @{ Anahtar = 'TestMem5';        Ad = 'TestMem5';        Klasor = 'araclar\TestMem5';        Patterns = @('TM5.exe', 'TestMem5*.exe'); Adlar = @('TM5', 'TestMem5'); Surucu = $true; Yonetici = $false; Adimda = $true
           Sayfa = 'https://testmem.tz.ru/testmem5.htm';                                Url = 'https://testmem.tz.ru/tm5.rar'; Arsiv = 'rar' }
        @{ Anahtar = 'Victoria';        Ad = 'Victoria';        Klasor = 'araclar\Victoria';        Patterns = @('Victoria.exe', 'Victoria*.exe'); Adlar = @('Victoria'); Surucu = $true; Yonetici = $false; Adimda = $true
           Sayfa = 'https://hdd.by/victoria/';                                          Url = 'https://hdd.by/Victoria/Victoria537.zip'; Arsiv = 'zip' }
        @{ Anahtar = 'OCCT';            Ad = 'OCCT';            Klasor = 'araclar\OCCT';            Patterns = @('OCCT.exe', 'OCCT*.exe'); Adlar = @('OCCT'); Surucu = $true; Yonetici = $false; Adimda = $true
           Sayfa = 'https://www.ocbase.com/download';                                   Url = 'https://www.ocbase.com/download/edition:Personal/os:Windows'; Arsiv = 'exe'; DosyaAdi = 'OCCT.exe' }
        @{ Anahtar = 'FurMark';         Ad = 'FurMark';         Klasor = 'araclar\FurMark';         Patterns = @('FurMark_GUI.exe', 'FurMark*.exe', 'furmark*.exe'); Adlar = @('FurMark_GUI', 'furmark', 'FurMark'); Surucu = $true; Yonetici = $false; Adimda = $true
           Sayfa = 'https://geeks3d.com/furmark/downloads/';                            Url = 'https://geeks3d.com/dl/get/842'; Arsiv = 'zip' }
        @{ Anahtar = 'CPU-Z';           Ad = 'CPU-Z';           Klasor = 'araclar\CPU-Z';           Patterns = @('cpuz_x64.exe', 'cpuz*.exe'); Adlar = @('cpuz_x64', 'cpuz_x32'); Surucu = $true; Yonetici = $false; Adimda = $false
           Sayfa = 'https://www.cpuid.com/softwares/cpu-z.html';                        Url = 'https://download.cpuid.com/cpu-z/cpu-z_3.02.1-en.zip'; Arsiv = 'zip' }
        @{ Anahtar = 'GPU-Z';           Ad = 'GPU-Z';           Klasor = 'araclar\GPU-Z';           Patterns = @('GPU-Z*.exe'); Adlar = @('GPU-Z'); Surucu = $true; Yonetici = $true; Adimda = $false
           Sayfa = 'https://www.techpowerup.com/download/techpowerup-gpu-z/';           Url = ''; Arsiv = 'exe' }
        @{ Anahtar = 'BatteryInfoView'; Ad = 'BatteryInfoView'; Klasor = 'araclar\BatteryInfoView'; Patterns = @('BatteryInfoView.exe'); Adlar = @('BatteryInfoView'); Surucu = $false; Yonetici = $false; Adimda = $false
           Sayfa = 'https://www.nirsoft.net/utils/battery_information_view.html';      Url = 'https://www.nirsoft.net/utils/batteryinfoview-x64.zip'; Arsiv = 'zip' }
        @{ Anahtar = 'MemTest86';       Ad = 'MemTest86';       Klasor = 'satin_aldiktan_sonra\MemTest86'; Patterns = @('imageUSB.exe'); Adlar = @('imageUSB'); Surucu = $false; Yonetici = $true; Adimda = $false
           Sayfa = 'https://www.memtest86.com/download.htm';                            Url = 'https://www.memtest86.com/downloads/memtest86-usb.zip'; Arsiv = 'zip' }
    )
}
