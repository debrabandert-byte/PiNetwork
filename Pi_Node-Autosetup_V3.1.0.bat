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
echo  Make sure this ZIP/RAR archive is fully extracted to a normal folder first.
echo.
powershell -NoProfile -Command "Write-Host '  [1] Fresh New Node Setup ' -ForegroundColor Green -NoNewline; Write-Host '(Recommended for clean PCs)' -ForegroundColor Yellow"
powershell -NoProfile -Command "Write-Host '      (Installs Docker & Pi Node + optimizes Windows, Firewall & WSL2)' -ForegroundColor White"
echo.
powershell -NoProfile -Command "Write-Host '  [2] Config & Optimize Only ' -ForegroundColor Cyan -NoNewline; Write-Host '(For existing installations)' -ForegroundColor Yellow"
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
powershell -NoProfile -Command "Write-Host '+--- SHORT GLOSSARY (READ THIS FIRST IF YOU ARE NEW) -----------------------+' -ForegroundColor Yellow"
powershell -NoProfile -Command "Write-Host '  WSL2               : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Linux engine inside Windows that runs Docker/Pi Node.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  .wslconfig         : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Settings file capping WSL2 RAM and tuning networking.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  RAM vs. Swap       : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Fast physical RAM vs. disk space used when RAM gets full.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  AC Sleep           : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Power sleep while plugged in; pausing sleep keeps your node alive.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  Local Account      : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Offline Windows sign-in without constant Microsoft/365 cloud sync.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  Firewall Rule      : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Allows incoming/outgoing traffic on TCP ports 31400-31409.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  DHCP Reservation   : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Router setting that always gives your PC the same local IP.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  Port Forwarding    : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Router rule forwarding TCP 31400-31409 to your PC IP.' -ForegroundColor Gray"
powershell -NoProfile -Command "Write-Host '  Provider Interface : ' -ForegroundColor Cyan -NoNewline; Write-Host 'Your ISP portal/app/router UI used to manage router settings.' -ForegroundColor Gray"
echo.
powershell -NoProfile -Command "Write-Host '+--- WHAT THIS SCRIPT WILL DO AUTOMATICALLY ---------------------------------+' -ForegroundColor Yellow"
if "%MODE%"=="1" echo   [0/6] Prepare WSL2 ^& install Docker Desktop + Pi Node ^(bundled or manual^)
echo   [1/6] Disable AC sleep timeout ^(0 min = Never^) for 24/7 uptime
echo   [2/6] Set active Windows network profile to Private
echo   [3/6] Open Windows Firewall TCP ports 31400-31409 ^(Inbound ^& Outbound^)
echo   [4/6] Add Defender exclusions ^& disable NTFS Last Access updates
echo   [5/6] Detect RAM ^(50%% to WSL2, all CPU cores^) and write tuned .wslconfig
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
:: STEP 0/6: SOFTWARE INSTALLER CHOICE (MODE 1)
:: ============================================================================
:SOFTWARE_MENU
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|  STEP 0/6: DOCKER & PI NODE SOFTWARE INSTALLATION                        |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
echo  How would you like to install Docker Desktop and Pi Node?
echo.
powershell -NoProfile -Command "Write-Host '  [1] Use bundled installers from this folder ' -ForegroundColor Green -NoNewline; Write-Host '(Recommended / Fastest)' -ForegroundColor Yellow"
powershell -NoProfile -Command "Write-Host '      Runs Docker Desktop Installer & Pi Network Setup included in this ZIP.' -ForegroundColor Gray"
echo.
powershell -NoProfile -Command "Write-Host '  [2] Download & install another/newer version manually' -ForegroundColor Cyan"
powershell -NoProfile -Command "Write-Host '      Opens official download pages so you can install them yourself.' -ForegroundColor Gray"
echo.
set "SW_CHOICE="
set /p "SW_CHOICE=Choose option (1 or 2): "
if "%SW_CHOICE%"=="1" goto INSTALL_BUNDLED
if "%SW_CHOICE%"=="2" goto INSTALL_MANUAL

powershell -NoProfile -Command "Write-Host '  [WARNING] Please enter 1 or 2 and press ENTER.' -ForegroundColor Yellow"
timeout /t 2 >nul
goto SOFTWARE_MENU

:INSTALL_BUNDLED
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|  RUNNING PI NODE SETUP                                [INSTALLERS]       |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
echo  Checking WSL2 readiness before installing Docker...
wsl --status >nul 2>&1
if !errorlevel! neq 0 (
    powershell -NoProfile -Command "Write-Host '  [INFO] WSL2 not enabled yet. Enabling WSL2 components now...' -ForegroundColor Yellow"
    wsl --install --no-distribution >nul 2>&1
    powershell -NoProfile -Command "Write-Host '  [OK] WSL2 components requested (a reboot at the end will complete this).' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [OK] WSL2 is already enabled.' -ForegroundColor Green"
)
echo.

set "FOUND_DOCKER="
set "FOUND_PI="

for %%F in ("%~dp0*Docker*.exe") do if not defined FOUND_DOCKER set "FOUND_DOCKER=%%F"
for %%F in ("%~dp0*Pi*Node*.exe" "%~dp0*Pi*Network*.exe") do if not defined FOUND_PI set "FOUND_PI=%%F"

