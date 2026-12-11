@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "ADB=%~dp0adb\adb.exe"
set "APK=%~dp0ColorSearch-17.0.2.apk"
set "AGENT=%~dp0colorgoogle-activate.sh"
set "REMOTE_APK=/sdcard/Download/ColorSearch-17.0.2.apk"
set "REMOTE_AGENT=/data/local/tmp/colorgoogle-activate.sh"
set "PROVIDER=content://com.dnrshtnk.colorsearch.desktopsearch"

if not exist "%ADB%" (
    echo ADB not found. Keep the adb folder next to this file.
    exit /b 1
)

if not "%~1"=="" (
    call :run "%~1"
    exit /b
)

:menu
echo.
echo ColorSearch - Gemini, Google Search, ChatGPT or Yandex Alice
echo 1. Copy the APK to Downloads on the phone
echo 2. Start or restart the agent
echo 3. Stop the agent
echo 4. Show agent status
echo Q. Exit
choice /c 1234Q /n /m "Choose: "
if errorlevel 5 exit /b 0
if errorlevel 4 (
    call :run status
    goto menu
)
if errorlevel 3 (
    call :run stop
    goto menu
)
if errorlevel 2 (
    call :run start
    goto menu
)
if errorlevel 1 (
    call :run copy
    goto menu
)
exit /b 1

:run
if /i "%~1"=="copy" goto copy_apk
if /i "%~1"=="start" goto start_agent
if /i "%~1"=="stop" goto stop_agent
if /i "%~1"=="status" goto status_agent
echo Usage: ColorSearch.cmd [copy^|start^|stop^|status]
exit /b 1

:phone
"%ADB%" -d get-state >nul 2>nul
if errorlevel 1 (
    "%ADB%" devices -l
    echo Connect exactly one USB phone and allow USB debugging on it.
    exit /b 1
)
set "ANDROID_USER="
for /f "delims=" %%U in ('""%ADB%" -d shell am get-current-user"') do set "ANDROID_USER=%%U"
if not "%ANDROID_USER%"=="0" (
    echo Switch to the phone's main Android profile and try again.
    exit /b 1
)
exit /b 0

:copy_apk
call :phone
if errorlevel 1 exit /b 1
"%ADB%" -d push "%APK%" "%REMOTE_APK%"
if errorlevel 1 exit /b 1
echo On the phone, open Downloads and install ColorSearch-17.0.2.apk.
exit /b 0

:start_agent
call :phone
if errorlevel 1 exit /b 1
"%ADB%" -d shell pm path --user 0 com.dnrshtnk.colorsearch >nul
if errorlevel 1 (
    echo Install the supplied ColorSearch APK first.
    exit /b 1
)
"%ADB%" -d push "%AGENT%" "%REMOTE_AGENT%"
if errorlevel 1 exit /b 1
"%ADB%" -d shell sh "%REMOTE_AGENT%"
if errorlevel 1 exit /b 1
echo If the agent is connected but shows enabled=false, open ColorSearch
echo and turn on "Redirect desktop search" (Перенаправлять поиск на рабочем столе).
exit /b 0

:stop_agent
call :phone
if errorlevel 1 exit /b 1
"%ADB%" -d shell content call --uri "%PROVIDER%" --method stop
exit /b

:status_agent
call :phone
if errorlevel 1 exit /b 1
"%ADB%" -d shell content call --uri "%PROVIDER%" --method status
exit /b
