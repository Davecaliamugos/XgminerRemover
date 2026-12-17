# Universal XMRig & Wsvcz Trojan Eradicator v2.0

An interactive, portable incident  response and remediation tool for Windows 10/11 designed to detect, terminate, and permanently eradicate the polymorphic **XMRig / wsvcz / u[random]** cryptojacking trojan family.

---

## Features

- **Interactive Console UI:** Clean terminal menu with ASCII banner for easy navigation.
- **Permanent Malware Deletion:** Option `[1]` completely terminates active processes, deletes rogue Windows services, purges boot persistence, and deletes all trojan binaries and folders.
- **System Audit Mode:** Read-only scanner that detects active miners, rogue services, boot persistence, and trojan DLLs without altering the system.
- **NTFS Immunization Lock:** Applies an immutable system lock file to permanently prevent the trojan from recreating its `wsvcz` installation directory.
- **Log Management:** View reports in Notepad or delete generated scan reports with a single keystroke.
- **Automated CLI Mode:** Supports headless command-line flags (`/clean`, `/audit`, `/immunize`, `/clearlogs`) for scripting or deployment across multiple machines.
- **Zero Dependencies:** Runs natively on any modern Windows system using PowerShell and Command Prompt.

---

## Menu Options

```text
 Select an option:

   [1] Scan & DELETE Trojan Malware Completely (Recommended)
   [2] Quick System Audit (Scan without deleting)
   [3] Inspect / Toggle Immunization Lock
   [4] Open Last Scan Report Log
   [5] Clear / Delete Scan Report Logs
   [6] Exit
```

---

## Technical Threat Profile

The target malware is an evasive cryptojacking trojan family with polymorphic regeneration capabilities:

| Component | Technical Details |
| :--- | :--- |
| **Miner Binary** | Monero miner disguised under random names (`u[random].exe`) in `C:\Windows\System32\wsvcz\`, consuming substantial CPU and 2+ GB of RAM for RandomX scratchpad memory. |
| **Loader DLL** | Malicious dynamic-link library placed directly in `C:\Windows\System32\u[random].dll`. |
| **Service Persistence** | Injected into Windows core `svchost.exe -k DcomLaunch` service group. |
| **Kernel Driver** | Drops `WinRing0x64.sys` to modify CPU Model-Specific Registers (MSR). |
| **Self-Cloning Mechanism** | Features an in-memory process-detach/service-stop hook. If terminated via traditional `sc stop` commands, the DLL intercepts the signal and spawns a new clone under a randomized 6-digit identifier before dying. |

---

## How Deletion & Immunization Works

```
[1] Process Scan & Kernel Kill
    └── Immediately force-kills active miner processes (taskkill /F).

[2] Service Host Neutralization & Deletion
    └── Force-kills the hosting svchost process directly without invoking 
        standard service stop signals, preventing the trojan's self-cloning hook,
        then permanently deletes the service definition.

[3] Svchost DcomLaunch Table Sanitization
    └── Purges unauthorized service entries from registry and restores Microsoft defaults.

[4] Binary & Driver Deletion
    └── Takes ownership, removes restrictive attributes, and permanently DELETES 
        rogue DLLs and the entire wsvcz directory.

[5] NTFS Directory Immunization
    └── Creates an immutable 0-byte file (System + Hidden + ReadOnly) named 'wsvcz'.
        Under NTFS namespace rules, no folder with this name can ever be created again.

[6] Antivirus Exclusions Audit
    └── Scans Microsoft Defender configurations and strips stealth exclusions.

[7] Post-Remediation Verification
    └── Performs an audit across memory, services, and disk to verify clean status.
```

---

## Usage

### Interactive Mode:
1. Right-click **`Universal-Miner-Remover.bat`** and select **"Run as administrator"**.
2. Select option **`[1]`** to scan, force-kill, and **completely DELETE** the trojan malware and immunize the system.

### Command-Line / Scripting Mode:
You can also run commands directly from an elevated Command Prompt or script:

```cmd
:: Run full eradication and deletion directly
Universal-Miner-Remover.bat /clean

:: Run read-only audit
Universal-Miner-Remover.bat /audit

:: Install or toggle immunization lock
Universal-Miner-Remover.bat /immunize

:: Delete generated scan logs
Universal-Miner-Remover.bat /clearlogs
```

---

## Requirements

- **Operating System:** Windows 10 or Windows 11 (64-bit)
- **Privileges:** Administrator privileges (automatic UAC elevation prompt included)
- **Dependencies:** None (uses built-in Windows native components)

---

## Disclaimer

This tool modifies Windows services, registry entries, and system directories (`System32`). Always run a read-only check (`/audit` or option `[2]`) first, and only execute remediation on systems you own or are authorized to administer.

## Contributors

- [@Davecaliamugos](https://github.com/Davecaliamugos)
- [@dmecampostudent](https://github.com/dmecampostudent)

## License

Distributed under the MIT License. Free  for incident response, malware research, and remediation.
