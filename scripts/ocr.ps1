# OCR 图像文字识别
# 依赖: Tesseract 5.5.0+ (需单独安装)
# 用法: pwsh scripts/ocr.ps1 <图片路径> [-lang chi_sim+eng]

param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$ImagePath,

    [string]$Lang = "chi_sim+eng"
)

if (-not (Test-Path $ImagePath)) {
    Write-Host "[错误] 文件不存在: $ImagePath" -ForegroundColor Red
    exit 1
}

# 检查 Tesseract
$tesseract = Get-Command tesseract -ErrorAction SilentlyContinue
if (-not $tesseract) {
    Write-Host "[错误] 未找到 Tesseract。请安装 Tesseract OCR 并添加到 PATH" -ForegroundColor Red
    Write-Host "       下载: https://github.com/UB-Mannheim/tesseract/wiki" -ForegroundColor Yellow
    exit 1
}

Write-Host "[OCR] 识别: $ImagePath (语言: $Lang)" -ForegroundColor Cyan

$tempFile = Join-Path $env:TEMP "ocr_result_$(Get-Random).txt"
try {
    & tesseract $ImagePath $tempFile.Replace('.txt', '') -l $Lang 2>&1
    if (Test-Path $tempFile) {
        $text = Get-Content $tempFile -Raw -Encoding UTF8
        Write-Host $text
    } else {
        Write-Host "[错误] OCR 处理失败" -ForegroundColor Red
    }
} finally {
    if (Test-Path $tempFile) {
        Remove-Item $tempFile -Force
    }
}
