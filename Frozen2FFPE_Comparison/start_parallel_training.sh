#!/usr/bin/env bash
################################################################################
# 快速启动脚本 - 并行运行LUAD和LUSC训练
# 用法: bash start_parallel_training.sh
################################################################################

echo "========================================"
echo "Frozen2FFPE 并行训练启动脚本"
echo "========================================"
echo ""
echo "本脚本将在两个tmux会话中并行启动训练:"
echo "  - GPU 2: LUAD数据集 (1600张图片)"
echo "  - GPU 3: LUSC数据集 (129,167张图片)"
echo ""
echo "预计训练时间:"
echo "  - LUAD: ~2天"
echo "  - LUSC: ~75天"
echo ""
echo "========================================"
echo ""

# 检查tmux是否安装
if ! command -v tmux &> /dev/null; then
    echo "❌ 错误: tmux未安装"
    echo "请先安装: sudo apt-get install tmux"
    exit 1
fi

# 检查GPU是否可用
if ! command -v nvidia-smi &> /dev/null; then
    echo "❌ 错误: nvidia-smi未找到，无法检测GPU"
    exit 1
fi

echo "检查GPU状态..."
nvidia-smi --query-gpu=index,name,memory.free --format=csv,noheader | grep -E "^(2|3),"
echo ""

# 确认启动
read -p "是否开始训练? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "已取消"
    exit 0
fi

BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"

# 创建tmux会话 - LUAD
echo ""
echo "启动LUAD训练 (GPU 2)..."
tmux new-session -d -s frozen2ffpe_luad "cd ${BASE_DIR} && bash run_luad_train.sh"
echo "✓ LUAD训练已在tmux会话 'frozen2ffpe_luad' 中启动"

# 创建tmux会话 - LUSC
echo ""
echo "启动LUSC训练 (GPU 3)..."
tmux new-session -d -s frozen2ffpe_lusc "cd ${BASE_DIR} && bash run_lusc_train.sh"
echo "✓ LUSC训练已在tmux会话 'frozen2ffpe_lusc' 中启动"

echo ""
echo "========================================"
echo "训练已启动！"
echo "========================================"
echo ""
echo "查看训练进度:"
echo "  - LUAD: tmux attach -t frozen2ffpe_luad"
echo "  - LUSC: tmux attach -t frozen2ffpe_lusc"
echo ""
echo "退出tmux (不中断训练): Ctrl+B 然后按 D"
echo ""
echo "查看GPU使用情况:"
echo "  watch -n 1 nvidia-smi"
echo ""
echo "查看日志:"
echo "  tail -f ${BASE_DIR}/experiment_logs/*.log"
echo ""
echo "停止训练:"
echo "  tmux kill-session -t frozen2ffpe_luad"
echo "  tmux kill-session -t frozen2ffpe_lusc"
echo ""
echo "========================================"
