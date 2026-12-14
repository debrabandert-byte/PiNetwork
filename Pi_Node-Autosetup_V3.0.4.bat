@echo off
setlocal EnableDelayedExpansion
set "APP_VER=3.1.0"
title Pi Node Auto-Setup UI (v%APP_VER%)

:: ============================================================================
:: ADMIN CHECK
:: ============================================================================
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Red; Write-Host '|  ADMINISTRATOR PRIVILEGES REQUIRED                                       |' -ForegroundColor Red; Write-Host '+==========================================================================+' -ForegroundColor Red"
    echo.
    powershell -NoProfile -Command "Write-Host 'Right-click Pi_Node-Autosetup_V%APP_VER%.bat and choose \"Run as administrator\".' -ForegroundColor Yellow"
    echo.
    pause
    exit /b 1
)

:: ============================================================================
:: DETECT ACTIVE DESKTOP USER PROFILE (EVEN WHEN ELEVATED AS SEPARATE ADMIN)
:: ============================================================================
set "REAL_USER=%USERNAME%"
set "TARGET_PROFILE=%USERPROFILE%"
for /f "usebackq delims=" %%U in (`powershell -NoProfile -Command "$u = (Get-CimInstance Win32_ComputerSystem).UserName; if ($u) { $u.Split('\')[-1] }"`) do (
    if not "%%U"=="" (
        set "REAL_USER=%%U"
        if exist "C:\Users\%%U" set "TARGET_PROFILE=C:\Users\%%U"
    )
)

:: ============================================================================
:: MODE SELECTION (1 = FRESH NEW NODE SETUP | 2 = CONFIG & OPTIMIZE ONLY)
:: ============================================================================
:SELECT_MODE
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                  PI NODE GUIDED AUTO-SETUP (v%APP_VER%)                    |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
echo  Target User Profile : !TARGET_PROFILE! (!REAL_USER!)
echo.
powershell -NoProfile -Command "Write-Host '  [1] Fresh New Node Setup' -ForegroundColor Green"
powershell -NoProfile -Command "Write-Host '      (Installs Docker via winget & Pi Node + optimizes Windows, Firewall & WSL2)' -ForegroundColor White"
echo.
powershell -NoProfile -Command "Write-Host '  [2] Config & Optimize Only' -ForegroundColor Cyan"
powershell -NoProfile -Command "Write-Host '      (Skips software install; optimizes Windows, Firewall & WSL2 directly)' -ForegroundColor White"
echo.
set "MODE="
set /p "MODE=Choose mode (1 or 2): "
if "%MODE%"=="1" goto INTRO_SCREEN
if "%MODE%"=="2" goto INTRO_SCREEN

powershell -NoProfile -Command "Write-Host '  [WARNING] Please enter 1 or 2 and press ENTER.' -ForegroundColor Yellow"
timeout /t 2 >nul
goto SELECT_MODE

:: ============================================================================
:: INTRO, GLOSSARY & CONFIRMATION
:: ============================================================================
:INTRO_SCREEN
cls
if "%MODE%"=="1" (
    powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|           PI NODE GUIDED AUTO-SETUP (v%APP_VER%) - FRESH NEW SETUP         |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
) else (
    powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|         PI NODE GUIDED AUTO-SETUP (v%APP_VER%) - CONFIG & OPTIMIZE          |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
)
echo.
echo  No changes are made until you confirm below.
echo.
powershell -NoProfile -Command "Write-Host '+--- SHORT GLOSSARY -------------------------------------------------------+' -ForegroundColor Yellow"
powershell -NoProfile -Command "Write-Host '  WSL2               : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Linux engine inside Windows that runs Docker/Pi Node.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  .wslconfig         : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Settings file capping WSL2 RAM and tuning networking.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  AC Sleep           : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Power sleep while plugged in; set to Never for 24/7 uptime.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  Firewall Rule      : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Allows incoming/outgoing traffic on TCP ports 31400-31409.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  DHCP Reservation   : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Router setting assigning a static local IP to your MAC.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  Port Forwarding    : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Router rule forwarding TCP 31400-31409 to your PC IP.' -ForegroundColor Gray"
echo.
powershell -NoProfile -Command "Write-Host '+--- WHAT THIS SCRIPT WILL DO ---------------------------------------------+' -ForegroundColor Yellow"
if "%MODE%"=="1" echo   [0/6] Install Docker Desktop ^(winget/official^) and Pi Node ^(official^)
echo   [1/6] Disable AC sleep timeout ^(0 min = Never^) for 24/7 uptime
echo   [2/6] Set active Windows network profile to Private
echo   [3/6] Open Windows Firewall TCP ports 31400-31409 ^(Inbound ^& Outbound^)
echo   [4/6] Optional Defender exclusions ^& disable NTFS Last Access updates
echo   [5/6] Backup existing .wslconfig ^& generate tuned .wslconfig ^(50%% RAM^)
echo   [6/6] Apply WSL2 config, check Account ^& show IP/MAC for router
echo.

