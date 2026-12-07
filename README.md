# Used Laptop Test Kit

A portable, no-install toolkit that runs from a USB stick and checks a used Windows laptop at the seller's place before you buy it.

🇹🇷 [Türkçe](README.tr.md)

The toolkit reads the hardware, security and health information Windows already has, walks you through short hands-on tests (display, keyboard, speakers, camera, charger) and writes everything into one HTML report. The interface is in English and Turkish.

## Screenshots

| Main menu | Automatic checks: summary |
|---|---|
| ![Main menu with the compatibility block](docs/screenshots/console-menu-en.png) | ![Summary table and highlights after the automatic checks](docs/screenshots/auto-test-summary-en.png) |
| **Report: highlights, summary, device information** | **Report: results by check** |
| ![Top of REPORT.html](docs/screenshots/report-top-en.png) | ![Results table in REPORT.html](docs/screenshots/report-results-en.png) |
| **Keyboard and touchpad test page** | **Physical checklist** |
| ![Keyboard and touchpad test page](docs/screenshots/page-keyboard-en.png) | ![Physical checklist page](docs/screenshots/page-checklist-en.png) |

<details>
<summary>More screenshots</summary>

Security and battery steps in the console:

![Security and battery steps](docs/screenshots/auto-test-steps-en.png)

Display test (start screen), speaker test, camera and microphone test:

![Display test](docs/screenshots/page-display-en.png)
![Speaker test](docs/screenshots/page-audio-en.png)
![Camera and microphone test](docs/screenshots/page-camera-en.png)

Turkish main menu, and a Turkish Stress Tour report with one CAUTION item in the highlights box:

![Turkish main menu](docs/screenshots/console-menu-tr.png)
![Turkish stress tour report](docs/screenshots/report-stress-tr.png)

</details>

The console screenshots were taken without administrator rights, so some lines show the reduced-data mode. The serial number and local paths are masked.

## Features

**Main menu**

| | Option | What it does |
|---|---|---|
| 1 | Quick Tour | Automatic checks, then guided hands-on tests |
| 2 | Stress Tour | Disk speed, RAM test, HDD surface scan, CPU + GPU load with a background CPU speed log |
| 3 | Brand Hardware Test (optional) | Shows the manufacturer's built-in hardware diagnostics for the detected brand |
| 4 | Show Report | Opens the most recent `REPORT.html` (`RAPOR.html` in Turkish) |
| 5 | Download / Update Tools | Downloads the third-party tools from their official sources |
| 6 | Exit | |

**Quick Tour, automatic part**
- System information: model, serial number, BIOS, CPU, RAM (soldered or slotted), GPU, display panel, disks, Windows edition and activation, warranty lookup address
- Security: BIOS password, Absolute / Computrace, enterprise enrollment (Autopilot, MDM, Entra ID, domain), BitLocker / device encryption, TPM, Secure Boot
- Battery: design vs. full-charge capacity (wear), cycle count, current charge state
- Disk health: S.M.A.R.T. and SSD life used, total written, power-on hours
- Hardware error history from the event log: blue screens, WHEA errors, unexpected shutdowns, bad blocks, file system corruption
- Device Manager errors, Wi-Fi and Bluetooth adapters

**Quick Tour, guided part**
- Display: solid colors, gradients and patterns for dead/stuck pixels and light bleed
- Brightness sweep
- Keyboard and touchpad (TR Q / US / DE layouts)
- Speakers: left/right, frequency sweep, bass tone
- Camera and microphone
- Charger test: unplug and plug the adapter, the tool watches the charge state
- Physical checklist: case, hinges, ports, screws, labels, BIOS, documents

**Stress Tour**
- CrystalDiskMark (disk speed), TestMem5 (RAM), Victoria surface scan (only if a mechanical HDD is present)
- OCCT (CPU) and FurMark (GPU) running together; you enter the peak temperatures read from OCCT or HWiNFO
- A background log (`sicaklik_log.csv`) of CPU load and CPU speed relative to base speed, used to detect throttling under sustained load

