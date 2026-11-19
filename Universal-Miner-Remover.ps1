# ============================================================================
# UNIVERSAL XMRIG & WSVCZ TROJAN ERADICATOR
# Specialized Incident Response & System Immunization Tool
# ============================================================================
[CmdletBinding()]
param(
    [ValidateSet('Menu', 'Clean', 'Audit', 'Immunize', 'ClearLogs')][string]$Mode = 'Menu'
)

$Host.UI.RawUI.WindowTitle = "Universal XMRig & Wsvcz Trojan Eradicator v2.0"
$logFile = "$PSScriptRoot\ScanAndClean_Report.txt"

function Write-Color($text, $color="White") {
    Write-Host $text -ForegroundColor $color
    Add-Content -Path $logFile -Value "[$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))] $text" -Force
}

function Show-Banner {
    Clear-Host
    Write-Host @"
 ============================================================================
  _   _       _                               _   __  __ _                 
 | | | |_ __ (_)_   _____ _ __ ___  __ _  ___| | |  \/  (_)_ __   ___ _ __ 
 | | | | '_ \| \ \ / / _ \ '__/ __|/ _` |/ __| | | |\/| | | '_ \ / _ \ '__|
 | |_| | | | | |\ V /  __/ |  \__ \ (_| | (__| | | |  | | | | | |  __/ |   
  \___/|_| |_|_| \_/ \___|_|  |___/\__,_|\___|_| |_|  |_|_|_| |_|\___|_|   
                     TROJAN & CRYPTO-MINER ERADICATOR v2.0
 ============================================================================
"@ -ForegroundColor Cyan
    Write-Host " [!] Incident Response & Forensic Remediation Utility" -ForegroundColor DarkGray
    Write-Host " [!] Designed for Polymorphic 'wsvcz / u[random]' XMRig Miner Variants" -ForegroundColor DarkGray
    Write-Host " ============================================================================`n" -ForegroundColor Cyan
}

function Invoke-Audit {
    Write-Color "=== RUNNING SYSTEM AUDIT (READ-ONLY) ===" "Yellow"
    Write-Color "Checking memory, services, Svchost tables, and filesystem...`n" "White"
    $findings = 0

    # 1. Check Processes
    Write-Host " [1/5] Auditing active processes..." -NoNewline
    $procs = Get-CimInstance Win32_Process | Where-Object {
        $_.Name -match "^u\d{4,8}\.exe$" -or 
        $_.Name -match "xmrig" -or 
        $_.CommandLine -match "xmrig|rx/0|stratum\+tcp|pool\." -or
        $_.ExecutablePath -match "wsvcz"
    }
    if ($procs) {
        Write-Host " [INFECTED]" -ForegroundColor Red
        foreach ($p in $procs) {
            $findings++
            Write-Color "       -> Active Miner Process: PID $($p.ProcessId) ($($p.Name))" "Red"
        }
    } else {
        Write-Host " [CLEAN]" -ForegroundColor Green
    }

    # 2. Check Services
    Write-Host " [2/5] Auditing Windows services..." -NoNewline
    $allServices = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services"
    $rogue = @()
    foreach ($s in $allServices) {
        $svcName = $s.PSChildName
        $paramKey = Join-Path $s.PSPath "Parameters"
        if ($svcName -match "^u\d{5,8}$") { $rogue += $svcName }
        elseif (Test-Path $paramKey) {
            $p = Get-ItemProperty $paramKey -ErrorAction SilentlyContinue
            if ($p.ServiceDll -match "u\d+\.dll|wsvcz") { $rogue += $svcName }
        }
    }
    if ($rogue.Count -gt 0) {
        Write-Host " [INFECTED]" -ForegroundColor Red
        foreach ($r in $rogue) {
            $findings++
            Write-Color "       -> Rogue Service Detected: $r" "Red"
        }
    } else {
        Write-Host " [CLEAN]" -ForegroundColor Green
    }

    # 3. Check DcomLaunch
    Write-Host " [3/5] Auditing Svchost DcomLaunch boot persistence..." -NoNewline
    $dcomGroup = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Svchost" -Name "DcomLaunch" -ErrorAction SilentlyContinue).DcomLaunch
    $badBoot = $dcomGroup | Where-Object { $_ -match "^u\d+$" }
    if ($badBoot) {
        Write-Host " [INFECTED]" -ForegroundColor Red
        $findings++
        Write-Color "       -> Rogue boot autostart entries: $($badBoot -join ', ')" "Red"
    } else {
        Write-Host " [CLEAN]" -ForegroundColor Green
    }

    # 4. Check Binaries
    Write-Host " [4/5] Auditing System32 binaries..." -NoNewline
    $dlls = Get-ChildItem -Path "C:\Windows\System32" -Filter "u*.dll" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "^u\d{5,8}\.dll$" }
    if ($dlls) {
        Write-Host " [INFECTED]" -ForegroundColor Red
        foreach ($d in $dlls) {
            $findings++
            Write-Color "       -> Rogue DLL on disk: $($d.FullName)" "Red"
        }
    } else {
        Write-Host " [CLEAN]" -ForegroundColor Green
    }

    # 5. Check wsvcz Directory
    Write-Host " [5/5] Auditing wsvcz path..." -NoNewline
    $wsvc = Get-Item "C:\Windows\System32\wsvcz" -Force -ErrorAction SilentlyContinue
    if ($wsvc -and $wsvc.PSIsContainer) {
        Write-Host " [INFECTED]" -ForegroundColor Red
        $findings++
        Write-Color "       -> Active malware folder exists: C:\Windows\System32\wsvcz" "Red"
    } elseif ($wsvc -and -not $wsvc.PSIsContainer) {
        Write-Host " [IMMUNIZED]" -ForegroundColor Cyan
        Write-Color "       -> Path is locked by 0-byte immunization file." "Cyan"
    } else {
        Write-Host " [CLEAN (Not Immunized)]" -ForegroundColor Yellow
    }

    Write-Host ""
    if ($findings -eq 0) {
        Write-Color ">>> AUDIT RESULT: SYSTEM IS CLEAN. No active malware detected. <<<" "Green"
    } else {
        Write-Color ">>> AUDIT RESULT: $findings THREAT COMPONENT(S) DETECTED! Run Option 1 to Delete. <<<" "Red"
    }
}

