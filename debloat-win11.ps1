[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$sw = [System.Diagnostics.Stopwatch]::StartNew()

function Show-Status {
    param(
        [int]$Percent,
        [string]$Message,
        [string]$Color = "Cyan"
    )
    $elapsed = $sw.Elapsed.ToString("mm\:ss")
    Write-Progress -Activity "Windows 11 Clean & Speed Boost" -Status "$Percent% - $Message (Elapsed: $elapsed)" -PercentComplete $Percent
    Write-Host ("[{0} | {1,3}%] {2}" -f $elapsed, $Percent, $Message) -ForegroundColor $Color
}

$freeBefore = (Get-PSDrive C).Free

$targets = @(
    "Microsoft.BingNews"
    "Microsoft.BingWeather"
    "Microsoft.BingSearch"
    "Microsoft.GetHelp"
    "Microsoft.Getstarted"
    "Microsoft.MicrosoftOfficeHub"
    "Microsoft.MicrosoftSolitaireCollection"
    "Microsoft.OutlookForWindows"
    "Microsoft.People"
    "Microsoft.PowerAutomateDesktop"
    "Microsoft.Todos"
    "Microsoft.WindowsFeedbackHub"
    "Microsoft.WindowsMaps"
    "Microsoft.XboxApp"
    "Microsoft.XboxGameOverlay"
    "Microsoft.XboxGamingOverlay"
    "Microsoft.XboxIdentityProvider"
    "Microsoft.XboxSpeechToTextOverlay"
    "Microsoft.GamingApp"
    "Microsoft.YourPhone"
    "Microsoft.ZuneMusic"
    "Microsoft.ZuneVideo"
    "Clipchamp.Clipchamp"
    "MicrosoftTeams"
    "MSTeams"
    "Microsoft.549981C3F5F10"
    "Microsoft.Copilot"
    "Microsoft.Windows.DevHome"
)

Show-Status -Percent 5 -Message "กำลังสแกนหาแอพขยะที่ติดตั้งในเครื่อง (Installed Apps)..." -Color Yellow
$installed = @(Get-AppxPackage -AllUsers | Where-Object { ($targets -contains $_.Name) -or ($_.Name -like "*Copilot*") })
$totalInstalled = $installed.Count
Show-Status -Percent 8 -Message "พบแอพขยะที่ติดตั้งอยู่ทั้งหมด $totalInstalled รายการ" -Color Green

if ($totalInstalled -gt 0) {
    $i = 0
    foreach ($p in $installed) {
        $i++
        $pct = 8 + [int](($i / $totalInstalled) * 14)
        Show-Status -Percent $pct -Message "กำลังลบ ($i/$totalInstalled): $($p.Name)" -Color White
        Remove-AppxPackage -Package $p.PackageFullName -AllUsers -ErrorAction SilentlyContinue
    }
} else {
    Show-Status -Percent 22 -Message "ไม่พบแอพขยะในส่วน Installed Apps" -Color DarkGray
}

Show-Status -Percent 25 -Message "กำลังสแกนหาแอพที่ฝังไว้สำหรับ User ใหม่ (Provisioned Apps)..." -Color Yellow
$prov = @(Get-AppxProvisionedPackage -Online | Where-Object { ($targets -contains $_.DisplayName) -or ($_.DisplayName -like "*Copilot*") })
$totalProv = $prov.Count
Show-Status -Percent 28 -Message "พบ Provisioned Apps ทั้งหมด $totalProv รายการ" -Color Green

if ($totalProv -gt 0) {
    $i = 0
    foreach ($p in $prov) {
        $i++
        $pct = 28 + [int](($i / $totalProv) * 12)
        Show-Status -Percent $pct -Message "กำลังลบ Provisioned ($i/$totalProv): $($p.DisplayName)" -Color White
        Remove-AppxProvisionedPackage -Online -PackageName $p.PackageName -ErrorAction SilentlyContinue | Out-Null
    }
} else {
    Show-Status -Percent 40 -Message "ไม่พบแอพขยะในส่วน Provisioned Apps" -Color DarkGray
}

Show-Status -Percent 43 -Message "กำลังสแกนหาเศษไฟล์/แคชของแอพขยะที่ตกค้างใน AppData\Local\Packages..." -Color Yellow
$packagesDir = "$env:LOCALAPPDATA\Packages"
$stillInstalledNames = @(Get-AppxPackage | Select-Object -ExpandProperty Name)
$leftoverDirs = @()
if (Test-Path $packagesDir) {
    $leftoverDirs = @(Get-ChildItem -Path $packagesDir -Directory -ErrorAction SilentlyContinue | Where-Object {
        $dirName = $_.Name
        $matched = $false
        foreach ($t in $targets) {
            if (($dirName -like "$t`_*") -and ($stillInstalledNames -notcontains $t)) {
                $matched = $true
                break
            }
        }
        if (-not $matched -and ($dirName -like "*Copilot*") -and -not ($stillInstalledNames | Where-Object { $_ -like "*Copilot*" })) {
            $matched = $true
        }
        $matched
    })
}
if ($leftoverDirs.Count -gt 0) {
    $i = 0
    foreach ($d in $leftoverDirs) {
        $i++
        $pct = 45 + [int](($i / $leftoverDirs.Count) * 5)
        Show-Status -Percent $pct -Message "กำลังลบเศษแคชตกค้าง ($i/$($leftoverDirs.Count)): $($d.Name)" -Color White
        Remove-Item -Path $d.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
} else {
    Show-Status -Percent 50 -Message "ไม่พบเศษแคชของแอพขยะตกค้างใน Packages" -Color DarkGray
}

Show-Status -Percent 52 -Message "กำลังปิดและถอนการติดตั้ง OneDrive..." -Color Yellow
Stop-Process -Name "OneDrive" -Force -ErrorAction SilentlyContinue
$oneDrive32 = "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
$oneDrive64 = "$env:SystemRoot\System32\OneDriveSetup.exe"
if (Test-Path $oneDrive32) {
    Show-Status -Percent 54 -Message "กำลังถอนการติดตั้ง OneDrive (32-bit)..." -Color White
    Start-Process $oneDrive32 "/uninstall" -Wait -ErrorAction SilentlyContinue
}
if (Test-Path $oneDrive64) {
    Show-Status -Percent 56 -Message "กำลังถอนการติดตั้ง OneDrive (64-bit)..." -Color White
    Start-Process $oneDrive64 "/uninstall" -Wait -ErrorAction SilentlyContinue
}

Show-Status -Percent 58 -Message "กำลังปิด Microsoft Edge เบื้องหลัง และพยายามถอนการติดตั้ง (ไม่แตะ WebView2)..." -Color Yellow
Stop-Process -Name "msedge" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "MicrosoftEdgeUpdate" -Force -ErrorAction SilentlyContinue
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v StartupBoostEnabled /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v BackgroundModeEnabled /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v HubsSidebarEnabled /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /v DoNotUpdateToEdgeWithChromium /t REG_DWORD /d 1 /f | Out-Null

foreach ($svc in @("edgeupdate", "edgeupdatem")) {
    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
    }
}

$edgeInstaller = Get-ChildItem -Path "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\*\Installer\setup.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($edgeInstaller) {
    Show-Status -Percent 62 -Message "กำลังรันตัวถอนการติดตั้ง Microsoft Edge..." -Color White
    Start-Process -FilePath $edgeInstaller.FullName -ArgumentList "--uninstall --system-level --verbose-logging --force-uninstall" -Wait -ErrorAction SilentlyContinue
}
Remove-Item "$env:PUBLIC\Desktop\Microsoft Edge.lnk" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:USERPROFILE\Desktop\Microsoft Edge.lnk" -Force -ErrorAction SilentlyContinue