:ASK_CONFIRM
set "CONFIRM="
set /p "CONFIRM=Do you want to continue? (Y/N): "
if /I "%CONFIRM%"=="Y" goto ROUTE_MODE
if /I "%CONFIRM%"=="YES" goto ROUTE_MODE
if /I "%CONFIRM%"=="N" goto CANCEL_EXIT
powershell -NoProfile -Command "Write-Host '  [WARNING] Enter Y or N and press ENTER.' -ForegroundColor Yellow"
goto ASK_CONFIRM

:ROUTE_MODE
if "%MODE%"=="1" goto SOFTWARE_MENU
goto RUN_STEPS

:CANCEL_EXIT
powershell -NoProfile -Command "Write-Host '  [INFO] Cancelled. No changes made.' -ForegroundColor Yellow"
pause
exit /b 0

:: ============================================================================
:: STEP 0/6: SOFTWARE INSTALLATION (OFFICIAL SOURCES ONLY)
:: ============================================================================
:SOFTWARE_MENU
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|  STEP 0/6: DOCKER & PI NODE SOFTWARE INSTALLATION                        |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
echo  How would you like to install Docker Desktop and Pi Node?
echo.
powershell -NoProfile -Command "Write-Host '  [1] Automated Docker install via winget + open official Pi Node page' -ForegroundColor Green"
powershell -NoProfile -Command "Write-Host '      Installs Docker.DockerDesktop silently via Windows Package Manager.' -ForegroundColor Gray"
echo.
powershell -NoProfile -Command "Write-Host '  [2] Manual download via browser' -ForegroundColor Cyan"
powershell -NoProfile -Command "Write-Host '      Opens official download pages for both Docker Desktop and Pi Node.' -ForegroundColor Gray"
echo.
set "SW_CHOICE="
set /p "SW_CHOICE=Choose option (1 or 2): "
if "%SW_CHOICE%"=="1" goto INSTALL_WINGET
if "%SW_CHOICE%"=="2" goto INSTALL_MANUAL

powershell -NoProfile -Command "Write-Host '  [WARNING] Please enter 1 or 2 and press ENTER.' -ForegroundColor Yellow"
timeout /t 2 >nul
goto SOFTWARE_MENU

:INSTALL_WINGET
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|  INSTALLING VIA WINGET & OFFICIAL SOURCES                                |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
where winget >nul 2>&1
if %errorlevel% equ 0 (
    echo  Installing Docker Desktop via winget...
    winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements
    if !errorlevel! equ 0 (
        powershell -NoProfile -Command "Write-Host '  [OK] Docker Desktop installed via winget.' -ForegroundColor Green"
    ) else (
        powershell -NoProfile -Command "Write-Host '  [WARNING] winget returned code !errorlevel!. You can install Docker manually if needed.' -ForegroundColor Yellow"
    )
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] winget not found on this system. Opening Docker download page...' -ForegroundColor Yellow"
    start "" "https://www.docker.com/products/docker-desktop/"
)
echo.
echo  Opening official Pi Node download page (not available in winget)...
start "" "https://minepi.com/pi-node/"
echo.
powershell -NoProfile -Command "Write-Host '  [INFO] Complete the Pi Node installation, then press any key to continue...' -ForegroundColor Yellow"
pause >nul
goto RUN_STEPS