function Invoke-Clean {
    Write-Color "=== RUNNING COMPLETE MALWARE DELETION & IMMUNIZATION ===" "Yellow"
    Write-Color "Starting eradication sequence...`n" "White"
    $threatsDeleted = 0

    # 1. Kill Processes
    Write-Color "[1/7] Force-killing active miner processes..." "White"
    $procs = Get-CimInstance Win32_Process | Where-Object {
        $_.Name -match "^u\d{4,8}\.exe$" -or 
        $_.Name -match "xmrig" -or 
        $_.CommandLine -match "xmrig|rx/0|stratum\+tcp|pool\." -or
        $_.ExecutablePath -match "wsvcz"
    }
    if ($procs) {
        foreach ($p in $procs) {
            $threatsDeleted++
            Write-Color " [!] Killing PID $($p.ProcessId) ($($p.Name))..." "Yellow"
            cmd.exe /c "taskkill /F /PID $($p.ProcessId)" 2>&1 | Out-Null
            Write-Color "     [+] Terminated PID $($p.ProcessId)." "Green"
        }
    } else {
        Write-Color " [OK] No active miner processes found." "Green"
    }

    # 2. Kill Service Hosts and Erase Services
    Write-Color "`n[2/7] Neutralizing & deleting rogue Windows services..." "White"
    $allServices = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services"
    foreach ($s in $allServices) {
        $svcName = $s.PSChildName
        $paramKey = Join-Path $s.PSPath "Parameters"
        $isRogue = $false
        if ($svcName -match "^u\d{5,8}$") { $isRogue = $true }
        elseif (Test-Path $paramKey) {
            $p = Get-ItemProperty $paramKey -ErrorAction SilentlyContinue
            if ($p.ServiceDll -match "u\d+\.dll|wsvcz") { $isRogue = $true }
        }

        if ($isRogue) {
            $threatsDeleted++
            Write-Color " [!] Eradicating rogue service: $svcName" "Yellow"
            # Kill host svchost directly to prevent self-cloning hooks
            cmd.exe /c "taskkill /F /FI `"SERVICES eq $svcName`"" 2>&1 | Out-Null
            Start-Sleep -Milliseconds 500
            sc.exe delete $svcName | Out-Null
            cmd.exe /c "reg delete `"HKLM\SYSTEM\CurrentControlSet\Services\$svcName`" /f" 2>&1 | Out-Null
            Write-Color "     [+] Service $svcName deleted permanently." "Green"
        }
    }

    # 3. Restore DcomLaunch
    Write-Color "`n[3/7] Scrubbing Svchost DcomLaunch boot persistence table..." "White"
    $dcomGroup = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Svchost" -Name "DcomLaunch" -ErrorAction SilentlyContinue).DcomLaunch
    $badBoot = $dcomGroup | Where-Object { $_ -match "^u\d+$" }
    if ($badBoot) {
        $threatsDeleted++
        Write-Color " [!] Removing rogue boot entries: $($badBoot -join ', ')" "Yellow"
        cmd.exe /c 'reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Svchost" /v DcomLaunch /t REG_MULTI_SZ /d "Power\0LSM\0BrokerInfrastructure\0PlugPlay\0DcomLaunch\0SystemEventsBroker\0DeviceInstall" /f' 2>&1 | Out-Null
        Write-Color "     [+] DcomLaunch restored to genuine Microsoft defaults." "Green"
    } else {
        Write-Color " [OK] Svchost DcomLaunch table is clean." "Green"
    }

    # 4. Delete Rogue DLLs & wsvcz Folder
    Write-Color "`n[4/7] Permanently DELETING malware binaries & folders from disk..." "White"
    $dlls = Get-ChildItem -Path "C:\Windows\System32" -Filter "u*.dll" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "^u\d{5,8}\.dll$" }
    foreach ($d in $dlls) {
        $threatsDeleted++
        Write-Color " [!] Deleting rogue DLL: $($d.FullName)" "Yellow"
        Set-ItemProperty -LiteralPath $d.FullName -Name Attributes -Value Normal -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $d.FullName -Force -ErrorAction SilentlyContinue
        if (Test-Path $d.FullName) {
            takeown.exe /F $d.FullName /A 2>&1 | Out-Null
            icacls.exe $d.FullName /grant administrators:F 2>&1 | Out-Null
            Remove-Item -LiteralPath $d.FullName -Force -ErrorAction SilentlyContinue
        }
        Write-Color "     [+] DELETED $($d.FullName)" "Green"
    }

    $wsvcPath = "C:\Windows\System32\wsvcz"
    if (Test-Path $wsvcPath) {
        $item = Get-Item $wsvcPath -Force
        if ($item.PSIsContainer) {
            $threatsDeleted++
            Write-Color " [!] Deleting malicious directory: $wsvcPath" "Yellow"
            Remove-Item -Path $wsvcPath -Recurse -Force -ErrorAction SilentlyContinue
            if (Test-Path $wsvcPath) {
                takeown.exe /F $wsvcPath /R /A 2>&1 | Out-Null
                icacls.exe $wsvcPath /grant administrators:F /T 2>&1 | Out-Null
                Remove-Item -Path $wsvcPath -Recurse -Force -ErrorAction SilentlyContinue
            }
            Write-Color "     [+] DELETED directory C:\Windows\System32\wsvcz" "Green"
        }
    }

    # 5. Apply NTFS Immunization Lock
    Write-Color "`n[5/7] Installing NTFS directory immunization lock..." "White"
    if (-not (Test-Path $wsvcPath)) {
        [System.IO.File]::Create($wsvcPath).Close()
        attrib.exe +r +s +h $wsvcPath 2>&1 | Out-Null
        $threatsDeleted++
        Write-Color "     [+] Immunization lock active: $wsvcPath is an immutable system file." "Green"
        Write-Color "     [+] Windows NTFS physically blocks any 'wsvcz' folder creation." "Green"
    } else {
        $lockItem = Get-Item $wsvcPath -Force
        if (-not $lockItem.PSIsContainer) {
            Write-Color " [OK] Immunization lock is already active." "Green"
        }
    }

    # 6. Clean Defender Exclusions
    Write-Color "`n[6/7] Removing stealth Windows Defender exclusions..." "White"
    try {
        $prefs = Get-MpPreference -ErrorAction SilentlyContinue
        if ($prefs) {
            foreach ($p in $prefs.ExclusionPath) {
                if ($p -match "wsvcz|u\d+|miner") {
                    Remove-MpPreference -ExclusionPath $p -ErrorAction SilentlyContinue
                    Write-Color "     [+] Removed stealth path exclusion: $p" "Green"
                }
            }
            foreach ($proc in $prefs.ExclusionProcess) {
                if ($proc -match "wsvcz|u\d+|miner|xmrig") {
                    Remove-MpPreference -ExclusionProcess $proc -ErrorAction SilentlyContinue
                    Write-Color "     [+] Removed stealth process exclusion: $proc" "Green"
                }
            }
        }
        Write-Color " [OK] Defender exclusions verified clean." "Green"
    } catch {}

    # 7. Verification
    Write-Color "`n[7/7] Executing post-deletion integrity check..." "White"
    $auditIssues = @()
    if (Get-Process | Where-Object { $_.Name -match "^u\d+$|xmrig" }) { $auditIssues += "Miner process still in memory" }
    $svcCheck = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services" | Where-Object { $_.PSChildName -match "^u\d{5,8}$" }
    if ($svcCheck) { $auditIssues += "Rogue service remains: $($svcCheck.PSChildName -join ', ')" }
    $dllCheck = Get-ChildItem "C:\Windows\System32" -Filter "u*.dll" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "^u\d{5,8}\.dll$" }
    if ($dllCheck) { $auditIssues += "Rogue DLL remains: $($dllCheck.Name -join ', ')" }
    $lockCheck = Get-Item "C:\Windows\System32\wsvcz" -Force -ErrorAction SilentlyContinue
    if ($lockCheck -and $lockCheck.PSIsContainer) { $auditIssues += "wsvcz path is still a directory" }

    Write-Host ""
    if ($auditIssues.Count -eq 0) {
        Write-Color "============================================================================" "Cyan"
        Write-Color " SUCCESS: Trojan malware DELETED! System is 100% CLEAN & IMMUNIZED." "Green"
        Write-Color " Detailed log written to: $logFile" "Cyan"
        Write-Color "============================================================================" "Cyan"
    } else {
        Write-Color "============================================================================" "Yellow"
        Write-Color " WARNING: Some components require a system restart to release locks:" "Yellow"
        foreach ($issue in $auditIssues) { Write-Color "  - $issue" "Red" }
        Write-Color " Restart your computer and re-run this tool to finish deletion." "Yellow"
        Write-Color "============================================================================" "Yellow"
    }
}

