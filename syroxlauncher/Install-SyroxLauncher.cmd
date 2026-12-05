@echo off
setlocal
set "APP_DIR=%~dp0"
set "APP_EXE=%APP_DIR%SyroxLauncher.exe"
set "INSTALLER=%TEMP%\SyroxLauncher-NetFx48.exe"
set "FX_RELEASE="

if not exist "%APP_EXE%" (
	echo SyroxLauncher.exe bulunamadi. Bu dosyayi launcher dosyalarinin yanina koyun.
	pause
	exit /b 1
)

for /f "tokens=3" %%R in ('reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" /v Release 2^>nul ^| findstr /i "Release"') do set "FX_RELEASE=%%R"
if defined FX_RELEASE set /a FX_RELEASE=%FX_RELEASE%
if defined FX_RELEASE if %FX_RELEASE% GEQ 461808 goto CreateShortcut

echo .NET Framework 4.7.2 veya yenisi gerekli. Resmi .NET Framework 4.8 kurulumu baslatiliyor.
echo .NET 10 bu launcher icin gerekli degildir; uygulama .NET Framework 4.7.2 hedeflidir.
echo Kurulum icin yonetici izni istenebilir.

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://go.microsoft.com/fwlink/?linkid=2088631' -OutFile '%INSTALLER%'; $p=Start-Process -FilePath '%INSTALLER%' -ArgumentList '/passive','/norestart' -Verb RunAs -Wait -PassThru; exit $p.ExitCode"
if "%ERRORLEVEL%"=="3010" (
	echo .NET Framework kurulumu tamamlandi. Bilgisayari yeniden baslatip bu dosyayi tekrar calistirin.
	pause
	exit /b 3010
)
if errorlevel 1 (
	echo .NET Framework kurulumu tamamlanamadi. Internet baglantisini ve yonetici iznini kontrol edin.
	pause
	exit /b 1
)

set "FX_RELEASE="
for /f "tokens=3" %%R in ('reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" /v Release 2^>nul ^| findstr /i "Release"') do set "FX_RELEASE=%%R"
if defined FX_RELEASE set /a FX_RELEASE=%FX_RELEASE%
if not defined FX_RELEASE (
	echo .NET Framework kaydi bulunamadi. Lutfen bilgisayari yeniden baslatip tekrar deneyin.
	pause
	exit /b 1
)
if %FX_RELEASE% LSS 461808 (
	echo .NET Framework 4.7.2 veya yenisi henuz kurulu gorunmuyor.
	pause
	exit /b 1
)

:CreateShortcut
set "SYROX_APP_EXE=%APP_EXE%"
set "SYROX_APP_DIR=%APP_DIR%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $w=New-Object -ComObject WScript.Shell; $p=[IO.Path]::Combine([Environment]::GetFolderPath('DesktopDirectory'),'SyroxLauncher.lnk'); $s=$w.CreateShortcut($p); $s.TargetPath=$env:SYROX_APP_EXE; $s.WorkingDirectory=$env:SYROX_APP_DIR; $s.IconLocation=$env:SYROX_APP_EXE+',0'; $s.Description='Syrox Minecraft Launcher'; $s.Save()"
if errorlevel 1 echo Masaustu kisayolu otomatik olusturulamadi. Launcher icindeki kisayol tusunu kullanabilirsiniz.
start "" "%APP_EXE%"
exit /b 0
