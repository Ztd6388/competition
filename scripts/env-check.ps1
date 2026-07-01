# 竞赛环境自检 (Windows)
# 用法: pwsh scripts/env-check.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  竞赛工作区环境检查" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allOk = $true

function Check-Tool {
    param($Name, $CheckCmd, $OkMsg, $ErrMsg)
    Write-Host "[检查] $Name ... " -NoNewline
    $result = Invoke-Expression $CheckCmd 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "OK" -ForegroundColor Green
        if ($OkMsg) { Write-Host "       $OkMsg" -ForegroundColor Gray }
        return $true
    } else {
        Write-Host "未找到" -ForegroundColor Red
        if ($ErrMsg) { Write-Host "       $ErrMsg" -ForegroundColor Yellow }
        return $false
    }
}

# === Python ===
$pyOk = Check-Tool "Python" `
    "python --version 2>&1" `
    "Python 已安装" `
    "请安装 Python 3.10+"

# === MATLAB ===
$matlabOk = Check-Tool "MATLAB" `
    "matlab -batch version 2>&1" `
    "MATLAB 已安装" `
    "请确认 MATLAB 已添加到 PATH"

# === MATLAB Engine Python API ===
Write-Host "[检查] matlabengine ... " -NoNewline
$meResult = python -c "import matlab.engine" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "未安装" -ForegroundColor Red
    Write-Host "       运行: pip install matlabengine" -ForegroundColor Yellow
    $allOk = $false
}

# === Keil5 MDK ===
Write-Host "[检查] Keil5 MDK (D:\keil5MDK) ... " -NoNewline
if (Test-Path "D:\keil5MDK\UV4\UV4.exe") {
    Write-Host "OK" -ForegroundColor Green
} elseif (Test-Path "D:\keil5MDK") {
    Write-Host "目录存在但未找到 UV4.exe" -ForegroundColor Yellow
    Write-Host "       请确认 Keil5 安装路径" -ForegroundColor Yellow
} else {
    Write-Host "未找到" -ForegroundColor Red
    Write-Host "       预期路径: D:\keil5MDK" -ForegroundColor Yellow
    $allOk = $false
}

# === STM32CubeIDE ===
Write-Host "[检查] STM32CubeIDE ... " -NoNewline
$cubeIde = Get-Command stm32cubeide -ErrorAction SilentlyContinue
if (-not $cubeIde) {
    $cubeIde = Get-ChildItem "C:\ST\STM32CubeIDE*" -ErrorAction SilentlyContinue | Select-Object -First 1
}
if ($cubeIde) {
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "未找到" -ForegroundColor Yellow
    Write-Host "       如仅用于HAL学习，可忽略" -ForegroundColor Gray
}

# === Node.js (for MCP) ===
$nodeOk = Check-Tool "Node.js" `
    "node --version 2>&1" `
    "Node.js 已安装" `
    "请安装 Node.js (用于 npx MCP)"

# === Git ===
$gitOk = Check-Tool "Git" `
    "git --version 2>&1" `
    "Git 已安装" `
    "请安装 Git"

# === Obsidian ===
Write-Host "[检查] Obsidian Local REST API ... " -NoNewline
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:27123" -TimeoutSec 3 -ErrorAction Stop
    Write-Host "OK (端口 27123)" -ForegroundColor Green
} catch {
    Write-Host "未运行" -ForegroundColor Yellow
    Write-Host "       请启动 Obsidian 并确保 Local REST API 插件已启用" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
if ($allOk) {
    Write-Host "  核心环境就绪" -ForegroundColor Green
} else {
    Write-Host "  部分工具缺失，请根据上述提示安装" -ForegroundColor Yellow
}
Write-Host "========================================" -ForegroundColor Cyan
