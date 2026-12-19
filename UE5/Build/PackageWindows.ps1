param(
    [string]$UnrealRoot = $env:UE_ROOT,
    [string]$OutputDirectory = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($UnrealRoot)) {
    throw "Set UE_ROOT or pass -UnrealRoot with the Unreal Engine 5.9 installation directory."
}

$UnrealRoot = (Resolve-Path $UnrealRoot).Path
$VersionFile = Join-Path $UnrealRoot "Engine/Build/Build.version"
$RunUAT = Join-Path $UnrealRoot "Engine/Build/BatchFiles/RunUAT.bat"

if (-not (Test-Path $VersionFile)) {
    throw "Unreal Build.version was not found: $VersionFile"
}
if (-not (Test-Path $RunUAT)) {
    throw "Unreal Automation Tool was not found: $RunUAT"
}

$Version = Get-Content $VersionFile -Raw | ConvertFrom-Json
if ($Version.MajorVersion -ne 5 -or $Version.MinorVersion -ne 9) {
    throw "City Life India targets Unreal Engine 5.9; found $($Version.MajorVersion).$($Version.MinorVersion)."
}

$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ProjectFile = Join-Path $ProjectRoot "CityLifeIndia.uproject"
if (-not (Test-Path $ProjectFile)) {
    throw "Unreal project descriptor is missing: $ProjectFile"
}

if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $OutputDirectory = Join-Path $RepoRoot "Builds/CityLifeIndia-Win64"
}
$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force -Path (Split-Path $OutputDirectory -Parent) | Out-Null

Write-Host "Packaging City Life India for Windows x64 using Unreal Engine $($Version.MajorVersion).$($Version.MinorVersion)."
Write-Host "Project: $ProjectFile"
Write-Host "Output:  $OutputDirectory"

$BuildArguments = @(
    "BuildCookRun",
    "-project=$ProjectFile",
    "-noP4",
    "-platform=Win64",
    "-clientconfig=Development",
    "-build",
    "-cook",
    "-stage",
    "-pak",
    "-archive",
    "-archivedirectory=$OutputDirectory",
    "-utf8output"
)
& $RunUAT @BuildArguments

if ($LASTEXITCODE -ne 0) {
    throw "Unreal BuildCookRun failed with exit code $LASTEXITCODE."
}

$PackagedExe = Get-ChildItem -Path $OutputDirectory -Filter "CityLifeIndia.exe" -File -Recurse | Select-Object -First 1
if (-not $PackagedExe) {
    throw "Packaging finished without a CityLifeIndia.exe. Inspect the Unreal Automation Tool log."
}

Write-Host "Playable executable: $($PackagedExe.FullName)"
