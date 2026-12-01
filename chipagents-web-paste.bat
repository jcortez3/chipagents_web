@rem jcortez3
@echo off
if exist "%~dp0chipagents-web-paste.bat.new" (
  move /y "%~dp0chipagents-web-paste.bat.new" "%~f0" >nul
  "%~f0" %*
  exit /b
)
setlocal
set "CA_APP=%~dp0paste-proxy"
set "CA_DESKTOP="
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "CA_DESKTOP=%%D"
if not defined CA_DESKTOP set "CA_DESKTOP=%USERPROFILE%\Desktop"
set "CA_BAT=%~f0"
set "CA_DIR=%~dp0"
set "CA_ICO=%~dp0chipagents.ico"
powershell -NoProfile -Command "$l=Join-Path $env:CA_DESKTOP 'ChipAgents Web.lnk'; $w=New-Object -ComObject WScript.Shell; if ((Test-Path $l) -and $w.CreateShortcut($l).TargetPath -eq $env:CA_BAT) { exit }; $s=$w.CreateShortcut($l); $s.TargetPath=$env:CA_BAT; $s.WorkingDirectory=$env:CA_DIR; if (Test-Path $env:CA_ICO) { $s.IconLocation=$env:CA_ICO+',0' }; $s.Description='Start ChipAgents Web'; $s.Save(); Write-Host 'Created Desktop shortcut: ChipAgents Web (use it next time)'"
set "WSLENV=CA_APP/p:CA_DESKTOP/p:CHIPAGENTS_ENDPOINT:CA_CHECK_URL:%WSLENV%"
set "CA_ALT_FILE=%LOCALAPPDATA%\ChipAgentsWeb\alternate-server.txt"
set "CA_CHECK_URL="
echo Checking ChipAgents server ...
call :check
if "%CA_STATE%"=="UP" goto launch
echo.
echo ChipAgents server is not responding: %CA_URL%
set "CA_LAST="
if exist "%CA_ALT_FILE%" set /p CA_LAST=<"%CA_ALT_FILE%"
:ask
set "CA_INPUT="
echo.
if defined CA_LAST (
  echo Enter the alternate server URL, press Enter to use %CA_LAST%,
  echo or type P to start with the primary server anyway.
) else (
  echo Enter the alternate server URL, e.g. https://chipagentssrv2.engawsus1.analog.com/agent
  echo or press Enter to start with the primary server anyway.
)
set /p "CA_INPUT=Alternate server: "
if /i "%CA_INPUT%"=="P" goto launch
if not defined CA_INPUT set "CA_INPUT=%CA_LAST%"
if not defined CA_INPUT goto launch
set "CA_CHECK_URL=%CA_INPUT%"
echo Checking %CA_INPUT% ...
call :check
if not "%CA_STATE%"=="UP" (
  echo That server is not responding either: %CA_URL%
  set "CA_LAST="
  goto ask
)
set "CHIPAGENTS_ENDPOINT=%CA_URL%"
set "CA_CHECK_URL="
if not exist "%LOCALAPPDATA%\ChipAgentsWeb" mkdir "%LOCALAPPDATA%\ChipAgentsWeb"
>"%CA_ALT_FILE%" echo %CA_URL%
echo Using alternate server: %CA_URL%
:launch
echo Starting ChipAgents web with image paste ...
echo   app folder: %CA_APP%
echo   desktop:    %CA_DESKTOP%
wsl.exe -- bash -lc "exec bash \"$CA_APP/start.sh\""
echo.
echo ChipAgents web stopped.
pause
exit /b
:check
set "CA_STATE=UP"
set "CA_URL=%CA_CHECK_URL%"
for /f "usebackq tokens=1,2" %%A in (`wsl.exe -- bash -c "bash \"$CA_APP/check-server.sh\"" ^<nul`) do (
  set "CA_STATE=%%A"
  set "CA_URL=%%B"
)
exit /b
