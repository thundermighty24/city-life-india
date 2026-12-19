[CmdletBinding()]
param(
    [string]$UnrealRoot = $env:UE_ROOT,
    [string]$RunnerRoot = (Join-Path $env:USERPROFILE "city-life-india-ue-runner")
)

$ErrorActionPreference = "Stop"
$RepositoryUrl = "https://github.com/thundermighty24/city-life-india"
$RunnerConfig = Join-Path $RunnerRoot ".runner"
$RootRecord = Join-Path $RunnerRoot "UE_ROOT.txt"

if (-not (Test-Path $RunnerRoot)) {
    New-Item -ItemType Directory -Force -Path $RunnerRoot | Out-Null
}

if ([string]::IsNullOrWhiteSpace($UnrealRoot) -and (Test-Path $RootRecord)) {
    $UnrealRoot = (Get-Content $RootRecord -Raw).Trim()
}
if ([string]::IsNullOrWhiteSpace($UnrealRoot)) {
    throw "Pass -UnrealRoot with the installed Unreal Engine 5.9 folder."
}
$UnrealRoot = (Resolve-Path $UnrealRoot).Path

$VersionFile = Join-Path $UnrealRoot "Engine/Build/Build.version"
$RunUAT = Join-Path $UnrealRoot "Engine/Build/BatchFiles/RunUAT.bat"
if (-not (Test-Path $VersionFile)) { throw "Unreal Build.version not found: $VersionFile" }
if (-not (Test-Path $RunUAT)) { throw "RunUAT.bat not found: $RunUAT" }

$Version = Get-Content $VersionFile -Raw | ConvertFrom-Json
if ($Version.MajorVersion -ne 5 -or $Version.MinorVersion -ne 9) {
    throw "City Life India requires Unreal Engine 5.9; this folder reports $($Version.MajorVersion).$($Version.MinorVersion)."
}

Set-Content -Path $RootRecord -Value $UnrealRoot -NoNewline
$env:UE_ROOT = $UnrealRoot
Write-Host "Verified Unreal Engine 5.9 at $UnrealRoot"

if (-not (Test-Path $RunnerConfig)) {
    Write-Host "A one-time GitHub runner registration token is required."
    Write-Host "Open: https://github.com/thundermighty24/city-life-india/settings/actions/runners/new?arch=x64&os=win"
    $SecureToken = Read-Host "Paste the temporary runner registration token" -AsSecureString
    $TokenPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureToken)
    try {
        $RunnerToken = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($TokenPointer)

        $Release = Invoke-RestMethod -Uri "https://api.github.com/repos/actions/runner/releases/latest" -Headers @{
            "Accept" = "application/vnd.github+json"
            "User-Agent" = "CityLifeIndiaRunnerSetup"
        }
        $RunnerAsset = $Release.assets | Where-Object { $_.name -match "^actions-runner-win-x64-.*\.zip$" } | Select-Object -First 1
        if (-not $RunnerAsset) { throw "Could not find the Windows x64 GitHub Actions runner package in the latest release." }

        $RunnerZip = Join-Path $env:TEMP $RunnerAsset.name
        Invoke-WebRequest -Uri $RunnerAsset.browser_download_url -OutFile $RunnerZip
        Expand-Archive -Path $RunnerZip -DestinationPath $RunnerRoot -Force
        Remove-Item $RunnerZip -Force

        Push-Location $RunnerRoot
        try {
            $ConfigArgs = @(
                "--unattended",
                "--url", $RepositoryUrl,
                "--token", $RunnerToken,
                "--name", "$env:COMPUTERNAME-CityLifeIndia-UE59",
                "--labels", "unreal-engine",
                "--work", "_work",
                "--replace"
            )
            & (Join-Path $RunnerRoot "config.cmd") @ConfigArgs
            if ($LASTEXITCODE -ne 0) { throw "GitHub runner registration failed with exit code $LASTEXITCODE." }
        }
        finally {
            Pop-Location
        }
    }
    finally {
        if ($TokenPointer -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($TokenPointer)
        }
        Remove-Variable RunnerToken -ErrorAction SilentlyContinue
        Remove-Variable SecureToken -ErrorAction SilentlyContinue
    }
}
else {
    Write-Host "Existing GitHub runner registration found. Reusing it."
}

Write-Host ""
Write-Host "Starting the City Life India Windows build runner."
Write-Host "Keep this PowerShell window open while GitHub Actions builds the game."
Write-Host "Press Ctrl+C only after the package job has finished."
Push-Location $RunnerRoot
try {
    & (Join-Path $RunnerRoot "run.cmd")
    if ($LASTEXITCODE -ne 0) { throw "GitHub runner stopped with exit code $LASTEXITCODE." }
}
finally {
    Pop-Location
}
