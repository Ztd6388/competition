# MATLAB Engine 状态检查
# 用法: pwsh scripts/start_matlab.ps1

Write-Host "=== MATLAB Engine 状态检查 ===" -ForegroundColor Cyan

# 检查 MATLAB 安装
$matlabPath = Get-Command matlab -ErrorAction SilentlyContinue
if ($matlabPath) {
    Write-Host "[OK] MATLAB 已安装: $($matlabPath.Source)" -ForegroundColor Green
} else {
    Write-Host "[!]  未找到 MATLAB 命令行" -ForegroundColor Yellow
    Write-Host "     请确认 MATLAB 已添加到系统 PATH" -ForegroundColor Yellow
}

# 检查 Python matlabengine 包
$pythonCheck = python -c "import matlab.engine; print(matlab.engine.__file__)" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] matlabengine Python 包已安装" -ForegroundColor Green
} else {
    Write-Host "[!]  matlabengine Python 包未安装" -ForegroundColor Red
    Write-Host "     运行: pip install matlabengine" -ForegroundColor Yellow
}

# 检查 MATLAB Engine 是否可启动
Write-Host "`n检查 MATLAB Engine 连接..." -ForegroundColor Cyan
$result = python -c "
try:
    import matlab.engine
    eng = matlab.engine.connect_matlab()
    print('CONNECTED')
    eng.quit()
except:
    try:
        eng = matlab.engine.start_matlab('-nodesktop')
        print('STARTED')
        eng.quit()
    except Exception as e:
        print(f'ERROR: {e}')
" 2>&1

if ($result -match "CONNECTED") {
    Write-Host "[OK] MATLAB Engine 已有运行中会话" -ForegroundColor Green
} elseif ($result -match "STARTED") {
    Write-Host "[OK] MATLAB Engine 启动成功（首次约35s）" -ForegroundColor Green
} else {
    Write-Host "[!]  MATLAB Engine 启动失败: $result" -ForegroundColor Red
}

Write-Host "`n检查完毕" -ForegroundColor Cyan