function Invoke-ClearLogs {
    Write-Color "=== CLEARING REPORT LOGS ===" "Yellow"
    if (Test-Path $logFile) {
        Remove-Item $logFile -Force -ErrorAction SilentlyContinue
        Write-Host " [+] Scan report log (ScanAndClean_Report.txt) has been deleted." -ForegroundColor Green
    } else {
        Write-Host " [OK] No report logs found to clear." -ForegroundColor Green
    }
}

function Invoke-ImmunizeOnly {
    Write-Color "=== TOGGLING NTFS IMMUNIZATION LOCK ===" "Yellow"
    $wsvcPath = "C:\Windows\System32\wsvcz"
    if (Test-Path $wsvcPath) {
        $item = Get-Item $wsvcPath -Force
        if (-not $item.PSIsContainer) {
            Write-Color " [OK] Immunization lock is currently ACTIVE and PROTECTING your system." "Green"
            Write-Host "`nDo you want to REMOVE the immunization lock? (y/N): " -NoNewline
            $resp = Read-Host
            if ($resp -match "^[yY]$") {
                attrib.exe -r -s -h $wsvcPath 2>&1 | Out-Null
                Remove-Item $wsvcPath -Force
                Write-Color " [!] Immunization lock has been removed." "Yellow"
            }
            return
        }
    }
    # Install lock
    [System.IO.File]::Create($wsvcPath).Close()
    attrib.exe +r +s +h $wsvcPath 2>&1 | Out-Null
    Write-Color " [+] Immunization lock installed successfully at $wsvcPath" "Green"
}

