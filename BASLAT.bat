@echo off
setlocal
title Ikinci El Laptop Test Araci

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
rem  Yonetici yetkisi kontrolu. Yoksa bir kez UAC ile yeniden baslat.
rem  Yol bosluk / kesme isareti icerebilecegi icin ortam degiskeniyle
rem  aktarilir (tirnak sorunlarini onler).
rem ------------------------------------------------------------------
"%SystemRoot%\System32\fltmc.exe" >nul 2>&1
if %errorlevel% equ 0 goto :yonetici

if /i "%~1"=="/yukseltildi" goto :yetkisiz

echo.
echo   Yonetici izni isteniyor (UAC). Lutfen "Evet" deyin...
echo   (Izin verilmezse arac sinirli modda calismaya devam eder.)
set "TT_BAT=%~f0"
"%TT_PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath $env:TT_BAT -ArgumentList '/yukseltildi' -Verb RunAs -ErrorAction Stop; exit 0 } catch { exit 1 }"
if %errorlevel% equ 0 goto :eof

:yetkisiz
echo.
echo   [ DIKKAT ] Yonetici izni alinamadi. Arac sinirli modda calisacak.
echo.

:yonetici
cd /d "%~dp0"
"%TT_PS%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0_sistem\ana_menu.ps1"
set "TT_KOD=%errorlevel%"
if "%TT_KOD%"=="0" goto :son
if "%TT_KOD%"=="2" goto :son
if "%TT_KOD%"=="3" goto :son
if "%TT_KOD%"=="4" goto :son
echo.
echo   Program beklenmedik sekilde sonlandi (kod %TT_KOD%).
echo   _sistem klasorunun eksiksiz oldugunu kontrol edin. Tarayici sayfalari yine de kullanilabilir:
goto :sayfalar

:eskiwin
echo.
echo   [ BILGI ] Bu arac Windows 10 veya 11 gerektirir. Bu bilgisayarda otomatik testler calismaz.
echo   Tarayici sayfalari yine de kullanilabilir:
goto :sayfalar

:pshata
echo.
echo   [ BILGI ] Windows PowerShell bulunamadi. Otomatik testler calistirilamiyor.
echo   Tarayici sayfalari yine de kullanilabilir:
goto :sayfalar

:sayfalar
echo     %~dp0KONTROL_LISTESI.html
echo     %~dp0_sistem\test_sayfalari\ekran.html
echo     %~dp0_sistem\test_sayfalari\klavye_touchpad.html
echo     %~dp0_sistem\test_sayfalari\ses.html
echo     %~dp0_sistem\test_sayfalari\kamera_mikrofon.html
start "" "%~dp0KONTROL_LISTESI.html" >nul 2>&1

:son
echo.
pause
endlocal
