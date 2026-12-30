@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "APP_VER=3.2.2"
set "DOCKER_URL=https://www.docker.com/products/docker-desktop/"
set "PI_URL=https://minepi.com/pi-node/"
title Pi Node Auto-Setup (v%APP_VER% - GitHub Edition)

:: ADMIN CHECK
fltmc >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Red; Write-Host '                       ADMINISTRATOR RIGHTS REQUIRED                       ' -ForegroundColor Red; Write-Host '+==========================================================================+' -ForegroundColor Red; Write-Host '         Right-click this file and choose Run as administrator.            ' -ForegroundColor Yellow"
    echo.
    pause
    exit /b 1
)

:: DETECT DESKTOP USER PROFILE
set "TARGET_PROFILE=%USERPROFILE%"
for /f "usebackq delims=" %%U in (`powershell -NoProfile -Command "$u=(Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).UserName; if($u){$u.Split('\')[-1]}" 2^>nul`) do (
    if exist "C:\Users\%%U\" set "TARGET_PROFILE=C:\Users\%%U"
)

:SELECT_MODE
cls
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|             PI NODE GUIDED AUTO-SETUP (v%APP_VER% - GITHUB EDITION)                |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
powershell -NoProfile -Command "Write-Host '  [1] Fresh New Node Setup ' -ForegroundColor Green -NoNewline; Write-Host '(Recommended for clean PCs)' -ForegroundColor Yellow"
echo       Installs Docker Desktop via winget ^& opens official Pi Node download page,
echo       then configures Windows and WSL2.
echo.
powershell -NoProfile -Command "Write-Host '  [2] Configure ^& Optimize Only ' -ForegroundColor Cyan -NoNewline; Write-Host '(For existing installations)' -ForegroundColor Yellow"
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
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|           PI NODE GUIDED AUTO-SETUP (v%APP_VER%) OVERVIEW                 |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo.
powershell -NoProfile -Command "Write-Host '  No changes are made until you confirm below.' -ForegroundColor Green"
echo.
powershell -NoProfile -Command "Write-Host '  GLOSSARY' -ForegroundColor Cyan"
echo   WSL2              Linux environment used by Docker/Pi Node.
echo   .wslconfig        Global WSL2 settings file.
echo   RAM / Swap        Physical memory / disk space used as overflow.
echo   AC Sleep          Sleep while plugged in; disabling it helps 24/7 uptime.
echo   Firewall Rule     Allows inbound TCP 31400-31409 on Private networks.
echo   Defender Excl.    Optional exclusions for selected Docker data folders.
echo   DHCP Reservation  Router setting that keeps the PC on the same LAN IP.
echo   Port Forwarding   Router rule forwarding TCP 31400-31409 to your PC.
echo.
powershell -NoProfile -Command "Write-Host '  WHAT THIS SCRIPT WILL DO AFTER CONFIRMATION' -ForegroundColor Cyan"
if "%MODE%"=="1" echo   [0] Install Docker Desktop (via winget) ^& open official Pi Node download.
echo   [1/5] Disable AC sleep timeout (0 min = Never).
echo   [2/5] Add inbound Firewall rule TCP 31400-31409 (Private profile only).
echo   [3/5] Optionally add limited Microsoft Defender folder exclusions.
echo   [4/5] Detect RAM, safely update WSL2 .wslconfig, and optionally restart WSL.
echo   [5/5] Show active network adapters and exact firewall profile status.
echo.
powershell -NoProfile -Command "Write-Host '  SECURITY CHOICES' -ForegroundColor Yellow"
echo   - No third-party binaries bundled; software comes from winget or official sites.
echo   - Defender exclusions are optional and limited to existing Docker data folders.
echo   - No WSL process exclusions are added.
echo   - Network profiles are NOT changed automatically.
echo   - No broad outbound firewall rule is added.
echo   - Existing unrelated .wslconfig settings are preserved; a timestamped backup is made.
echo   - Router settings are never changed by this script.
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
powershell -NoProfile -Command "Write-Host '  [2] ' -ForegroundColor Cyan -NoNewline; Write-Host 'Open official download pages to download and install manually.' -ForegroundColor White"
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
    powershell -NoProfile -Command "Write-Host '  [INFO] WSL2 is not yet active. Requesting WSL2 component installation...' -ForegroundColor Yellow"
    wsl --install --no-distribution
    if errorlevel 1 (
        powershell -NoProfile -Command "Write-Host '  [WARNING] WSL installation returned an error. Check Windows features and reboot requirements.' -ForegroundColor Yellow"
    )
    echo.
    powershell -NoProfile -Command "Write-Host '  [IMPORTANT] A Windows restart may be required to finish WSL2 setup.' -ForegroundColor Yellow"
)

