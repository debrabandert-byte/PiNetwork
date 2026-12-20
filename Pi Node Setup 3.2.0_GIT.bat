@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "APP_VER=3.2.0"
set "DOCKER_URL=https://docker.com/products/docker-desktop/"
set "PI_URL=https://pi.com/pi-node/"
title Pi Node Auto-Setup (v%APP_VER%)

:: ADMIN CHECK
fltmc >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Red; Write-Host '                       ADMINISTRATOR RIGHTS REQUIRED                   ' -ForegroundColor Red; Write-Host '+==========================================================================+' -ForegroundColor Red; Write-Host '         Right-click this file and choose \"Run as administrator\".            ' -ForegroundColor Yellow; Write-Host '+==========================================================================+' -ForegroundColor Red"
    echo.
    pause
    exit /b 1
)

:: DETECT DESKTOP USER PROFILE
set "TARGET_PROFILE=%USERPROFILE%"
for /f "usebackq delims=" %%U in (`powershell -NoProfile -Command "$u=(Get-CimInstance Win32_ComputerSystem).UserName; if($u){$u.Split('\')[-1]}" 2^>nul`) do (
    if exist "C:\Users\%%U\" set "TARGET_PROFILE=C:\Users\%%U"
)

:SELECT_MODE
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                  PI NODE GUIDED AUTO-SETUP (v%APP_VER%)                    |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
powershell -NoProfile -Command "Write-Host '  [1] Fresh New Node Setup ' -ForegroundColor Green -NoNewline; Write-Host '(Recommended for clean PCs)' -ForegroundColor Yellow"
echo       Installs Docker Desktop (via winget) ^& opens Pi Node download page,
echo       then configures Windows and WSL2.
echo.
powershell -NoProfile -Command "Write-Host '  [2] Configure & Optimize Only ' -ForegroundColor Cyan -NoNewline; Write-Host '(For existing installations)' -ForegroundColor Yellow"
echo       Skips software installation and configures Windows and WSL2.
echo.
set "MODE="
set /p "MODE=Choose mode (1 or 2): "
if "%MODE%"=="1" goto INTRO
if "%MODE%"=="2" goto INTRO
powershell -NoProfile -Command "Write-Host '  [WARNING] Please enter 1 or 2.' -ForegroundColor Yellow"
timeout /t 2 >nul
goto SELECT_MODE

:INTRO
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                PI NODE GUIDED AUTO-SETUP (v%APP_VER%) OVERVIEW             |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
powershell -NoProfile -Command "Write-Host '  No changes are made until you confirm below.' -ForegroundColor Green"
echo.
powershell -NoProfile -Command "Write-Host '  GLOSSARY' -ForegroundColor Cyan"
echo   WSL2              Linux environment used by Docker/Pi Node.
echo   .wslconfig        Settings file for WSL2 memory and networking.
echo   RAM / Swap        Physical memory / disk space used as overflow.
echo   AC Sleep          Sleep while plugged in; disabling it helps 24/7 uptime.
echo   Firewall Rule     Allows inbound TCP 31400-31409 on Private networks.
echo   Defender Excl.    Optional scan exclusions to reduce Docker I/O load.
echo   DHCP Reservation  Router setting that keeps the PC on the same LAN IP.
echo   Port Forwarding   Router rule forwarding TCP 31400-31409 to your PC.
echo.
powershell -NoProfile -Command "Write-Host '  WHAT THIS SCRIPT WILL DO AFTER CONFIRMATION' -ForegroundColor Cyan"
if "%MODE%"=="1" echo   [0] Install Docker Desktop (via winget) ^& open official Pi Node download.
echo   [1/5] Disable AC sleep timeout (0 min = Never).
echo   [2/5] Add inbound Firewall rule TCP 31400-31409 (Private profile only).
echo   [3/5] Optionally add Microsoft Defender exclusions for Docker.
echo   [4/5] Detect RAM, write/update WSL2 .wslconfig, and optionally restart WSL.
echo   [5/5] Show active network adapter ^& profile details for your router.
echo.
powershell -NoProfile -Command "Write-Host '  SECURITY CHOICES' -ForegroundColor Yellow"
echo   - No third-party binaries bundled; software comes from winget or official sites.
echo   - Defender exclusions are optional ([Y/N]), but recommended to lower CPU/disk load.
echo   - Network profiles are NOT changed automatically from Public to Private.
echo   - No broad outbound firewall rule is added.
echo   - NTFS Last Access settings are left unchanged.
echo.
powershell -NoProfile -Command "Write-Host ('  Target Windows profile: ' + $env:TARGET_PROFILE) -ForegroundColor Cyan"
echo.
echo  This confirmation covers the setup workflow listed above.
echo  If you answer N, the script exits without making setup changes.
echo.
:ASK_CONFIRM
set "CONFIRM="
set /p "CONFIRM=Do you want to continue? (Y/YES/N): "
if /I "%CONFIRM%"=="Y" goto ROUTE_MODE
if /I "%CONFIRM%"=="YES" goto ROUTE_MODE
if /I "%CONFIRM%"=="N" goto CANCEL_EXIT
powershell -NoProfile -Command "Write-Host '  [WARNING] Enter Y, YES or N.' -ForegroundColor Yellow"
goto ASK_CONFIRM

