<#
.SYNOPSIS
  Reverts user-level and admin-level tweaks applied by the MSI GP60 2PE optimizer scripts.
.DESCRIPTION
  Run normally to revert user-level tweaks, or Run as Administrator to revert both user and system tweaks.
#>

$ErrorActionPreference = 'Continue'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

Write-Host "Reverting user-level tweaks..." -ForegroundColor Yellow

# Restore Transparency & Visual Effects
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'EnableTransparency' -Type DWord -Value 1
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Name 'VisualFXSetting' -ErrorAction SilentlyContinue
Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name 'UserPreferencesMask' -Type Binary -Value ([byte[]](0x9E,0x1E,0x07,0x80,0x12,0x00,0x00,0x00))
Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop\WindowMetrics' -Name 'MinAnimate' -Type String -Value '1'
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'TaskbarAnimations' -Type DWord -Value 1
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'ListviewAlphaSelect' -Type DWord -Value 1
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'ListviewShadow' -Type DWord -Value 1
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\DWM' -Name 'EnableAeroPeek' -Type DWord -Value 1

# Remove browser DirectX GPU preference overrides
$gpuPrefPath = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
@(
  "$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Mozilla Firefox\firefox.exe"
) | ForEach-Object {
    Remove-ItemProperty -Path $gpuPrefPath -Name $_ -ErrorAction SilentlyContinue
}
Write-Host "[OK] Reverted user-level settings." -ForegroundColor Green

if ($isAdmin) {
    Write-Host "`nReverting system-level (Admin) tweaks..." -ForegroundColor Yellow
    powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e

    foreach ($svc in @("DiagTrack", "SysMain", "Spooler", "WSearch")) {
        Set-Service -Name $svc -StartupType Automatic -ErrorAction SilentlyContinue
        Start-Service -Name $svc -ErrorAction SilentlyContinue
    }

    $mmPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    Remove-ItemProperty -Path $mmPath -Name 'FeatureSettingsOverride' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $mmPath -Name 'FeatureSettingsOverrideMask' -ErrorAction SilentlyContinue

    Unregister-ScheduledTask -TaskName "GP60_ThrottleStop_AutoStart" -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "[OK] Reverted system-level settings." -ForegroundColor Green
} else {
    Write-Host "`n[INFO] Run this script as Administrator to also revert services, power plan, and scheduled tasks." -ForegroundColor Cyan
}

Read-Host "Press Enter to close"
