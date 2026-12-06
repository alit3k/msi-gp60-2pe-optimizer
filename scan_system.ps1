<#
.SYNOPSIS
  Read-only hardware and Windows performance audit for MSI GP60 2PE Leopard (and similar Haswell + Maxwell laptops).
.DESCRIPTION
  Inspects BIOS, CPU, RAM, Intel/NVIDIA GPUs, SSD health & TRIM, power plan, key services, visual/gaming settings,
  and Ethernet link speed without making any changes.
#>

$ErrorActionPreference = 'SilentlyContinue'

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  MSI GP60 2PE - Read-Only Hardware & Windows Health Scan" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

Write-Host "`n=== SYSTEM & BIOS ===" -ForegroundColor Yellow
$cs = Get-CimInstance Win32_ComputerSystem
$os = Get-CimInstance Win32_OperatingSystem
$bios = Get-CimInstance Win32_BIOS
$bb = Get-CimInstance Win32_BaseBoard
Write-Output ("Model: {0} | Manufacturer: {1} | Board: {2}" -f $cs.Model, $cs.Manufacturer, $bb.Product)
Write-Output ("BIOS: {0} | ReleaseDate: {1}" -f $bios.SMBIOSBIOSVersion, $bios.ReleaseDate)
Write-Output ("OS: {0} | Build: {1} | DisplayVersion: {2}" -f $os.Caption, $os.BuildNumber, (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion)

Write-Host "`n=== CPU ===" -ForegroundColor Yellow
Get-CimInstance Win32_Processor | ForEach-Object {
  Write-Output ("{0} | Cores: {1} | Threads: {2} | MaxClock: {3} MHz" -f $_.Name, $_.NumberOfCores, $_.NumberOfLogicalProcessors, $_.MaxClockSpeed)
}

Write-Host "`n=== RAM ===" -ForegroundColor Yellow
$ram = Get-CimInstance Win32_PhysicalMemory
Write-Output ("Total Visible: {0} GB | Free: {1} GB | Sticks Installed: {2}" -f [math]::Round($os.TotalVisibleMemorySize/1MB,2), [math]::Round($os.FreePhysicalMemory/1MB,2), $ram.Count)
$ram | ForEach-Object {
  Write-Output ("  Stick: {0} GB | {1} MT/s | Mfr: {2} | Part: {3}" -f [math]::Round($_.Capacity/1GB,2), $_.Speed, $_.Manufacturer, $_.PartNumber.Trim())
}

Write-Host "`n=== GPUs ===" -ForegroundColor Yellow
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion, DriverDate | Format-Table -AutoSize
if (Get-Command nvidia-smi) {
  nvidia-smi --query-gpu=name,driver_version,temperature.gpu,pstate,clocks.gr,clocks.mem --format=csv
}

Write-Host "`n=== STORAGE & TRIM ===" -ForegroundColor Yellow
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, BusType, HealthStatus, @{N='GB';E={[math]::Round($_.Size/1GB,1)}} | Format-Table -AutoSize
Get-Volume | Where-Object { $_.DriveLetter } | Select-Object DriveLetter, FileSystem, @{N='FreeGB';E={[math]::Round($_.SizeRemaining/1GB,1)}}, @{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}} | Format-Table -AutoSize
fsutil behavior query DisableDeleteNotify

Write-Host "`n=== POWER PLAN, SERVICES & VISUALS ===" -ForegroundColor Yellow
powercfg /getactivescheme
Get-Service DiagTrack, SysMain, WSearch, Spooler, WinDefend | Select-Object Name, Status, StartType | Format-Table -AutoSize
$trans = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize').EnableTransparency
$gm = (Get-ItemProperty 'HKCU:\Software\Microsoft\GameBar').AutoGameModeEnabled
$gdvr = (Get-ItemProperty 'HKCU:\System\GameConfigStore').GameDVR_Enabled
$mm = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
Write-Output ("Transparency (0=Off): {0} | GameMode (1=On): {1} | GameDVR (0=Off): {2} | MitigationOverride: {3}" -f $trans, $gm, $gdvr, $mm.FeatureSettingsOverride)

Write-Host "`n=== NETWORK ===" -ForegroundColor Yellow
Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object Name, InterfaceDescription, LinkSpeed, DriverVersion | Format-Table -AutoSize

Read-Host "`nScan complete. Press Enter to close"
