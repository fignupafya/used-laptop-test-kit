@echo off
rem ==================================================================
rem  baslat.cmd - ortak baslatici (BASLAT.bat = tr, START.bat = en)
rem  Kullanim: baslat.cmd <tr|en> [/yukseltildi]
rem  Yalnizca ASCII; mesajlar dile gore secilir.
rem ==================================================================
setlocal

set "TT_DIL=tr"
if /i "%~1"=="en" set "TT_DIL=en"
set "TT_YUKSELTILDI="
if /i "%~1"=="/yukseltildi" set "TT_YUKSELTILDI=1"
if /i "%~2"=="/yukseltildi" set "TT_YUKSELTILDI=1"

rem Arac kok klasoru (bu dosyanin bir ustu), sonunda "\" ile
for %%I in ("%~dp0..\") do set "TT_KOK=%%~fI"

if "%TT_DIL%"=="en" goto :metin_en
set "M_BASLIK=Ikinci El Laptop Test Araci"
set "M_UAC1=Yonetici izni isteniyor (UAC). Lutfen "Evet" deyin..."
set "M_UAC2=(Izin verilmezse arac sinirli modda calismaya devam eder.)"
set "M_YETKISIZ=[ DIKKAT ] Yonetici izni alinamadi. Arac sinirli modda calisacak."
set "M_KOD1=Program beklenmedik sekilde sonlandi (kod "
set "M_KOD2=)."
set "M_KONTROL=_sistem klasorunun eksiksiz oldugunu kontrol edin. Tarayici sayfalari yine de kullanilabilir:"
set "M_ESKIWIN=[ BILGI ] Bu arac Windows 10 veya 11 gerektirir. Bu bilgisayarda otomatik testler calismaz."
set "M_PSYOK=[ BILGI ] Windows PowerShell bulunamadi. Otomatik testler calistirilamiyor."
set "M_SAYFALAR=Tarayici sayfalari yine de kullanilabilir:"
goto :metin_son
:metin_en
set "M_BASLIK=Used Laptop Test Tool"
set "M_UAC1=Requesting administrator permission (UAC). Please choose "Yes"..."
set "M_UAC2=(If permission is not given, the tool continues in limited mode.)"
set "M_YETKISIZ=[ CAUTION ] Administrator permission was not given. The tool will run in limited mode."
set "M_KOD1=The program ended unexpectedly (code "
set "M_KOD2=)."
set "M_KONTROL=Check that the _sistem folder is complete. The browser pages can still be used:"
set "M_ESKIWIN=[ INFO ] This tool requires Windows 10 or 11. Automatic tests do not run on this computer."
set "M_PSYOK=[ INFO ] Windows PowerShell was not found. Automatic tests cannot run."
set "M_SAYFALAR=The browser pages can still be used:"
:metin_son

title %M_BASLIK%

rem ------------------------------------------------------------------
rem  64-bit PowerShell'i sec. 32-bit bir komut isteminden acildiysa
rem  System32 yonlendirilir; Sysnative gercek 64-bit klasordur.
rem ------------------------------------------------------------------
set "TT_PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "TT_PS=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"

rem ------------------------------------------------------------------
rem  Windows surumu: CurrentMajorVersionNumber yalnizca Windows 10/11'de
rem  vardir (dilden bagimsiz kontrol). Yoksa sadece tarayici sayfalari.
rem ------------------------------------------------------------------
"%SystemRoot%\System32\reg.exe" query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentMajorVersionNumber >nul 2>&1
if errorlevel 1 goto :eskiwin
if not exist "%TT_PS%" goto :pshata

rem ------------------------------------------------------------------
rem  Yonetici yetkisi kontrolu. Yoksa bir kez UAC ile yeniden baslat
rem  (bu dosya, dil + /yukseltildi ile). Yol bosluk / kesme isareti
rem  icerebilecegi icin ortam degiskeniyle aktarilir (tirnak sorunlarini
rem  onler). Yukseltilmis pencere System32'de acilir; asagida kok
rem  klasore gecilir.
rem ------------------------------------------------------------------
"%SystemRoot%\System32\fltmc.exe" >nul 2>&1
if %errorlevel% equ 0 goto :yonetici

if defined TT_YUKSELTILDI goto :yetkisiz

echo.
echo   %M_UAC1%
echo   %M_UAC2%
set "TT_BAT=%~f0"
"%TT_PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath $env:TT_BAT -ArgumentList $env:TT_DIL, '/yukseltildi' -Verb RunAs -ErrorAction Stop; exit 0 } catch { exit 1 }"
if %errorlevel% equ 0 goto :eof

:yetkisiz
echo.
echo   %M_YETKISIZ%
echo.

:yonetici
cd /d "%TT_KOK%"
"%TT_PS%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0ana_menu.ps1" -Dil %TT_DIL%
set "TT_KOD=%errorlevel%"
if "%TT_KOD%"=="0" goto :son
if "%TT_KOD%"=="2" goto :son
if "%TT_KOD%"=="3" goto :son
if "%TT_KOD%"=="4" goto :son
echo.
echo   %M_KOD1%%TT_KOD%%M_KOD2%
echo   %M_KONTROL%
goto :sayfalar

:eskiwin
echo.
echo   %M_ESKIWIN%
echo   %M_SAYFALAR%
goto :sayfalar

:pshata
echo.
echo   %M_PSYOK%
echo   %M_SAYFALAR%
goto :sayfalar

:sayfalar
echo     %TT_KOK%KONTROL_LISTESI.html
echo     %TT_KOK%_sistem\test_sayfalari\ekran.html
echo     %TT_KOK%_sistem\test_sayfalari\klavye_touchpad.html
echo     %TT_KOK%_sistem\test_sayfalari\ses.html
echo     %TT_KOK%_sistem\test_sayfalari\kamera_mikrofon.html
start "" "%TT_KOK%KONTROL_LISTESI.html" >nul 2>&1

:son
echo.
pause
endlocal