Show-Status -Percent 66 -Message "กำลังปิด Telemetry, Copilot, Widgets, Bing Search และโฆษณา..." -Color Yellow
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v DisableWindowsConsumerFeatures /t REG_DWORD /d 1 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v AllowNewsAndInterests /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v DisableFileSyncNGSC /t REG_DWORD /d 1 /f | Out-Null
reg.exe add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f | Out-Null

Show-Status -Percent 72 -Message "กำลังปรับ Speed Boost: ปิดแอนิเมชันหน้าต่างและเอฟเฟกต์โปร่งใส (ยังคงตัวหนังสือคมชัดและรูปตัวอย่าง)..." -Color Yellow
reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 3 /f | Out-Null
reg.exe add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d "0" /f | Out-Null
reg.exe add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d "2" /f | Out-Null
reg.exe add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d "50" /f | Out-Null
reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v IconsOnly /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 0 /f | Out-Null

Show-Status -Percent 76 -Message "กำลังปิด Game DVR (อัดหน้าจอเบื้องหลัง) และลด Startup Delay..." -Color Yellow
reg.exe add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v StartupDelayInMSec /t REG_DWORD /d 0 /f | Out-Null
reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f | Out-Null

Show-Status -Percent 80 -Message "กำลังปิด Hibernation (ลบไฟล์ hiberfil.sys คืนพื้นที่ดิสก์) และเปิด High Performance..." -Color Yellow
powercfg.exe /hibernate off 2>$null | Out-Null
powercfg.exe /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>$null | Out-Null