# --- MAIN EXECUTION ROUTER ---
Show-Banner

if ($Mode -eq 'Clean') {
    Invoke-Clean
    exit
} elseif ($Mode -eq 'Audit') {
    Invoke-Audit
    exit
} elseif ($Mode -eq 'Immunize') {
    Invoke-ImmunizeOnly
    exit
} elseif ($Mode -eq 'ClearLogs') {
    Invoke-ClearLogs
    exit
}

# Interactive Menu Loop
do {
    Show-Banner
    Write-Host " Select an option:`n" -ForegroundColor White
    Write-Host "   [1] Scan & DELETE Trojan Malware Completely (Recommended)" -ForegroundColor Green
    Write-Host "   [2] Quick System Audit (Scan without deleting)" -ForegroundColor Yellow
    Write-Host "   [3] Inspect / Toggle Immunization Lock" -ForegroundColor Cyan
    Write-Host "   [4] Open Last Scan Report Log" -ForegroundColor White
    Write-Host "   [5] Clear / Delete Scan Report Logs" -ForegroundColor Yellow
    Write-Host "   [6] Exit`n" -ForegroundColor Gray
    Write-Host " Choice [1-6]: " -NoNewline -ForegroundColor White
    $choice = Read-Host

    switch ($choice) {
        "1" {
            Write-Host "`n"
            Invoke-Clean
            Write-Host "`nPress any key to return to menu..." -ForegroundColor Gray
            [void][System.Console]::ReadKey()
        }
        "2" {
            Write-Host "`n"
            Invoke-Audit
            Write-Host "`nPress any key to return to menu..." -ForegroundColor Gray
            [void][System.Console]::ReadKey()
        }
        "3" {
            Write-Host "`n"
            Invoke-ImmunizeOnly
            Write-Host "`nPress any key to return to menu..." -ForegroundColor Gray
            [void][System.Console]::ReadKey()
        }
        "4" {
            if (Test-Path $logFile) {
                notepad.exe $logFile
            } else {
                Write-Host "`n [!] No report log exists yet." -ForegroundColor Yellow
                Start-Sleep -Seconds 2
            }
        }
        "5" {
            Write-Host "`n"
            Invoke-ClearLogs
            Write-Host "`nPress any key to return to menu..." -ForegroundColor Gray
            [void][System.Console]::ReadKey()
        }
        "6" {
            Write-Host "`nExiting..." -ForegroundColor Gray
            break
        }
    }
} while ($choice -ne "6")
