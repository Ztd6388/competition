#!/bin/bash
# 竞赛环境自检 (Unix/Linux/macOS)
# 用法: bash scripts/env-check.sh

echo "========================================"
echo "  竞赛工作区环境检查"
echo "========================================"
echo ""

ALL_OK=true

check_tool() {
    local name="$1"
    local cmd="$2"
    printf "[检查] %s ... " "$name"
    if eval "$cmd" &>/dev/null; then
        echo -e "\033[32mOK\033[0m"
    else
        echo -e "\033[31m未找到\033[0m"
        ALL_OK=false
    fi
}

check_tool "Python" "python3 --version"
check_tool "Node.js" "node --version"
check_tool "Git" "git --version"

# MATLAB
printf "[检查] MATLAB ... "
if command -v matlab &>/dev/null; then
    echo -e "\033[32mOK\033[0m"
else
    echo -e "\033[33m未找到（仅 Windows 主力使用，可忽略）\033[0m"
fi

# MATLAB Engine
printf "[检查] matlabengine ... "
if python3 -c "import matlab.engine" 2>/dev/null; then
    echo -e "\033[32mOK\033[0m"
else
    echo -e "\033[33m未安装（仅 Windows 主力使用，可忽略）\033[0m"
fi

echo ""
echo "========================================"
if [ "$ALL_OK" = true ]; then
    echo -e "\033[32m  环境就绪\033[0m"
else
    echo -e "\033[33m  部分工具缺失\033[0m"
fi
echo "========================================"