:ROUTE_MODE
if "%MODE%"=="1" goto SOFTWARE_MENU
goto RUN_STEPS

:CANCEL_EXIT
echo.
powershell -NoProfile -Command "Write-Host '  [INFO] Cancelled. No setup changes were made.' -ForegroundColor Cyan"
pause
exit /b 0

:SOFTWARE_MENU
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                 DOCKER & PI NODE SOFTWARE INSTALLATION                   |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
powershell -NoProfile -Command "Write-Host '  [1] ' -ForegroundColor Green -NoNewline; Write-Host 'Install Docker Desktop via winget + open Pi Node download page.' -ForegroundColor White"
powershell -NoProfile -Command "Write-Host '  [2] ' -ForegroundColor Cyan -NoNewline; Write-Host 'Download and install manually from official websites.' -ForegroundColor White"
echo.
set "SW="
set /p "SW=Choose option (1 or 2): "
if "%SW%"=="1" goto INSTALL_WINGET
if "%SW%"=="2" goto INSTALL_MANUAL
powershell -NoProfile -Command "Write-Host '  [WARNING] Please enter 1 or 2.' -ForegroundColor Yellow"
timeout /t 2 >nul
goto SOFTWARE_MENU

:INSTALL_WINGET
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                    WINGET & OFFICIAL SOFTWARE SETUP                      |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
echo  Checking WSL2 readiness...
wsl --status >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host '  [INFO] WSL2 is not yet active. Installing WSL2 components...' -ForegroundColor Yellow"
    wsl --install --no-distribution
    echo.
    powershell -NoProfile -Command "Write-Host '  [IMPORTANT] If Windows asks for a reboot to finish WSL2 setup, please' -ForegroundColor Yellow; Write-Host '              restart your PC first and run this script again afterwards.' -ForegroundColor Yellow"
    echo.
)

where winget >nul 2>&1
if not errorlevel 1 (
    echo  Installing Docker Desktop via winget...
    winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] winget not found. Opening Docker download page...' -ForegroundColor Yellow"
    start "" "%DOCKER_URL%"
)
echo.
echo  Opening official Pi Node download page (not available in winget)...
start "" "%PI_URL%"
echo.
echo  Complete the Pi Node installation, then press any key to continue...
pause >nul
goto RUN_STEPS

:INSTALL_MANUAL
echo.
powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor Cyan; Write-Host '|                         OFFICIAL DOWNLOAD PAGES                          |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor Cyan"
echo   Docker Desktop : %DOCKER_URL%
echo   Pi Node        : %PI_URL%
echo.
choice /c YN /n /m "Open both download pages now? [Y/N]: "
if not errorlevel 2 (
    start "" "%DOCKER_URL%"
    start "" "%PI_URL%"
)
echo.
echo  Install both programs yourself, then press any key to continue.
pause >nul
goto RUN_STEPS
:RUN_STEPS
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                         APPLYING WINDOWS SETTINGS                        |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
powershell -NoProfile -Command "Write-Host '  [1/5] Disabling sleep on AC power...' -ForegroundColor Cyan"
powercfg -change -standby-timeout-ac 0 >nul 2>&1 && (
    powershell -NoProfile -Command "Write-Host '  [OK] AC sleep set to Never.' -ForegroundColor Green"
) || (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Could not update AC sleep timeout.' -ForegroundColor Yellow"
)

echo.
powershell -NoProfile -Command "Write-Host '  [2/5] Configuring Windows Firewall...' -ForegroundColor Cyan"
echo        Inbound TCP 31400-31409, Private profile only.
netsh advfirewall firewall delete rule name="Pi Node Ports 31400-31409" >nul 2>&1
netsh advfirewall firewall add rule name="Pi Node Ports 31400-31409" dir=in action=allow protocol=TCP localport=31400-31409 profile=private >nul 2>&1 && (
    powershell -NoProfile -Command "Write-Host '  [OK] Inbound Private-profile rule created.' -ForegroundColor Green"
) || (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Firewall rule failed.' -ForegroundColor Yellow"
)

