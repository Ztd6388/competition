# Competition Environment Check (Windows)
# Usage: powershell -ExecutionPolicy Bypass -File scripts/env-check.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Competition Workspace Environment Check" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allOk = $true

# Python
Write-Host "[Check] Python ... " -NoNewline
$pyVer = python --version 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK ($pyVer)" -ForegroundColor Green
} else {
    Write-Host "NOT FOUND" -ForegroundColor Red
    $allOk = $false
}

# MATLAB
Write-Host "[Check] MATLAB ... " -NoNewline
$matlabPath = Get-Command matlab -ErrorAction SilentlyContinue
if ($matlabPath) {
    Write-Host "OK ($($matlabPath.Source))" -ForegroundColor Green
} else {
    Write-Host "NOT FOUND" -ForegroundColor Yellow
    Write-Host "        MATLAB not in PATH, checking D:\Program Files\MATLAB..." -ForegroundColor Gray
    if (Test-Path "D:\Program Files\MATLAB\R2025b\bin\matlab.exe") {
        Write-Host "        Found at D:\Program Files\MATLAB\R2025b" -ForegroundColor Green
    }
}

# MATLAB Engine (requires Python 3.10-3.12)
Write-Host "[Check] matlabengine (py -3.10) ... " -NoNewline
py -3.10 -c "import matlab.engine" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK (Python 3.10)" -ForegroundColor Green
} else {
    Write-Host "NOT INSTALLED" -ForegroundColor Yellow
    Write-Host "        Install: py -3.10 -m pip install <MATLAB>\extern\engines\python" -ForegroundColor Gray
}

# Keil5 MDK
Write-Host "[Check] Keil5 MDK (D:\keil5MDK) ... " -NoNewline
if (Test-Path "D:\keil5MDK\UV4\UV4.exe") {
    Write-Host "OK" -ForegroundColor Green
} elseif (Test-Path "D:\keil5MDK") {
    Write-Host "DIR EXISTS (UV4.exe not found)" -ForegroundColor Yellow
} else {
    Write-Host "NOT FOUND" -ForegroundColor Red
    $allOk = $false
}

# STM32CubeIDE
Write-Host "[Check] STM32CubeIDE ... " -NoNewline
$cubeIde = Get-ChildItem "C:\ST\STM32CubeIDE*" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($cubeIde) {
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "NOT FOUND (optional, for HAL learning)" -ForegroundColor Gray
}

# Node.js
Write-Host "[Check] Node.js ... " -NoNewline
$nodeVer = node --version 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK ($nodeVer)" -ForegroundColor Green
} else {
    Write-Host "NOT FOUND" -ForegroundColor Red
    $allOk = $false
}

# Git
Write-Host "[Check] Git ... " -NoNewline
$gitVer = git --version 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK ($gitVer)" -ForegroundColor Green
} else {
    Write-Host "NOT FOUND" -ForegroundColor Red
    $allOk = $false
}

# Obsidian Local REST API
Write-Host "[Check] Obsidian REST API (port 27123) ... " -NoNewline
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:27123" -TimeoutSec 3 -ErrorAction Stop
    Write-Host "OK" -ForegroundColor Green
} catch {
    Write-Host "NOT RUNNING" -ForegroundColor Yellow
    Write-Host "        Start Obsidian and enable Local REST API plugin" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
if ($allOk) {
    Write-Host "  Core environment ready" -ForegroundColor Green
} else {
    Write-Host "  Some tools missing, see above" -ForegroundColor Yellow
}
Write-Host "========================================" -ForegroundColor Cyan