$tempPaths = @(
    @{ Name = "User Temp"; Path = "$env:TEMP" }
    @{ Name = "Windows Temp"; Path = "$env:SystemRoot\Temp" }
    @{ Name = "Windows Update Cache"; Path = "$env:SystemRoot\SoftwareDistribution\Download" }
    @{ Name = "App Crash Dumps"; Path = "$env:LOCALAPPDATA\CrashDumps" }
)

$tIdx = 0
foreach ($item in $tempPaths) {
    $tIdx++
    $pct = 81 + ($tIdx * 2)
    if (Test-Path $item.Path) {
        Show-Status -Percent $pct -Message "กำลังลบไฟล์ขยะ: $($item.Name) ($($item.Path))..." -Color White
        Get-ChildItem -Path $item.Path -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Show-Status -Percent 90 -Message "กำลังล้าง Delivery Optimization Cache..." -Color Yellow
Delete-DeliveryOptimizationCache -Force -ErrorAction SilentlyContinue | Out-Null

Show-Status -Percent 92 -Message "กำลังล้างไฟล์ Windows Update เก่าที่ตกค้างด้วย DISM (อาจใช้เวลา 1-3 นาที)..." -Color Yellow
dism.exe /Online /Cleanup-Image /StartComponentCleanup /Quiet | Out-Null

$freeAfter = (Get-PSDrive C).Free
$freedMB = [math]::Max(0, [math]::Round(($freeAfter - $freeBefore) / 1MB, 2))

Show-Status -Percent 97 -Message "กำลังรีสตาร์ท Explorer เพื่ออัปเดตการแสดงผล..." -Color Yellow
Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue

$sw.Stop()
$totalTime = $sw.Elapsed.ToString("mm\:ss")
Write-Progress -Activity "Windows 11 Clean & Speed Boost" -Completed
Write-Host ""
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  [100%] เสร็จสมบูรณ์! ใช้เวลาทั้งหมด: $totalTime" -ForegroundColor Green
Write-Host "  พื้นที่ที่ได้คืนทั้งหมดบนไดรฟ์ C: $freedMB MB" -ForegroundColor Green
Write-Host "  กรุณา Restart เครื่อง 1 รอบเพื่อให้การตั้งค่ามีผลครบถ้วน" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
