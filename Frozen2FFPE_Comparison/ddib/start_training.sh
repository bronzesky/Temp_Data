#!/bin/bash

# ============================================================
# DDIB训练启动脚本
# ============================================================

set -e

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib

# 激活环境
source ~/miniconda3/etc/profile.d/conda.sh
conda activate ddib

# 确保包已安装
if ! python -c "import guided_diffusion" 2>/dev/null; then
    echo "安装guided_diffusion包..."
    pip install -e .
fi

echo "============================================================"
echo "DDIB训练启动"
echo "时间: $(date)"
echo "============================================================"

# 运行训练
bash train_luad.sh train_frozen 0 2>&1 | tee ../experiment_logs/DDIB_train_frozen_$(date +%Y%m%d_%H%M%S).log

echo ""
echo "============================================================"
echo "✓ Frozen域训练完成！"
echo "============================================================"
echo ""
echo "下一步："
echo "  bash train_luad.sh train_ffpe 0"
echo "============================================================"