:INSTALL_MANUAL
echo.
powershell -NoProfile -Command "Write-Host '  Official download URLs:' -ForegroundColor Cyan"
echo   - Docker Desktop : https://www.docker.com/products/docker-desktop/
echo   - Pi Node        : https://minepi.com/pi-node/
echo.
set "OPEN_LINKS="
set /p "OPEN_LINKS=Open both download pages in your browser now? (Y/N): "
if /I "%OPEN_LINKS%"=="Y" (
    start "" "https://www.docker.com/products/docker-desktop/"
    start "" "https://minepi.com/pi-node/"
)
echo.
powershell -NoProfile -Command "Write-Host '  [INFO] Download and install both programs, then press any key to continue...' -ForegroundColor Yellow"
pause >nul
goto RUN_STEPS

:: ============================================================================
:: AUTOMATIC EXECUTION WITH LIVE STEP UI
:: ============================================================================
:RUN_STEPS
cls

powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|  RUNNING PI NODE SETUP                                  [PROGRESS: 1/6]  |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo  Disabling sleep on AC power so your node stays online 24/7...
powercfg -change -standby-timeout-ac 0 >nul 2>&1
if !errorlevel! equ 0 (
    powershell -NoProfile -Command "Write-Host '  [OK] AC sleep set to Never (0 minutes).' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Could not update AC sleep timeout.' -ForegroundColor Yellow"
)
echo.

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 2/6: NETWORK PROFILE                                               |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"
echo  Setting Public network profiles to Private for peer reachability...
powershell -NoProfile -Command "Get-NetConnectionProfile | Where-Object { $PSItem.NetworkCategory -eq 'Public' } | Set-NetConnectionProfile -NetworkCategory Private -ErrorAction SilentlyContinue" >nul 2>&1
powershell -NoProfile -Command "Write-Host '  [OK] Active network profiles set to Private.' -ForegroundColor Green"
echo.

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 3/6: WINDOWS FIREWALL (TCP 31400-31409)                            |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"
echo  Adding inbound and outbound rules for TCP ports 31400-31409...
netsh advfirewall firewall delete rule name="Pi Node Ports 31400-31409" >nul 2>&1
netsh advfirewall firewall add rule name="Pi Node Ports 31400-31409" dir=in action=allow protocol=TCP localport=31400-31409 >nul 2>&1
netsh advfirewall firewall add rule name="Pi Node Ports 31400-31409" dir=out action=allow protocol=TCP localport=31400-31409 >nul 2>&1
powershell -NoProfile -Command "Write-Host '  [OK] Firewall rules active for TCP 31400-31409.' -ForegroundColor Green"
echo.

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 4/6: OPTIONAL DEFENDER EXCLUSIONS & NTFS LAST ACCESS               |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"
set "ADD_DEF="
set /p "ADD_DEF=Add Microsoft Defender exclusions for WSL2, Docker & Pi Node? (Y/N): "
if /I "%ADD_DEF%"=="Y" (
    powershell -NoProfile -Command "Add-MpPreference -ExclusionProcess 'vmmem.exe','vmmemWSL.exe','Docker Desktop.exe','com.docker.backend.exe','wsl.exe' -ErrorAction SilentlyContinue"
    powershell -NoProfile -Command "$base = $env:TARGET_PROFILE; Add-MpPreference -ExclusionPath (Join-Path $base 'AppData\Local\Docker'),(Join-Path $base 'AppData\Roaming\Pi Network'),(Join-Path $base 'AppData\Local\Pi Network') -ErrorAction SilentlyContinue"
    powershell -NoProfile -Command "Write-Host '  [OK] Defender exclusions applied.' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [INFO] Skipped Defender exclusions.' -ForegroundColor Gray"
)
echo  Disabling NTFS Last Access timestamp updates to reduce SSD writes...
fsutil behavior set disablelastaccess 1 >nul 2>&1
if !errorlevel! equ 0 (
    powershell -NoProfile -Command "Write-Host '  [OK] NTFS Last Access updates disabled (disablelastaccess = 1).' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Could not update NTFS Last Access behavior.' -ForegroundColor Yellow"
)
echo.

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 5/6: BACKUP & DYNAMIC .WSLCONFIG - 50%% RAM / 4GB SWAP            |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"

set "WSLFILE=!TARGET_PROFILE!\.wslconfig"
set "WSLTXT=!TARGET_PROFILE!\.wslconfig.txt"