**Robustness**
- Nothing is installed; nothing is changed permanently on the laptop being tested
- A step that cannot run is marked SKIPPED and the tour continues
- Works without administrator rights, with less data (the compatibility block says what is limited)
- Detects S mode and ARM64 and skips the tools that cannot run there
- Works with any Windows display language
- Test pages are offline HTML files with a TR | EN switch

Every result gets one of five status badges: **GOOD**, **CAUTION**, **WARNING**, **INFO**, **SKIPPED**. The report starts with a "Highlights" box that collects the WARNING and CAUTION items.

## Quick start

**At home, once**

1. Download the repository as a ZIP (Code → Download ZIP) and extract it, or clone it:
   ```
   git clone https://github.com/fignupafya/used-laptop-test-kit.git
   ```
2. Double-click `START.bat` (English) or `BASLAT.bat` (Turkish).
3. Choose **[5] Download / Update Tools**. The tools are downloaded from their official sources into `araclar\` (needs internet).
4. Download the tools that cannot be fetched automatically by hand, and extract each into the folder shown. The program file (for example `HWiNFO64.exe`) must sit directly inside that folder.

   | Tool | Official page | Target folder |
   |---|---|---|
   | HWiNFO | <https://www.hwinfo.com/download/> | `araclar\HWiNFO64\` |
   | CrystalDiskInfo | <https://crystalmark.info/en/software/crystaldiskinfo/> | `araclar\CrystalDiskInfo\` |
   | CrystalDiskMark | <https://crystalmark.info/en/software/crystaldiskmark/> | `araclar\CrystalDiskMark\` |
   | GPU-Z | <https://www.techpowerup.com/download/techpowerup-gpu-z/> | `araclar\GPU-Z\` |

   HWiNFO, CrystalDiskInfo and CrystalDiskMark currently block automated downloads; GPU-Z has no direct download link. See [`araclar/README.md`](araclar/README.md) for the full tool list.
5. Do a test run on your own computer so you know what to expect.
6. Copy the **whole folder** to a USB stick. Keep the folder structure as it is.

**At the seller's place**

1. Plug the USB stick into the laptop.
2. Double-click `START.bat`.
3. Accept the administrator prompt (UAC). Without it the tool runs in limited mode.
4. Run **[1] Quick Tour**, then **[2] Stress Tour**.
5. Open **[4] Show Report**. Reports are saved on the USB stick under `raporlar\`.

`KONTROL_LISTESI.html` (the physical checklist) also works on its own in a phone browser; ticks are stored on the phone.

## What's tested

| Check | How | Verdict |
|---|---|---|
| Windows activation | Windows licensing info (WMI), OEM key in BIOS | GOOD if activated |
| BIOS password | Vendor WMI (HP, Lenovo, Dell) | WARNING if a password is set; INFO if it cannot be read (checklist item) |
| Absolute / Computrace | Agent processes and files, BIOS setting via vendor WMI | WARNING if traces are found |
| Enterprise enrollment | Autopilot, MDM, Entra ID, domain traces | WARNING or CAUTION if found (only local traces are visible) |
| BitLocker | Volume encryption status | CAUTION if the disk is encrypted |
| TPM / Secure Boot | Windows TPM and Secure Boot status | CAUTION for old, disabled or missing TPM |
| Battery wear | `powercfg /batteryreport`: design vs. full-charge capacity | GOOD ≤ 20 %, CAUTION > 20 %, WARNING > 40 % |
| Charge state / charger | Live charge state while you unplug and plug the adapter | Reported per observation |
| Disk health | CrystalDiskInfo (admin) or Windows storage reliability data | CAUTION / WARNING on bad health, reallocated / pending sectors, NVMe critical warnings |
| SSD life used | NVMe "Percentage Used" / S.M.A.R.T. | GOOD ≤ 20 %, INFO ≤ 50 %, CAUTION ≤ 80 %, WARNING above |
| Hardware error history | Event log, last 180 days | WARNING for a blue screen or fatal WHEA error in the last 90 days; CAUTION for repeated crashes, unexpected shutdowns, bad blocks, file system errors |
| Device Manager | Devices with an error code | CAUTION / WARNING for faulty devices |
| Wi-Fi / Bluetooth | Adapter status, visible networks, signal | GOOD if working |
| Display, keyboard, audio, camera, physical | Test pages, your answer | WARNING if you report a problem |
| RAM (TestMem5) | Your answer after the run | WARNING if errors were seen |
| CPU / GPU temperature under load | Peak values you read from OCCT / HWiNFO | CPU: CAUTION ≥ 90 °C, WARNING ≥ 98 °C. GPU: CAUTION ≥ 87 °C, WARNING ≥ 95 °C |
| Throttling | Background log of CPU speed vs. base speed | CAUTION if the sustained speed drops below 80 % of base speed |
| Stability under load | Your answer (freeze / crash / shutdown) | WARNING if unstable |

## Requirements

- Windows 10 or 11 (x64 or ARM64)
- Windows PowerShell 5.1 (built into Windows)
- About 1.4 GB on the USB stick with all tools (about 1.1 GB of that is the MemTest86 image)
- Internet only for downloading the tools; the tests run offline

## Privacy

- Reports contain the serial number, hardware details and your notes. They stay on the USB stick in `raporlar\`.
- Nothing is uploaded anywhere. The toolkit makes no network requests except the tool downloads you start with [5].
- `raporlar/` is in `.gitignore`, so reports are not committed if you fork or contribute.

## Safety notes

- The stress tests heat the laptop. Keep them short, watch the temperatures and stop if something looks wrong. Plug in the charger first.
- The brand hardware test restarts the laptop into firmware only after your explicit confirmation. Ask the owner first.
- MemTest86's `imageUSB` erases the USB stick it writes to. Use a separate, empty stick, never the one with this toolkit.

## Limitations

- There is no driver-free way to read the real CPU temperature. Read it in OCCT or HWiNFO and enter it when asked.
- The ACPI thermal zone temperature that Windows reports is often a fixed or approximate value; the tool ignores it when it does not change.
- Enterprise enrollment (Autopilot) is stored in the cloud; the tool only sees local traces.
- The automatic downloads use direct links that break when vendors release new versions. Update the URLs in [`_sistem/araclar.psd1`](_sistem/araclar.psd1) or download by hand.
- Some keys (Fn, media keys) do not reach the browser; check them by their effect.
- An antivirus or SmartScreen may block a tool; that step is then skipped and noted in the report.
- In Windows S mode the `.exe` tools cannot run; the browser test pages and Windows' own measurements still work.

## After buying

Longer tests to run at home (MemTest86, full HDD surface scan, battery run-down, clean Windows install, BIOS update) are described in [`satin_aldiktan_sonra/README.md`](satin_aldiktan_sonra/README.md).

## Project structure

```
START.bat / BASLAT.bat     launchers (English / Turkish)
KONTROL_LISTESI.html       physical checklist (also works on a phone)
_sistem/
  baslat.cmd               shared launcher: admin prompt, PowerShell checks
  ana_menu.ps1             menu and tours (-Dil tr|en)
  araclari_indir.ps1       tool downloader
  araclar.psd1             tool manifest: folders, official pages, download links
  moduller/                check modules (security, battery, disk, report, ...)
  dil/                     UI strings (*.tr.psd1 / *.en.psd1)
  test_sayfalari/          offline test pages (display, keyboard, audio, camera)
araclar/                   third-party tools (not in the repository)
satin_aldiktan_sonra/      after-purchase tests; MemTest86 goes here
raporlar/                  reports (created at runtime, not in the repository)
docs/screenshots/          screenshots used in this README
```

## Third-party tools

The tools are **not included** in this repository. They belong to their respective owners and are covered by their own licenses; download them from the official pages:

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

## License

MIT. See [LICENSE](LICENSE). The license covers this toolkit's own scripts and pages, not the third-party tools.
