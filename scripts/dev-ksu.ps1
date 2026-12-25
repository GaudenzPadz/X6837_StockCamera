param(
    [string]$ZipPath = "Stock_Rom_Files/_tools/releases/test/X6837_StockCamera_KSU_AOSP_Test_v1.0.8.zip",
    [string]$ModuleId = "x6837_stock_camera_ksu_aosp_test",
    [string]$KsuBin = "/data/adb/ksu/bin/ksud",
    [switch]$NoReboot,
    [switch]$DisableModule,
    [switch]$UninstallModule
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot

function Invoke-AdbText {
    param([Parameter(Mandatory = $true)][string[]]$ArgumentList)
    $result = & adb @ArgumentList 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "adb $($ArgumentList -join ' ') failed:`n$($result -join "`n")"
    }
    return ($result -join "`n").Trim()
}

if ($DisableModule -and $UninstallModule) {
    throw "Choose either -DisableModule or -UninstallModule."
}

Invoke-AdbText -ArgumentList @("wait-for-device") | Out-Null
$rootCheck = Invoke-AdbText -ArgumentList @("shell", "su -c id")
if ($rootCheck -notmatch "uid=0\(root\)") {
    throw "ADB is connected, but 'su' did not return a root shell."
}

if ($DisableModule -or $UninstallModule) {
    $operation = if ($DisableModule) { "disable" } else { "uninstall" }
    $command = "'$KsuBin' module $operation '$ModuleId'"
    Invoke-AdbText -ArgumentList @("shell", ('su -c "{0}"' -f $command)) | Write-Host
    Write-Host "Recovery action complete: module $operation requested. Reboot to apply it."
    exit 0
}

$resolvedZipPath = if ([IO.Path]::IsPathRooted($ZipPath)) { $ZipPath } else { Join-Path $repoRoot $ZipPath }
if (-not (Test-Path -LiteralPath $resolvedZipPath -PathType Leaf)) {
    throw "Module ZIP not found: $resolvedZipPath"
}

$zipFullPath = (Resolve-Path -LiteralPath $resolvedZipPath).Path
$moduleProp = & tar -xOf $zipFullPath module.prop 2>$null
$idPattern = '(?m)^id=' + [regex]::Escape($ModuleId) + '$'
if ($LASTEXITCODE -ne 0 -or -not ($moduleProp -match $idPattern)) {
    throw "ZIP module.prop is missing or module ID does not match '$ModuleId'."
}
$versionPattern = '(?m)^version=([0-9.]+)$'
if (-not ($moduleProp -match $versionPattern)) {
    throw "ZIP module.prop does not contain a version."
}
$version = $Matches[1]

$remoteZip = "/data/local/tmp/stockcam-module-dev.zip"
Invoke-AdbText -ArgumentList @("push", $zipFullPath, $remoteZip) | Write-Host
$installCommand = "'$KsuBin' module install '$remoteZip'; result=`$?; rm -f '$remoteZip'; exit `$result"
Invoke-AdbText -ArgumentList @("shell", ('su -c "{0}"' -f $installCommand)) | Write-Host
Write-Host "KernelSU accepted module version $version."

if ($NoReboot) {
    Write-Host "NoReboot set; reboot manually when ready."
    exit 0
}

Invoke-AdbText -ArgumentList @("reboot") | Out-Null
Write-Host "Waiting for the phone to return..."
Invoke-AdbText -ArgumentList @("wait-for-device") | Out-Null

$booted = $false
for ($attempt = 0; $attempt -lt 90; $attempt++) {
    try {
        if ((Invoke-AdbText -ArgumentList @("shell", "getprop sys.boot_completed")) -eq "1") {
            $booted = $true
            break
        }
    } catch {
        # ADB can reconnect before Android has finished booting.
    }
    Start-Sleep -Seconds 2
}
if (-not $booted) {
    throw "Timed out waiting for Android boot completion. Recovery: run .\scripts\dev-ksu.ps1 -DisableModule."
}

$installed = Invoke-AdbText -ArgumentList @("shell", ('su -c "cat /data/adb/modules/{0}/module.prop"' -f $ModuleId))
$installedVersionPattern = '(?m)^version=' + [regex]::Escape($version) + '$'
if (-not ($installed -match $installedVersionPattern)) {
    throw "Device module version did not become $version. Installed module.prop:`n$installed"
}

Invoke-AdbText -ArgumentList @("shell", "monkey -p com.transsion.camera 1") | Out-Null
Start-Sleep -Seconds 4
Invoke-AdbText -ArgumentList @("shell", "uiautomator dump /data/local/tmp/stockcam-ui.xml") | Write-Host
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logDir = Join-Path $repoRoot "Stock_Rom_Files\_tools\diagnostics\dev-loop\$timestamp"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
Invoke-AdbText -ArgumentList @("pull", "/data/local/tmp/stockcam-ui.xml", (Join-Path $logDir "camera-ui.xml")) | Write-Host
Invoke-AdbText -ArgumentList @("logcat", "-d") | Set-Content -LiteralPath (Join-Path $logDir "logcat.txt") -Encoding utf8
Write-Host "Module $version installed and camera UI captured in $logDir."
Write-Host "Recovery: .\scripts\dev-ksu.ps1 -DisableModule  (or -UninstallModule)"