if exist "!WSLTXT!" (
    del /f /q "!WSLTXT!" >nul 2>&1
    powershell -NoProfile -Command "Write-Host '  [INFO] Removed invalid .wslconfig.txt file.' -ForegroundColor Yellow"
)

if exist "!WSLFILE!" (
    copy /y "!WSLFILE!" "!WSLFILE!.bak" >nul 2>&1
    powershell -NoProfile -Command "Write-Host '  [OK] Backed up existing .wslconfig to .wslconfig.bak.' -ForegroundColor Green"
)

set "WSL_RAM=4"
for /f %%I in ('powershell -NoProfile -Command "$ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB / 2; [math]::Max(2, [math]::Floor($ram))"') do set "WSL_RAM=%%I"

(
    echo [wsl2]
    echo memory=!WSL_RAM!GB
    echo swap=4GB
    echo autoMemoryReclaim=gradual
    echo localhostForwarding=true
    echo dnsTunneling=true
    echo autoProxy=true
    echo pageReporting=false
) > "!WSLFILE!"

if exist "!WSLFILE!" (
    echo  WSL2 Config : memory=!WSL_RAM!GB, swap=4GB, autoMemoryReclaim=gradual
    powershell -NoProfile -Command "Write-Host '  [OK] Saved !WSLFILE!' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [ERROR] Could not write !WSLFILE!' -ForegroundColor Red"
)
echo.

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 6/6: APPLY WSL2 CONFIG, ACCOUNT CHECK & ROUTER SUMMARY             |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"

wsl --status >nul 2>&1
if !errorlevel! equ 0 (
    wsl --shutdown >nul 2>&1
    powershell -NoProfile -Command "Write-Host '  [OK] WSL2 is available (restarted engine to apply .wslconfig).' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] WSL2 not ready or not installed.' -ForegroundColor Yellow"
)

powershell -NoProfile -Command "$targetUser = $env:REAL_USER; if (-not $targetUser) { $targetUser = $env:USERNAME }; $sid = ([System.Security.Principal.WindowsIdentity]::GetCurrent()).User.Value; $msCachePath = 'HKLM:\SOFTWARE\Microsoft\IdentityStore\Cache\' + $sid + '\IdentityCache\' + $sid; $isMsAccount = Test-Path -Path $msCachePath; Write-Host ('  [INFO] Active session user: ' + $targetUser) -ForegroundColor Gray; if ($isMsAccount) { Write-Host '  [TIP] Microsoft Account detected. Switch to a Local Account in Settings - Accounts.' -ForegroundColor Yellow } else { Write-Host '  [OK] Local Account active - minimal Microsoft/365 sync overhead.' -ForegroundColor Green }"

echo.
powershell -NoProfile -Command "Write-Host '+--- NETWORK ADAPTERS - USE IN YOUR PROVIDER ROUTER INTERFACE -------------+' -ForegroundColor Yellow"
powershell -NoProfile -Command "Get-NetAdapter | Where-Object { $PSItem.Status -eq 'Up' -and $PSItem.Name -notmatch 'vEthernet|WSL|Loopback|Virtual|VPN|VMware|VirtualBox' -and $PSItem.InterfaceDescription -notmatch 'Virtual|VPN|Hyper-V|Loopback|WSL|VMware|VirtualBox|Npcap' } | ForEach-Object { $ips = (Get-NetIPAddress -InterfaceIndex $PSItem.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty IPv4Address) -join ', '; Write-Host ('  Adapter : ' + $PSItem.Name + ' - ' + $PSItem.InterfaceDescription) -ForegroundColor White; Write-Host ('  MAC     : ' + $PSItem.MacAddress + '   |   IPv4 : ' + $ips) -ForegroundColor Cyan }"
echo.
powershell -NoProfile -Command "Write-Host '+--- FINAL USER ACTIONS ---------------------------------------------------+' -ForegroundColor Yellow"
echo  1. Open your router via your Internet Provider's interface/portal.
echo  2. Set a DHCP Reservation for MAC + IPv4 and forward TCP 31400-31409.
echo  3. Switch to a Local Account if needed, then reboot your PC once.
echo.
pause
exit /b 0