echo.
powershell -NoProfile -Command "Write-Host '  [3/5] Optional Microsoft Defender exclusions (reduces Docker I/O load)...' -ForegroundColor Cyan"
choice /c YN /n /m "Add Microsoft Defender exclusions for Docker? [Y/N]: "
if not errorlevel 2 (
    powershell -NoProfile -Command "$tp=$env:TARGET_PROFILE; $added=@(); @('C:\Program Files\Docker\Docker','C:\ProgramData\DockerDesktop',\"$tp\AppData\Local\Docker\") | ForEach-Object { if(Test-Path $_){ Add-MpPreference -ExclusionPath $_ -ErrorAction SilentlyContinue; $added+=$_ } }; Add-MpPreference -ExclusionProcess 'Docker Desktop.exe','com.docker.backend.exe','wsl.exe','wslservice.exe' -ErrorAction SilentlyContinue; Write-Host '  [OK] Defender process exclusions applied.' -ForegroundColor Green; if($added.Count -gt 0){ Write-Host ('  [OK] Folder exclusions added: ' + ($added -join ', ')) -ForegroundColor Green } else { Write-Host '  [INFO] No existing Docker folders found yet to exclude (processes are covered).' -ForegroundColor Cyan }"
) else (
    powershell -NoProfile -Command "Write-Host '  [INFO] Skipped Microsoft Defender exclusions.' -ForegroundColor Cyan"
)

echo.
powershell -NoProfile -Command "Write-Host '  [4/5] Creating/updating WSL2 .wslconfig (50%% RAM, max 12GB)...' -ForegroundColor Cyan"
for /f %%R in ('powershell -NoProfile -Command "[math]::Min(12,[math]::Max(1,[math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/2GB)))" 2^>nul') do set "WSL_RAM=%%R"
if not defined WSL_RAM set "WSL_RAM=4"
set /a "WSL_SWAP=WSL_RAM / 2"
if !WSL_SWAP! LSS 1 set "WSL_SWAP=1"
set "WSLFILE=%TARGET_PROFILE%\.wslconfig"
if exist "%WSLFILE%" copy /y "%WSLFILE%" "%WSLFILE%.bak" >nul 2>&1
(
    echo [wsl2]
    echo memory=%WSL_RAM%GB
    echo swap=!WSL_SWAP!GB
    echo autoMemoryReclaim=gradual
    echo localhostForwarding=true
    echo dnsTunneling=true
    echo autoProxy=true
    echo pageReporting=true
) > "%WSLFILE%"
powershell -NoProfile -Command "Write-Host ('  [OK] Saved ' + $env:WSLFILE + ' (RAM: ' + $env:WSL_RAM + 'GB, Swap: ' + $env:WSL_SWAP + 'GB)') -ForegroundColor Green"
echo  ----------------------------------------
for /f "usebackq delims=" %%L in ("%WSLFILE%") do echo   %%L
echo  ----------------------------------------

wsl --status >nul 2>&1
if not errorlevel 1 (
    choice /c YN /n /m "Restart WSL now to apply settings (stops running containers)? [Y/N]: "
    if not errorlevel 2 wsl --shutdown >nul 2>&1
)

echo.
powershell -NoProfile -Command "Write-Host '  [5/5] Active network adapters & firewall profile check...' -ForegroundColor Cyan"
powershell -NoProfile -Command "Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.Name -notmatch 'vEthernet|WSL|Loopback|Virtual|VPN|VMware|VirtualBox' -and $_.InterfaceDescription -notmatch 'Virtual|VPN|Hyper-V|Loopback|WSL|VMware|VirtualBox|Npcap' } | ForEach-Object { $ip=(Get-NetIPAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress) -join ', '; $prof=(Get-NetConnectionProfile -InterfaceIndex $_.ifIndex -ErrorAction SilentlyContinue).NetworkCategory; Write-Host ('  Adapter: ' + $_.Name + ' - ' + $_.InterfaceDescription); Write-Host ('  MAC: ' + $_.MacAddress + ' | IPv4: ' + $ip) -ForegroundColor Cyan; if($prof -eq 'Public'){ Write-Host ('  [WARNING] Network profile is PUBLIC. The firewall rule in [2/5] only works on PRIVATE networks.') -ForegroundColor Yellow } else { Write-Host ('  Profile: ' + $prof + ' (Matches firewall rule)') -ForegroundColor Green } }"

echo.
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Green; Write-Host '|                              SETUP FINISHED                              |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Green"
echo.
echo  1. Reboot Windows if WSL or an installer requested it.
echo  2. If your network profile showed PUBLIC above, switch it to Private in
echo     Windows Settings ^> Network ^& internet (if on a trusted home network).
echo  3. Reserve a fixed LAN IP for this PC in your router (DHCP reservation).
echo  4. If required, forward TCP 31400-31409 to that fixed LAN IP.
echo  5. Only forward ports if you understand the security implications and
echo     need inbound connectivity. Router settings are not changed here.
echo.
pause
exit /b 0
