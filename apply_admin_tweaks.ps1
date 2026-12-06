<#
.SYNOPSIS
  MSI GP60 2PE Leopard (Haswell + GeForce 840M) - System-Level Optimizer (Admin)
.DESCRIPTION
  Applies reversible system-level performance tweaks requiring Administrator privileges.
  Does NOT delete personal files or uninstall software automatically.
  Run revert_all_tweaks.ps1 as Administrator to undo changes.
#>

#Requires -RunAsAdministrator
$ErrorActionPreference = 'Continue'

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  MSI GP60 2PE - System-Level Optimizer (Admin Script)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Power Plan: Activate High Performance tuned for cool Haswell idle + fast AC boost
Write-Host "[1/5] Configuring High Performance power plan..." -ForegroundColor Yellow
$highPerfGuid = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
$existing = powercfg /list | Select-String -Pattern $highPerfGuid
if (-not $existing) {
    powercfg /duplicatescheme $highPerfGuid | Out-Null
}
$hpMatch = (powercfg /list | Select-String -Pattern "High performance" | Select-Object -First 1).Line
if ($hpMatch -match "([0-9a-fA-F\-]{36})") {
    $activeHpGuid = $Matches[1]
    powercfg /setactive $activeHpGuid
    powercfg /setacvalueindex $activeHpGuid SUB_PROCESSOR PROCTHROTTLEMIN 5
    powercfg /setacvalueindex $activeHpGuid SUB_PROCESSOR PROCTHROTTLEMAX 100
    powercfg /setacvalueindex $activeHpGuid SUB_PROCESSOR CPMINCORES 100
    powercfg /setacvalueindex $activeHpGuid SUB_PCIEXPRESS ASPM 0
    # Unhide Processor Performance Boost Mode in Power Options UI
    powercfg /attributes SUB_PROCESSOR be337238-0d82-4146-a960-4f3749d470c7 -ATTRIB_HIDE
    powercfg /setactive $activeHpGuid
    Write-Host "  [OK] Activated High Performance plan ($activeHpGuid) with tuned AC CPU/PCIe settings." -ForegroundColor Green
} else {
    Write-Host "  [WARN] Could not locate High Performance GUID; tuning active scheme instead." -ForegroundColor DarkYellow
    powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100
    powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0
    powercfg /attributes SUB_PROCESSOR be337238-0d82-4146-a960-4f3749d470c7 -ATTRIB_HIDE
    powercfg /setactive SCHEME_CURRENT
}

# 2. Trim safe non-essential background services
Write-Host "`n[2/5] Optimizing background services..." -ForegroundColor Yellow
foreach ($svc in @("DiagTrack", "SysMain")) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s) {
        if ($s.Status -eq 'Running') { Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue }
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "  [OK] Disabled service: $svc" -ForegroundColor Green
    }
}

$spooler = Get-Service -Name "Spooler" -ErrorAction SilentlyContinue
if ($spooler) {
    if ($spooler.Status -eq 'Running') { Stop-Service -Name "Spooler" -Force -ErrorAction SilentlyContinue }
    Set-Service -Name "Spooler" -StartupType Manual -ErrorAction SilentlyContinue
    Write-Host "  [OK] Set Print Spooler (Spooler) to Manual" -ForegroundColor Green
}

$ansSearch = Read-Host "  Disable Windows Search indexing (WSearch)? Saves CPU on dual-core Haswell (pair with Everything) [y/N]"
if ($ansSearch -match '^[Yy]') {
    Stop-Service -Name "WSearch" -Force -ErrorAction SilentlyContinue
    Set-Service -Name "WSearch" -StartupType Disabled -ErrorAction SilentlyContinue
    Write-Host "  [OK] Disabled WSearch" -ForegroundColor Green
} else {
    Write-Host "  [SKIP] Kept WSearch enabled." -ForegroundColor Gray
}

# 3. Ensure Memory Compression is enabled (ideal for 8 GB to 16 GB DDR3L)
Write-Host "`n[3/5] Checking Windows Memory Compression..." -ForegroundColor Yellow
try {
    Enable-MMAgent -MemoryCompression -ErrorAction Stop
    $mm = Get-MMAgent
    Write-Host "  [OK] MemoryCompression: $($mm.MemoryCompression)" -ForegroundColor Green
} catch {
    Write-Host "  [WARN] Could not configure MMAgent: $($_.Exception.Message)" -ForegroundColor DarkYellow
}

# 4. Optional: Haswell Spectre/Meltdown Mitigation Trade-Off
Write-Host "`n[4/5] Optional advanced CPU tweak..." -ForegroundColor Yellow
Write-Host "  NOTE: Disabling Spectre/Meltdown mitigations improves Haswell syscall/IO speed by ~10-25%," -ForegroundColor DarkYellow
Write-Host "        but lowers security against speculative-execution attacks." -ForegroundColor DarkYellow
$ansSpec = Read-Host "  Disable Spectre/Meltdown mitigations (requires reboot)? [y/N]"
if ($ansSpec -match '^[Yy]') {
    $mmPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    Set-ItemProperty -Path $mmPath -Name 'FeatureSettingsOverride' -Type DWord -Value 3
    Set-ItemProperty -Path $mmPath -Name 'FeatureSettingsOverrideMask' -Type DWord -Value 3
    Write-Host "  [OK] Disabled Spectre/Meltdown mitigations (takes effect after reboot)." -ForegroundColor Green
} else {
    Write-Host "  [SKIP] Kept default CPU security mitigations." -ForegroundColor Gray
}

# 5. Quick Hardware Diagnostics (Ethernet & Windows N Media Feature Pack)
Write-Host "`n[5/5] Quick Diagnostics (Ethernet & Media Feature Pack)..." -ForegroundColor Yellow
$eth = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -match 'Ethernet|Killer|Realtek|Intel' } | Select-Object -First 1
if ($eth) {
    Write-Host "  Active NIC ($($eth.InterfaceDescription)): Speed=$($eth.LinkSpeed)" -ForegroundColor Cyan
    if ($eth.LinkSpeed -eq "100 Mbps") {
        Write-Host "  [TIP] Link is 100 Mbps on a Gigabit NIC. Check Cat5e/Cat6 cable or router port for 1 Gbps." -ForegroundColor DarkYellow
    }
}
$mfp = Get-WindowsCapability -Online -Name "Media.MediaFeaturePack*" -ErrorAction SilentlyContinue
if ($mfp) {
    Write-Host "  Media Feature Pack ($($mfp.Name)): $($mfp.State)" -ForegroundColor Cyan
}

Write-Host "`nDone! Reboot your laptop so all power and service changes take full effect." -ForegroundColor Green
Read-Host "Press Enter to close"