where winget >nul 2>&1
if not errorlevel 1 (
    echo  Installing Docker Desktop via winget...
    winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        powershell -NoProfile -Command "Write-Host '  [WARNING] winget returned a non-zero exit code. Opening Docker download page as fallback...' -ForegroundColor Yellow"
        start "" "%DOCKER_URL%"
    )
) else (
    powershell -NoProfile -Command "Write-Host '  [WARNING] winget not found. Opening Docker download page...' -ForegroundColor Yellow"
    start "" "%DOCKER_URL%"
)
echo.
echo  Opening official Pi Node download page (not available in winget)...
start "" "%PI_URL%"
echo.
echo  Complete the Docker and Pi Node installation, then press any key to continue...
pause >nul
goto RUN_STEPS

:INSTALL_MANUAL
echo.
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Cyan; Write-Host '|                         OFFICIAL DOWNLOAD PAGES                          |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Cyan"
echo   Docker Desktop : %DOCKER_URL%
echo   Pi Network     : %PI_URL%
echo.
choice /c YN /n /m "Open both official websites now? [Y/N]: "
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
powercfg -change -standby-timeout-ac 0 >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Could not update AC sleep timeout.' -ForegroundColor Yellow"
) else (
    powershell -NoProfile -Command "Write-Host '  [OK] AC sleep set to Never.' -ForegroundColor Green"
)

echo.
powershell -NoProfile -Command "Write-Host '  [2/5] Configuring Windows Firewall...' -ForegroundColor Cyan"
echo        Inbound TCP 31400-31409, Private profile only.
netsh advfirewall firewall delete rule name="Pi Node Ports 31400-31409" >nul 2>&1
netsh advfirewall firewall add rule name="Pi Node Ports 31400-31409" dir=in action=allow protocol=TCP localport=31400-31409 profile=private >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Firewall rule creation failed. Check Windows Firewall status.' -ForegroundColor Yellow"
) else (
    powershell -NoProfile -Command "Write-Host '  [OK] Inbound Private-profile rule created. Current rule details:' -ForegroundColor Green"
    netsh advfirewall firewall show rule name="Pi Node Ports 31400-31409"
    if errorlevel 1 powershell -NoProfile -Command "Write-Host '  [WARNING] The rule was added but could not be queried for verification.' -ForegroundColor Yellow"
)

