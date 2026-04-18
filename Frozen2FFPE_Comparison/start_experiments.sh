#!/usr/bin/env bash
# 快速启动脚本 - 自动选择最佳运行方式

set -e

BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"
cd "${BASE_DIR}"

echo "=========================================="
echo "实验自动运行系统 - 快速启动"
echo "=========================================="
echo ""

# 检查数据集
DATASET_DIR="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified"
if [ ! -d "${DATASET_DIR}/train/A" ]; then
    echo "数据集未准备，正在创建..."
    python prepare_unified_dataset.py
    echo ""
fi

# 选择运行方式
echo "请选择运行方式："
echo "1. 智能调度器（推荐）- 支持断点续训，自动检测 epoch"
echo "2. 简化版 Bash - 快速简单"
echo "3. 完整版 Python - 功能全面"
echo "4. 后台运行（tmux）"
echo ""
read -p "请输入选项 [1-4] (默认: 1): " choice
choice=${choice:-1}

case $choice in
    1)
        echo ""
        echo "启动智能调度器..."
        python smart_scheduler.py
        ;;
    2)
        echo ""
        echo "启动简化版 Bash 脚本..."
        bash run_all_experiments.sh
        ;;
    3)
        echo ""
        echo "启动完整版 Python 脚本..."
        python run_all_experiments.py
        ;;
    4)
        echo ""
        echo "在 tmux 会话中后台运行..."
        if ! command -v tmux &> /dev/null; then
            echo "错误: tmux 未安装"
            echo "请安装: sudo apt-get install tmux"
            exit 1
        fi

        # 检查是否已有会话
        if tmux has-session -t experiments 2>/dev/null; then
            echo "tmux 会话 'experiments' 已存在"
            read -p "是否连接到现有会话? [y/N]: " connect
            if [[ $connect =~ ^[Yy]$ ]]; then
                tmux attach -t experiments
            else
                echo "使用: tmux attach -t experiments 来连接"
            fi
        else
            echo "创建 tmux 会话 'experiments'..."
            tmux new-session -d -s experiments "cd ${BASE_DIR} && python smart_scheduler.py"
            echo ""
            echo "✓ 已在后台启动"
            echo ""
            echo "使用以下命令："
            echo "  tmux attach -t experiments  # 连接到会话"
            echo "  tmux ls                     # 查看所有会话"
            echo ""
            echo "在 tmux 中："
            echo "  Ctrl+B, D  # 分离会话（保持运行）"
            echo "  Ctrl+C     # 停止实验"
        fi
        ;;
    *)
        echo "无效选项"
        exit 1
        ;;
esac