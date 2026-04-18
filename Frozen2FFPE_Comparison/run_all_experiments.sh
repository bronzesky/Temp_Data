#!/usr/bin/env bash
# 简化版实验运行脚本
# 按顺序在 GPU 0, 2, 3 上并行运行实验

set -e

BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"
SCRIPT_DIR="${BASE_DIR}/unified_scripts"
LOG_DIR="${BASE_DIR}/experiment_logs"
STATE_FILE="${BASE_DIR}/experiment_state.txt"

# 创建日志目录
mkdir -p "${LOG_DIR}"

# 可用 GPU
GPUS=(0 2 3)

# 实验列表
declare -a EXPERIMENTS=(
    "AI-FFPE"
    "CUT"
    "CycleGAN"
    "DDIB"
    "UNSB"
    "ContourDiff"
    "F2F-LDM"
)

# 检查实验是否完成
check_completed() {
    local exp_name=$1
    if [ -f "${STATE_FILE}" ]; then
        if grep -q "^${exp_name}:completed" "${STATE_FILE}"; then
            return 0  # 已完成
        fi
    fi
    return 1  # 未完成
}

# 标记实验完成
mark_completed() {
    local exp_name=$1
    echo "${exp_name}:completed:$(date '+%Y-%m-%d %H:%M:%S')" >> "${STATE_FILE}"
}

# 运行单个实验
run_experiment() {
    local exp_name=$1
    local gpu_id=$2
    local log_file="${LOG_DIR}/${exp_name}_train.log"

    echo "=========================================="
    echo "开始训练: ${exp_name} (GPU ${gpu_id})"
    echo "日志文件: ${log_file}"
    echo "=========================================="

    # 特殊处理 ContourDiff（需要预处理）
    if [ "${exp_name}" == "ContourDiff" ]; then
        local contour_dir="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/A_contours"
        if [ ! -d "${contour_dir}" ]; then
            echo "运行 ContourDiff 预处理..."
            bash "${SCRIPT_DIR}/ContourDiff_preprocess.sh" &> "${LOG_DIR}/ContourDiff_preprocess.log"
        fi
    fi

    # 运行训练
    CUDA_VISIBLE_DEVICES=${gpu_id} bash "${SCRIPT_DIR}/${exp_name}_train.sh" &> "${log_file}"
    local train_status=$?

    if [ ${train_status} -eq 0 ]; then
        echo "✓ ${exp_name} 训练完成"

        # 运行测试
        echo "开始测试: ${exp_name}"
        CUDA_VISIBLE_DEVICES=${gpu_id} bash "${SCRIPT_DIR}/${exp_name}_test.sh" &> "${LOG_DIR}/${exp_name}_test.log"

        if [ $? -eq 0 ]; then
            echo "✓ ${exp_name} 测试完成"
            mark_completed "${exp_name}"
        else
            echo "✗ ${exp_name} 测试失败"
        fi
    else
        echo "✗ ${exp_name} 训练失败"
    fi
}

# 主函数
main() {
    echo "=========================================="
    echo "实验自动运行系统"
    echo "=========================================="
    echo "可用 GPU: ${GPUS[@]}"
    echo "实验总数: ${#EXPERIMENTS[@]}"
    echo "=========================================="
    echo ""

    # 检查哪些实验需要运行
    declare -a pending_experiments=()
    for exp in "${EXPERIMENTS[@]}"; do
        if check_completed "${exp}"; then
            echo "✓ ${exp}: 已完成（跳过）"
        else
            echo "○ ${exp}: 待运行"
            pending_experiments+=("${exp}")
        fi
    done

    if [ ${#pending_experiments[@]} -eq 0 ]; then
        echo ""
        echo "所有实验已完成！"
        exit 0
    fi

    echo ""
    echo "待运行实验: ${#pending_experiments[@]}"
    echo "=========================================="
    echo ""

    # 并行运行实验
    local gpu_idx=0
    local pids=()
    local exp_gpu_map=()

    for exp in "${pending_experiments[@]}"; do
        local gpu_id=${GPUS[$gpu_idx]}

        # 后台运行实验
        run_experiment "${exp}" "${gpu_id}" &
        local pid=$!
        pids+=($pid)
        exp_gpu_map+=("${exp}:${gpu_id}:${pid}")

        echo "启动 ${exp} (GPU ${gpu_id}, PID ${pid})"

        # 轮换 GPU
        gpu_idx=$(( (gpu_idx + 1) % ${#GPUS[@]} ))

        # 如果所有 GPU 都在使用，等待一个完成
        if [ ${#pids[@]} -ge ${#GPUS[@]} ]; then
            wait -n  # 等待任意一个进程完成
            # 清理已完成的 PID
            for i in "${!pids[@]}"; do
                if ! kill -0 ${pids[$i]} 2>/dev/null; then
                    unset 'pids[i]'
                fi
            done
            pids=("${pids[@]}")  # 重新索引数组
        fi
    done

    # 等待所有实验完成
    echo ""
    echo "等待所有实验完成..."
    wait

    echo ""
    echo "=========================================="
    echo "所有实验完成！"
    echo "=========================================="
}

# 捕获中断信号
trap 'echo ""; echo "收到中断信号，正在清理..."; kill $(jobs -p) 2>/dev/null; exit 1' INT TERM

# 运行主函数
main