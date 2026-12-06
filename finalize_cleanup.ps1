<#
.SYNOPSIS
  MSI GP60 2PE - Optional Cleanup & ThrottleStop Auto-Start Setup (Admin)
.DESCRIPTION
  1. Optional: Uninstalls NVIDIA App & NVIDIA FrameView SDK (keeps Graphics Driver + PhysX)
  2. Removes duplicate unused High Performance power plans
  3. Optional: Registers a Windows logon Task Scheduler entry for ThrottleStop (in .\tools\ThrottleStop\)
#>

#Requires -RunAsAdministrator
$ErrorActionPreference = 'Continue'

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  MSI GP60 2PE - Final Cleanup & ThrottleStop Auto-Start" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Optional: Uninstall NVIDIA App & FrameView SDK (keeps core driver + PhysX)
Write-Host "[1/3] Optional NVIDIA telemetry/app trim..." -ForegroundColor Yellow
$nvi2 = "$env:ProgramFiles\NVIDIA Corporation\Installer2\InstallerCore\NVI2.DLL"
$rundll = "$env:SystemRoot\SysWOW64\RunDll32.EXE"
if (Test-Path $nvi2) {
    $ansNv = Read-Host "  Uninstall NVIDIA App & FrameView SDK while keeping NVIDIA Graphics Driver + PhysX? [y/N]"
    if ($ansNv -match '^[Yy]') {
        foreach ($pkg in @("Display.NvApp", "FrameViewSdk")) {
            Write-Host "  Removing NVIDIA package: $pkg ..." -ForegroundColor Cyan
            Start-Process -FilePath $rundll -ArgumentList "`"$nvi2`",UninstallPackage $pkg -silent" -Wait
        }
        Write-Host "  [OK] NVIDIA App & FrameView SDK removal finished." -ForegroundColor Green
    } else {
        Write-Host "  [SKIP] Kept installed NVIDIA components." -ForegroundColor Gray
    }
} else {
    Write-Host "  [INFO] NVIDIA NVI2 installer core not found; skipping." -ForegroundColor Gray
}

# 2. Remove duplicate unused High performance power plans
Write-Host "`n[2/3] Cleaning duplicate unused High performance power plans..." -ForegroundColor Yellow
$lines = powercfg /list
$removedCount = 0
foreach ($line in $lines) {
    if ($line -match "([0-9a-fA-F\-]{36})\s+\(High performance\)\s*$" -and $line -notmatch "\*") {
        $dupGuid = $Matches[1]
        powercfg /delete $dupGuid | Out-Null
        Write-Host "  [OK] Deleted duplicate unused plan: $dupGuid" -ForegroundColor Green
        $removedCount++
    }
}
if ($removedCount -eq 0) {
    Write-Host "  [INFO] No duplicate unused High performance plans found." -ForegroundColor Gray
}

# 3. Register Windows logon Task Scheduler entry for ThrottleStop
Write-Host "`n[3/3] ThrottleStop auto-start task setup..." -ForegroundColor Yellow
$defaultTsDir = Join-Path $PSScriptRoot "tools\ThrottleStop"
$defaultTsExe = Join-Path $defaultTsDir "ThrottleStop.exe"
$tsExe = $defaultTsExe
if (-not (Test-Path $tsExe)) {
    Write-Host "  ThrottleStop.exe was not found at: $defaultTsExe" -ForegroundColor DarkYellow
    $customPath = Read-Host "  Enter full path to ThrottleStop.exe (or press Enter to skip)"
    if ($customPath -and (Test-Path $customPath)) {
        $tsExe = $customPath
    } else {
        $tsExe = $null
    }
}

if ($tsExe) {
    $tsDir = Split-Path -Parent $tsExe
    $taskName = "GP60_ThrottleStop_AutoStart"
    $action = New-ScheduledTaskAction -Execute $tsExe -WorkingDirectory $tsDir
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
    $trigger.Delay = "PT10S"
    $principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Seconds 0) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
    Write-Host "  [OK] Registered logon task: $taskName (starts 10s after sign-in as Admin)." -ForegroundColor Green
} else {
    Write-Host "  [SKIP] Skipped ThrottleStop task registration." -ForegroundColor Gray
}

Write-Host "`nDone!" -ForegroundColor Green
Read-Host "Press Enter to close"
