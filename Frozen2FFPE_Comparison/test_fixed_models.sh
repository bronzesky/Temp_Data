#!/usr/bin/env bash

# ============================================================
# 统一测试脚本 - F2F-LDM和DDIB
# ============================================================

set -e

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison

echo "============================================================"
echo "开始修复后的模型测试"
echo "时间: $(date)"
echo "============================================================"

# ============================================================
# 1. 测试F2F-LDM（优化版本）
# ============================================================

echo ""
echo "【1/2】测试F2F-LDM（优化参数，避免OOM）..."
echo "============================================================"

cd f2f_ldm

# 激活环境
source ~/miniconda3/etc/profile.d/conda.sh
conda activate f2fldm

# 运行优化测试
bash test_optimized.sh 2>&1 | tee ../experiment_logs/F2F-LDM_test_optimized.log

echo "✓ F2F-LDM测试完成"

# ============================================================
# 2. 启动DDIB训练
# ============================================================

echo ""
echo "【2/2】启动DDIB训练..."
echo "============================================================"

cd ../ddib

# 激活环境
conda activate ddib

# 先训练Frozen域模型
echo "开始训练Frozen域模型..."
bash train_luad.sh train_frozen 0 2>&1 | tee ../experiment_logs/DDIB_train_frozen.log &
FROZEN_PID=$!

echo "DDIB Frozen域训练已在后台启动 (PID: $FROZEN_PID)"
echo "日志文件: experiment_logs/DDIB_train_frozen.log"

echo ""
echo "============================================================"
echo "测试脚本执行完成！"
echo "============================================================"
echo ""
echo "状态："
echo "  ✓ F2F-LDM: 测试完成"
echo "  ⏳ DDIB: Frozen域训练中 (PID: $FROZEN_PID)"
echo ""
echo "下一步："
echo "  1. 等待Frozen域训练完成（约2-3小时）"
echo "  2. 运行: cd Comparison/ddib && bash train_luad.sh train_ffpe 0"
echo "  3. 运行: cd Comparison/ddib && bash train_luad.sh translate 0"
echo ""
echo "查看训练进度："
echo "  tail -f Comparison/experiment_logs/DDIB_train_frozen.log"
echo "============================================================"