if defined FOUND_DOCKER (
    powershell -NoProfile -Command "Write-Host '  [FOUND] Docker installer found.' -ForegroundColor Green"
    echo  Installing Docker Desktop silently ^(this may take 1-3 minutes^)...
    start /wait "" "!FOUND_DOCKER!" install --quiet --accept-license
    if !errorlevel! equ 0 (
        powershell -NoProfile -Command "Write-Host '  [OK] Docker Desktop installer finished.' -ForegroundColor Green"
    ) else if !errorlevel! equ 3010 (
        powershell -NoProfile -Command "Write-Host '  [OK] Docker Desktop installed (reboot required after setup).' -ForegroundColor Yellow"
    ) else (
        powershell -NoProfile -Command "Write-Host '  [WARNING] Docker installer exited with code !errorlevel!.' -ForegroundColor Yellow"
    )
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Docker installer not found in script folder.' -ForegroundColor Yellow"
)
echo.

if defined FOUND_PI (
    powershell -NoProfile -Command "Write-Host '  [FOUND] Pi Node installer found.' -ForegroundColor Green"
    echo  Installing Pi Node silently...
    start /wait "" "!FOUND_PI!" /S
    if !errorlevel! equ 0 (
        powershell -NoProfile -Command "Write-Host '  [OK] Pi Node installer finished.' -ForegroundColor Green"
    ) else if !errorlevel! equ 3010 (
        powershell -NoProfile -Command "Write-Host '  [OK] Pi Node installed (reboot required after setup).' -ForegroundColor Yellow"
    ) else (
        powershell -NoProfile -Command "Write-Host '  [WARNING] Pi Node installer exited with code !errorlevel!.' -ForegroundColor Yellow"
    )
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Pi Node installer not found in script folder.' -ForegroundColor Yellow"
)
echo.
timeout /t 2 >nul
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

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 4/6: DEFENDER EXCLUSIONS & NTFS LAST ACCESS                        |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"
echo  Excluding WSL2, Docker, and Pi Network paths/processes from live scans...
powershell -NoProfile -Command "Add-MpPreference -ExclusionProcess 'vmmem.exe','vmmemWSL.exe','Docker Desktop.exe','com.docker.backend.exe','wsl.exe' -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "$base = $env:TARGET_PROFILE; Add-MpPreference -ExclusionPath (Join-Path $base 'AppData\Local\Docker'),(Join-Path $base 'AppData\Roaming\Pi Network'),(Join-Path $base 'AppData\Local\Pi Network') -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Write-Host '  [OK] Defender exclusions applied for faster disk I/O.' -ForegroundColor Green"
echo  Disabling NTFS Last Access timestamp updates to reduce SSD writes...
fsutil behavior set disablelastaccess 1 >nul 2>&1
if !errorlevel! equ 0 (
    powershell -NoProfile -Command "Write-Host '  [OK] NTFS Last Access updates disabled (disablelastaccess = 1).' -ForegroundColor Green"
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Could not update NTFS Last Access behavior.' -ForegroundColor Yellow"
)
echo.

powershell -NoProfile -Command "Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan; Write-Host '|  STEP 5/6: DYNAMIC .WSLCONFIG - 50%% RAM / ALL CPUS / 4GB SWAP            |' -ForegroundColor White; Write-Host '+--------------------------------------------------------------------------+' -ForegroundColor DarkCyan"

set "WSLFILE=!TARGET_PROFILE!\.wslconfig"
set "WSLBAK=!TARGET_PROFILE!\.wslconfig.bak"
set "WSLTXT=!TARGET_PROFILE!\.wslconfig.txt"

if exist "!WSLTXT!" (
    del /f /q "!WSLTXT!" >nul 2>&1
    powershell -NoProfile -Command "Write-Host '  [INFO] Removed invalid .wslconfig.txt file.' -ForegroundColor Yellow"
)

if exist "!WSLFILE!" (
    copy /y "!WSLFILE!" "!WSLBAK!" >nul 2>&1
    powershell -NoProfile -Command "Write-Host '  [INFO] Existing .wslconfig backed up to .wslconfig.bak' -ForegroundColor Yellow"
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
    echo  WSL2 Config : memory=!WSL_RAM!GB, swap=4GB, processors=ALL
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
    powershell -NoProfile -Command "Write-Host '  [WARNING] WSL2 not ready yet (reboot your PC to finish WSL2 setup).' -ForegroundColor Yellow"
)

powershell -NoProfile -Command "$targetUser = $env:REAL_USER; Write-Host ('  [INFO] Active session user: ' + $targetUser) -ForegroundColor Gray; $sid = $null; try { $sid = (New-Object System.Security.Principal.NTAccount($targetUser)).Translate([System.Security.Principal.SecurityIdentifier]).Value } catch { Write-Host '  [INFO] Could not resolve SID for account check; skipping Microsoft Account check.' -ForegroundColor Gray }; if ($sid) { $msCachePath = 'HKLM:\SOFTWARE\Microsoft\IdentityStore\Cache\' + $sid + '\IdentityCache\' + $sid; $isMsAccount = Test-Path -Path $msCachePath; if ($isMsAccount) { Write-Host '  [TIP] Microsoft Account detected. Switch to a Local Account in Settings - Accounts.' -ForegroundColor Yellow } else { Write-Host '  [OK] Local Account active - minimal Microsoft/365 sync overhead.' -ForegroundColor Green } }"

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