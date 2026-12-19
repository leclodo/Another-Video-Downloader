@echo off
rem Builds BOTH versions in one go:
rem   dist\Another-Video-Downloader-Portable.exe   (single file, no installation)
rem   dist\Another-Video-Downloader-Installer.exe  (installer: Start menu shortcut, uninstaller)
rem Needs Inno Setup 6 (free) for the installer: https://jrsoftware.org/isdl.php  or:  winget install JRSoftware.InnoSetup
rem Put this file, installer.iss, make_icon.py and the fonts folder next to yt_downloader.py, then double-click it.
rem ffmpeg.exe and ffprobe.exe are used from this folder if present,
rem otherwise they are downloaded once from gyan.dev (about 90 MB).
rem deno.exe (JavaScript runtime, required by YouTube for full speed) is downloaded once from GitHub if missing.

if "%~1"=="portable" goto do_portable
if "%~1"=="installer" goto do_installer

rem pip check is skipped when everything is already installed (use: build_all.bat update  to upgrade)
if /i "%~1"=="update" (python -m pip install -U pyinstaller "yt-dlp[default]" pillow pystray) else (python -m pip install pyinstaller "yt-dlp[default]" pillow pystray -q)
rem "yt-dlp[default]" pillow pystray
if errorlevel 1 (
  echo pip failed.
  pause
  exit /b 1
)

python make_icon.py
python make_version.py
if not exist version_info.txt (
  echo version_info.txt could not be created - is make_version.py next to this file?
  pause
  exit /b 1
)
if not exist icon.ico (
  echo icon.ico could not be created - is make_icon.py next to this file?
  pause
  exit /b 1
)

set NEED=0
if not exist ffmpeg.exe set NEED=1
if not exist ffprobe.exe set NEED=1
if "%NEED%"=="1" (
  echo Downloading ffmpeg, please wait...
  powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Invoke-WebRequest 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile ffmpeg_dl.zip; Expand-Archive ffmpeg_dl.zip -DestinationPath ffmpeg_dl -Force; Get-ChildItem ffmpeg_dl -Recurse -Include ffmpeg.exe,ffprobe.exe | Copy-Item -Destination .; Remove-Item ffmpeg_dl.zip; Remove-Item ffmpeg_dl -Recurse -Force"
)
if not exist ffmpeg.exe (
  echo ffmpeg.exe not found. Put ffmpeg.exe and ffprobe.exe next to this file and retry.
  pause
  exit /b 1
)
if not exist ffprobe.exe (
  echo ffprobe.exe not found. Put ffmpeg.exe and ffprobe.exe next to this file and retry.
  pause
  exit /b 1
)

if not exist deno.exe (
  echo Downloading Deno ^(JavaScript runtime needed by YouTube^), please wait...
  powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Invoke-WebRequest 'https://github.com/denoland/deno/releases/latest/download/deno-x86_64-pc-windows-msvc.zip' -OutFile deno_dl.zip; Expand-Archive deno_dl.zip -DestinationPath deno_dl -Force; Get-ChildItem deno_dl -Recurse -Include deno.exe | Copy-Item -Destination .; Remove-Item deno_dl.zip; Remove-Item deno_dl -Recurse -Force"
)
if not exist deno.exe (
  echo deno.exe not found. Download it from https://github.com/denoland/deno/releases and put it next to this file.
  pause
  exit /b 1
)

echo.
echo === Building portable + installer exe in parallel (logs: build_portable.log / build_installer.log) ===
for %%F in (portable.end installer.end portable.fail installer.fail) do if exist %%F del %%F
start "" /b cmd /c ""%~f0" portable"
start "" /b cmd /c ""%~f0" installer"
:wait
if exist portable.end if exist installer.end goto waited
timeout /t 2 /nobreak >nul
goto wait
:waited
if exist portable.fail (
  echo PyInstaller failed ^(portable^), see build_portable.log
  pause
  exit /b 1
)
if exist installer.fail (
  echo PyInstaller failed ^(installer^), see build_installer.log
  pause
  exit /b 1
)

set "ISCC="
where ISCC.exe >nul 2>nul && set "ISCC=ISCC.exe"
if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC (
  echo.
  echo Inno Setup 6 not found. Install it ^(winget install JRSoftware.InnoSetup^) and run this file again.
  echo The portable version is ready: dist\Another-Video-Downloader-Portable.exe
  pause
  exit /b 1
)

"%ISCC%" installer.iss
if errorlevel 1 (
  echo Inno Setup failed.
  pause
  exit /b 1
)

echo.
echo Done:
echo   dist\Another-Video-Downloader-Portable.exe
echo   dist\Another-Video-Downloader-Installer.exe
pause
exit /b 0

:do_portable
python -m PyInstaller --onefile --name "Another-Video-Downloader-Portable" --noconfirm --windowed --icon icon.ico --version-file version_info.txt --add-data "icon.ico;." --add-data "fonts;fonts" --collect-all yt_dlp --collect-all yt_dlp_ejs --hidden-import pystray._win32 --add-binary "ffmpeg.exe;." --add-binary "ffprobe.exe;." --add-binary "deno.exe;." yt_downloader.py > build_portable.log 2>&1
if errorlevel 1 echo fail > portable.fail
echo end > portable.end
exit /b

:do_installer
python -m PyInstaller --onedir --name "Another Video Downloader" --noconfirm --windowed --icon icon.ico --version-file version_info.txt --add-data "icon.ico;." --add-data "fonts;fonts" --collect-all yt_dlp --collect-all yt_dlp_ejs --hidden-import pystray._win32 --add-binary "ffmpeg.exe;." --add-binary "ffprobe.exe;." --add-binary "deno.exe;." yt_downloader.py > build_installer.log 2>&1
if errorlevel 1 echo fail > installer.fail
echo end > installer.end
exit /b
