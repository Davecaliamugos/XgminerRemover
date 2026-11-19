============================================================================
              UNIVERSAL XMRIG & WSVCZ TROJAN ERADICATOR v2.0
============================================================================

An interactive incident response and security tool designed specifically to 
detect, terminate, and permanently DELETE the polymorphic "wsvcz / u[random]"
Monero cryptojacking trojan family.

----------------------------------------------------------------------------
HOW TO USE:
----------------------------------------------------------------------------

[1] INTERACTIVE MENU:
    Right-click on:
        Universal-Miner-Remover.bat
    and select:
        "Run as administrator"

    The tool presents an interactive menu:
      [1] Scan & DELETE Trojan Malware Completely (Recommended)
      [2] Quick System Audit (Scan without deleting)
      [3] Inspect / Toggle Immunization Lock
      [4] Open Last Scan Report Log
      [5] Clear / Delete Scan Report Logs
      [6] Exit

[2] COMMAND-LINE / SCRIPTING:
    You can also run automated tasks directly:
      Universal-Miner-Remover.bat /clean      -> Run full deletion & immunization
      Universal-Miner-Remover.bat /audit      -> Run read-only scan
      Universal-Miner-Remover.bat /immunize   -> Toggle immunization lock
      Universal-Miner-Remover.bat /clearlogs  -> Delete generated scan logs

----------------------------------------------------------------------------
WHAT THE DELETION OPTION DOES:
----------------------------------------------------------------------------
1. KERNEL FORCE-KILL: Terminates active miner processes and svchost hosts 
   without triggering the trojan's self-cloning shutdown hook.
2. SERVICE PURGE: Completely DELETES rogue u[random] services.
3. REGISTRY RESTORATION: Purges the Svchost DcomLaunch boot persistence table.
4. BINARY WIPEOUT: Permanently DELETES rogue DLLs, drivers, and malware files.
5. NTFS IMMUNIZATION LOCK: Installs an immutable 0-byte file at C:\Windows\System32\wsvcz
   so Windows NTFS physically blocks any future creation of the malware folder.
6. DEFENDER EXCLUSION CLEANUP: Strips hidden antivirus exclusions.

----------------------------------------------------------------------------
FILES INCLUDED:
- Universal-Miner-Remover.bat  : Automatic launcher with admin elevation
- Universal-Miner-Remover.ps1  : Full scanner, interactive UI, and removal engine
- README.md                   : Markdown documentation for GitHub
- README.txt                  : Plain-text documentation
- .gitignore                  : Pre-configured Git ignore list
============================================================================