echo.
powershell -NoProfile -Command "Write-Host '  [3/5] Optional Microsoft Defender exclusions...' -ForegroundColor Cyan"
echo        Only existing Docker data folders are considered. No process exclusions.
choice /c YN /n /m "Add limited Microsoft Defender folder exclusions? [Y/N]: "
if not errorlevel 2 (
    powershell -NoProfile -Command "$tp=$env:TARGET_PROFILE; $candidates=@('C:\ProgramData\DockerDesktop',(Join-Path $tp 'AppData\Local\Docker\wsl'),(Join-Path $tp 'AppData\Local\Docker\wsl\data')); $added=@(); $failed=@(); foreach($p in ($candidates | Select-Object -Unique)){ if(Test-Path -LiteralPath $p -PathType Container){ try { Add-MpPreference -ExclusionPath $p -ErrorAction Stop; $added += $p } catch { $failed += ($p + ': ' + $_.Exception.Message) } } }; $current=(Get-MpPreference -ErrorAction SilentlyContinue).ExclusionPath; foreach($p in $added){ if(-not ($current -contains $p)){ $failed += ($p + ': not found in Defender exclusion list after adding') } }; if($added.Count -gt 0){ Write-Host ('  [OK] Requested folder exclusions: ' + ($added -join '; ')) -ForegroundColor Green } else { Write-Host '  [INFO] No matching Docker data folders exist yet; nothing was added.' -ForegroundColor Cyan }; if($failed.Count -gt 0){ Write-Host ('  [WARNING] Some exclusions could not be verified: ' + ($failed -join ' | ')) -ForegroundColor Yellow }; if(-not (Get-Command Add-MpPreference -ErrorAction SilentlyContinue)){ Write-Host '  [WARNING] Microsoft Defender PowerShell commands are unavailable.' -ForegroundColor Yellow }"
) else (
    powershell -NoProfile -Command "Write-Host '  [INFO] Skipped Microsoft Defender exclusions.' -ForegroundColor Cyan"
)

echo.
powershell -NoProfile -Command "Write-Host '  [4/5] Creating/updating WSL2 .wslconfig (50%% RAM, max 12GB)...' -ForegroundColor Cyan"
set "WSL_RAM="
for /f %%R in ('powershell -NoProfile -Command "[math]::Min(12,[math]::Max(1,[math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/2GB)))" 2^>nul') do set "WSL_RAM=%%R"
if not defined WSL_RAM set "WSL_RAM=4"
set /a "WSL_SWAP=WSL_RAM / 2"
if !WSL_SWAP! LSS 1 set "WSL_SWAP=1"
set "WSLFILE=%TARGET_PROFILE%\.wslconfig"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $p=$env:WSLFILE; $ram=$env:WSL_RAM; $sw=$env:WSL_SWAP; $lines=[System.Collections.Generic.List[string]]::new(); $backup='(new file; no backup needed)'; if(Test-Path -LiteralPath $p){ $backup=$p+'.bak-'+(Get-Date -Format 'yyyyMMdd-HHmmss'); Copy-Item -LiteralPath $p -Destination $backup -ErrorAction Stop; $section=''; foreach($line in [System.IO.File]::ReadAllLines($p)){ if($line -match '^\s*\[([^\]]+)\]'){ $section=$Matches[1].ToLowerInvariant() }; $key=''; if($line -match '^\s*([^#;][^=]*)='){ $key=$Matches[1].Trim().ToLowerInvariant() }; if(($section -eq 'wsl2' -and $key -in @('memory','swap','localhostforwarding','dnstunneling','autoproxy','pagereporting')) -or ($section -eq 'experimental' -and $key -eq 'automemoryreclaim')){ continue }; $lines.Add($line) } }; function Set-SectionSettings([System.Collections.Generic.List[string]]$list,[string]$name,[string[]]$settings){ $idx=-1; for($i=0;$i -lt $list.Count;$i++){ if($list[$i] -match ('^\s*\['+[regex]::Escape($name)+'\]\s*$')){ $idx=$i; break } }; if($idx -lt 0){ if($list.Count -gt 0 -and $list[$list.Count-1] -ne ''){ $list.Add('') }; $list.Add('['+$name+']'); $idx=$list.Count-1 }; $at=$idx+1; while($at -lt $list.Count -and $list[$at] -notmatch '^\s*\[[^\]]+\]'){ $at++ }; foreach($setting in $settings){ $list.Insert($at,$setting); $at++ } }; Set-SectionSettings $lines 'wsl2' @('memory='+$ram+'GB','swap='+$sw+'GB','localhostForwarding=true','dnsTunneling=true','autoProxy=true','pageReporting=true'); Set-SectionSettings $lines 'experimental' @('autoMemoryReclaim=gradual'); $tmp=$p+'.tmp'; [System.IO.File]::WriteAllLines($tmp,$lines,[System.Text.Encoding]::ASCII); Move-Item -LiteralPath $tmp -Destination $p -Force -ErrorAction Stop; Write-Host ('[OK] .wslconfig updated. Backup: '+$backup) -ForegroundColor Green; Write-Host ('[OK] WSL memory: '+$ram+'GB; swap: '+$sw+'GB') -ForegroundColor Green"
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host '  [WARNING] Could not safely update .wslconfig. Check permissions and the profile path.' -ForegroundColor Yellow"
) else (
    echo  ----------------------------------------
    if exist "%WSLFILE%" type "%WSLFILE%"
    echo  ----------------------------------------
)

