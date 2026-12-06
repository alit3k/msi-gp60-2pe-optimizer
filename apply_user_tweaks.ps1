<#
.SYNOPSIS
  MSI GP60 2PE Leopard - User-Level Windows & Optimus GPU Optimizer (No Admin Required)
.DESCRIPTION
  Applies reversible, non-destructive user-level tweaks:
  - Disables Windows Transparency and heavy desktop animations (keeps ClearType fonts & thumbnails)
  - Enables Windows Game Mode and ensures GameDVR / AppCapture stays off
  - Routes detected web browsers to Power Saving GPU (Intel HD 4600) so the GeForce 840M stays cool in P8
  Run revert_all_tweaks.ps1 to undo changes.
#>

$ErrorActionPreference = 'Stop'

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  MSI GP60 2PE - User-Level Optimizer (No Admin Required)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Disable Windows Transparency
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'EnableTransparency' -Type DWord -Value 0
Write-Host "[OK] Disabled Windows Transparency" -ForegroundColor Green

# 2. Optimize Visual Effects (keep crisp fonts, thumbnails, and full-window drag)
New-Item -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Name 'VisualFXSetting' -Type DWord -Value 3
Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name 'UserPreferencesMask' -Type Binary -Value ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00))
Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name 'FontSmoothing' -Type String -Value '2'
Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name 'DragFullWindows' -Type String -Value '1'
Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop\WindowMetrics' -Name 'MinAnimate' -Type String -Value '0'
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'TaskbarAnimations' -Type DWord -Value 0
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'ListviewAlphaSelect' -Type DWord -Value 0
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'ListviewShadow' -Type DWord -Value 0
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'IconsOnly' -Type DWord -Value 0
New-Item -Path 'HKCU:\Software\Microsoft\Windows\DWM' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\DWM' -Name 'EnableAeroPeek' -Type DWord -Value 0
Write-Host "[OK] Applied lightweight Visual Effects (ClearType fonts & thumbnails preserved)" -ForegroundColor Green

# 3. Enable Game Mode & disable GameDVR capture
New-Item -Path 'HKCU:\Software\Microsoft\GameBar' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\GameBar' -Name 'AutoGameModeEnabled' -Type DWord -Value 1
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\GameBar' -Name 'AllowAutoGameMode' -Type DWord -Value 1
New-Item -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Name 'AppCaptureEnabled' -Type DWord -Value 0
New-Item -Path 'HKCU:\System\GameConfigStore' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\System\GameConfigStore' -Name 'GameDVR_Enabled' -Type DWord -Value 0
Write-Host "[OK] Enabled Windows Game Mode and disabled GameDVR" -ForegroundColor Green

# 4. Route common browsers to Intel HD 4600 (Power Saving) so NVIDIA 840M stays idle
$gpuPrefPath = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
New-Item -Path $gpuPrefPath -Force | Out-Null
$igpuCandidates = @(
  "$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Mozilla Firefox\firefox.exe"
)
foreach ($app in $igpuCandidates) {
  if (Test-Path $app) {
    Set-ItemProperty -Path $gpuPrefPath -Name $app -Type String -Value 'GpuPreference=1;'
    Write-Host "[OK] Assigned Power Saving GPU (Intel HD 4600): $app" -ForegroundColor Green
  }
}

Write-Host "`nDone! Sign out/in or restart Explorer if any visual animations stay cached." -ForegroundColor Green
Read-Host "Press Enter to close"
