#!/usr/bin/env bash
################################################################################
# 仅启动LUSC训练 - 在GPU 2和3上自动并行调度
# 用法: bash start_lusc_only.sh
################################################################################

echo "========================================"
echo "LUSC训练启动"
echo "========================================"
echo ""
echo "数据集信息:"
echo "  - LUSC: 129,167张 (trainA) + ~129,167张 (trainB)"
echo ""
echo "GPU分配:"
echo "  - GPU 2和3: 自动并行调度"
echo "  - 7个模型会在两个GPU上轮流运行"
echo "  - 一个模型跑完自动接下一个"
echo ""
echo "预计时间:"
echo "  - 串行总时长: ~192天"
echo "  - 并行(2 GPU): ~96-110天"
echo ""
echo "========================================"
echo ""

# 检查tmux
if ! command -v tmux &> /dev/null; then
    echo "❌ 错误: tmux未安装"
    echo "请先安装: sudo apt-get install tmux"
    exit 1
fi

# 检查GPU
if ! command -v nvidia-smi &> /dev/null; then
    echo "❌ 错误: nvidia-smi未找到"
    exit 1
fi

echo "检查GPU状态..."
nvidia-smi --query-gpu=index,name,memory.free --format=csv,noheader | grep -E "^(2|3),"
echo ""

# 确认启动
read -p "是否开始LUSC训练? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "已取消"
    exit 0
fi

BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"

# 启动LUSC训练
echo ""
echo "启动LUSC训练..."
tmux new-session -d -s frozen2ffpe_lusc "cd ${BASE_DIR} && bash run_compare_training.sh LUSC"
echo "✓ LUSC训练已在tmux会话 'frozen2ffpe_lusc' 中启动"

echo ""
echo "========================================"
echo "LUSC训练已启动！"
echo "========================================"
echo ""
echo "特性:"
echo "  ✓ 自动在GPU 2和3上并行调度"
echo "  ✓ 一个模型跑完自动接下一个"
echo "  ✓ 支持断点续训"
echo "  ✓ 自动记录状态"
echo ""
echo "查看训练进度:"
echo "  tmux attach -t frozen2ffpe_lusc"
echo ""
echo "退出tmux (不中断训练):"
echo "  Ctrl+B 然后按 D"
echo ""
echo "查看GPU使用:"
echo "  watch -n 1 nvidia-smi"
echo ""
echo "查看日志:"
echo "  tail -f ${BASE_DIR}/experiment_logs/*_LUSC_*.log"
echo ""
echo "查看状态:"
echo "  cat ${BASE_DIR}/experiment_state_LUSC.txt"
echo ""
echo "停止训练:"
echo "  tmux kill-session -t frozen2ffpe_lusc"
echo ""
echo "========================================"
