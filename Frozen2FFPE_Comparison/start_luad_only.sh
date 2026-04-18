#!/usr/bin/env bash
################################################################################
# 仅启动LUAD训练 - 在GPU 2和3上自动并行调度
# 用法: bash start_luad_only.sh
################################################################################

echo "========================================"
echo "LUAD训练启动"
echo "========================================"
echo ""
echo "数据集信息:"
echo "  - LUAD: 528,775张 (trainA) + 3,952,447张 (trainB)"
echo ""
echo "⚠️  警告: LUAD数据集非常大，训练时间会很长！"
echo ""
echo "GPU分配:"
echo "  - GPU 2和3: 自动并行调度"
echo "  - 7个模型会在两个GPU上轮流运行"
echo "  - 一个模型跑完自动接下一个"
echo ""
echo "预计时间 (20 epochs):"
echo "  - 串行总时长: ~770天 (如果只用trainA)"
echo "  - 并行(2 GPU): ~385-440天"
echo ""
echo "建议:"
echo "  - 考虑修改为5 epochs: ~96-110天"
echo "  - 或先跑LUSC验证流程"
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
read -p "确认开始LUAD训练? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "已取消"
    exit 0
fi

BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"

# 启动LUAD训练
echo ""
echo "启动LUAD训练..."
tmux new-session -d -s frozen2ffpe_luad "cd ${BASE_DIR} && bash run_compare_training.sh LUAD"
echo "✓ LUAD训练已在tmux会话 'frozen2ffpe_luad' 中启动"

echo ""
echo "========================================"
echo "LUAD训练已启动！"
echo "========================================"
echo ""
echo "特性:"
echo "  ✓ 自动在GPU 2和3上并行调度"
echo "  ✓ 一个模型跑完自动接下一个"
echo "  ✓ 支持断点续训"
echo "  ✓ 自动记录状态"
echo ""
echo "查看训练进度:"
echo "  tmux attach -t frozen2ffpe_luad"
echo ""
echo "退出tmux (不中断训练):"
echo "  Ctrl+B 然后按 D"
echo ""
echo "查看GPU使用:"
echo "  watch -n 1 nvidia-smi"
echo ""
echo "查看日志:"
echo "  tail -f ${BASE_DIR}/experiment_logs/*_LUAD_*.log"
echo ""
echo "查看状态:"
echo "  cat ${BASE_DIR}/experiment_state_LUAD.txt"
echo ""
echo "停止训练:"
echo "  tmux kill-session -t frozen2ffpe_luad"
echo ""
echo "========================================"
