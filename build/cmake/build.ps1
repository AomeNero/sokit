# Sokit CMake Build Script (Windows PowerShell)
# Usage:
#   .\build.ps1              # Release + static Qt (default)
#   .\build.ps1 -Debug       # Debug + static Qt
#   .\build.ps1 -Dynamic     # Release + dynamic Qt
#   .\build.ps1 -Debug -Dynamic

param(
    [switch]$Debug,
    [switch]$Dynamic
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# --- Qt5 Path ---
if ($Dynamic) {
    $Qt5Path = "D:/Qt/5.14.2/5.14.2/msvc2017_64"
    $StaticCRT = ""
} else {
    $Qt5Path = "D:/Qt/5.14.2_static"
    $StaticCRT = "-DSTATIC_CRT=ON"
}

# --- Build Config ---
$BuildDir = Join-Path $ScriptDir "build"
$Config = if ($Debug) { "Debug" } else { "Release" }

Write-Host "=== Sokit CMake Build ===" -ForegroundColor Cyan
Write-Host "  Qt5 Path : $Qt5Path"
Write-Host "  Build Dir: $BuildDir"
Write-Host "  Config   : $Config"
Write-Host ""

# --- Configure ---
Write-Host "[1/2] Configuring..." -ForegroundColor Yellow
cmake -B $BuildDir -S $ScriptDir `
    -G "Visual Studio 17 2022" -A x64 `
    -DCMAKE_PREFIX_PATH="$Qt5Path" `
    $StaticCRT

if ($LASTEXITCODE -ne 0) { throw "CMake configure failed" }

# --- Build ---
Write-Host "[2/2] Building..." -ForegroundColor Yellow
cmake --build $BuildDir --config $Config

if ($LASTEXITCODE -ne 0) { throw "Build failed" }

# --- Result ---
$ExePath = Join-Path $BuildDir $Config "sokit.exe"
if (Test-Path $ExePath) {
    Write-Host ""
    Write-Host "=== Build Successful ===" -ForegroundColor Green
    Write-Host "  $ExePath"
} else {
    Write-Host ""
    Write-Host "=== Build output not found ===" -ForegroundColor Red
}