wsl --status >nul 2>&1
if not errorlevel 1 (
    choice /c YN /n /m "Restart WSL now to apply settings (stops running containers)? [Y/N]: "
    if not errorlevel 2 (
        wsl --shutdown
        if errorlevel 1 powershell -NoProfile -Command "Write-Host '  [WARNING] WSL shutdown returned an error.' -ForegroundColor Yellow"
    )
) else (
    powershell -NoProfile -Command "Write-Host '  [INFO] WSL is not currently reporting ready; restart Windows if installation requested it.' -ForegroundColor Cyan"
)

echo.
powershell -NoProfile -Command "Write-Host '  [5/5] Active network adapters & firewall profile check...' -ForegroundColor Cyan"
powershell -NoProfile -Command "$adapters=@(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -notmatch 'vEthernet|WSL|Loopback|Virtual|VPN|VMware|VirtualBox' -and $_.InterfaceDescription -notmatch 'Virtual|VPN|Hyper-V|Loopback|WSL|VMware|VirtualBox|Npcap' }); if($adapters.Count -eq 0){ Write-Host '  [INFO] No eligible active physical network adapter was detected.' -ForegroundColor Cyan }; foreach($a in $adapters){ $ip=(Get-NetIPAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress) -join ', '; $prof=(Get-NetConnectionProfile -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty NetworkCategory); Write-Host ('  Adapter: ' + $a.Name + ' - ' + $a.InterfaceDescription); Write-Host ('  MAC: ' + $a.MacAddress + ' | IPv4: ' + $ip) -ForegroundColor Cyan; if($prof -eq 'Private'){ Write-Host '  [OK] Profile is PRIVATE; the firewall rule applies.' -ForegroundColor Green } elseif($prof -eq 'Public'){ Write-Host '  [WARNING] Profile is PUBLIC; the Private firewall rule does not apply.' -ForegroundColor Yellow } elseif($prof -eq 'DomainAuthenticated'){ Write-Host '  [WARNING] Profile is DOMAIN AUTHENTICATED; the Private-only rule does not apply.' -ForegroundColor Yellow } else { Write-Host ('  [WARNING] Profile could not be determined: ' + $prof) -ForegroundColor Yellow } }"

echo.
powershell -NoProfile -Command "Write-Host '+==========================================================================+' -ForegroundColor Green; Write-Host '|                              SETUP FINISHED                              |' -ForegroundColor White; Write-Host '+==========================================================================+' -ForegroundColor Green"
echo.
echo  1. Reboot Windows if WSL or an installer requested it.
echo  2. If your network profile showed PUBLIC or DOMAIN AUTHENTICATED, check
echo     whether the correct firewall profile is appropriate for your network.
echo  3. Reserve a fixed LAN IP for this PC in your router (DHCP reservation).
echo  4. If required, forward TCP 31400-31409 to that fixed LAN IP.
echo  5. Only forward ports if you understand the security implications and
echo     need inbound connectivity. Router settings are not changed here.
echo.
pause
exit /b 0
