#!/usr/bin/env bash
# 检查所有方法的 conda 环境是否安装

echo "=========================================="
echo "检查 Comparison 方法的 Conda 环境"
echo "=========================================="
echo ""

# 获取所有 conda 环境
ENVS=$(conda env list | awk '{print $1}' | grep -v "^#")

# 需要检查的环境列表
declare -A REQUIRED_ENVS=(
    ["AIFFPE"]="AI-FFPE"
    ["CUT"]="Contrastive Unpaired Translation (CUT)"
    ["cyclegan"]="CycleGAN"
    ["ddib"]="DDIB"
    ["UNSB"]="UNSB"
    ["contourdiff"]="ContourDiff"
    ["f2fldm"]="F2F-LDM"
)

echo "=== 必需环境检查 ==="
echo ""

for env in "${!REQUIRED_ENVS[@]}"; do
    if echo "$ENVS" | grep -q "^${env}$"; then
        echo "✓ ${REQUIRED_ENVS[$env]} (环境: $env) - 已安装"
    else
        echo "✗ ${REQUIRED_ENVS[$env]} (环境: $env) - 未安装"
    fi
done

echo ""
echo "=========================================="
echo "检查完成"
echo "=========================================="
