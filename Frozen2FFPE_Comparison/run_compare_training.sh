#!/usr/bin/env bash
################################################################################
# LUAD和LUSC数据集训练脚本 - 自动并行调度
# 用法: bash run_compare_training.sh LUAD  # 或 LUSC
################################################################################

set -e

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 <DATASET>"
    echo "  DATASET: LUAD 或 LUSC"
    exit 1
fi

DATASET=$1

if [ "${DATASET}" != "LUAD" ] && [ "${DATASET}" != "LUSC" ]; then
    echo "错误: 数据集必须是 LUAD 或 LUSC"
    exit 1
fi

BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"
SCRIPT_DIR="${BASE_DIR}/unified_scripts"
LOG_DIR="${BASE_DIR}/experiment_logs"
STATE_FILE="${BASE_DIR}/experiment_state_${DATASET}.txt"

# 创建日志目录
mkdir -p "${LOG_DIR}"

# 可用 GPU (使用2和3)
GPUS=(2 3)

# 实验列表
declare -a EXPERIMENTS=(
    "CycleGAN"
    "CUT"
    "AI-FFPE"
    "DDIB"
    "UNSB"
    "ContourDiff"
    "F2F-LDM"
)

# 数据集路径
if [ "${DATASET}" == "LUAD" ]; then
    DATA_ROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
else
    DATA_ROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset"
fi

echo "=========================================="
echo "数据集: ${DATASET}"
echo "数据路径: ${DATA_ROOT}"
echo "=========================================="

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
    local timestamp=$(date +"%Y%m%d_%H%M%S")
    local log_file="${LOG_DIR}/${exp_name}_${DATASET}_${timestamp}.log"

    echo "=========================================="
    echo "开始训练: ${exp_name} (GPU ${gpu_id}, ${DATASET})"
    echo "日志文件: ${log_file}"
    echo "开始时间: $(date)"
    echo "=========================================="

    # 根据模型调用对应的训练脚本
    case "${exp_name}" in
        "CycleGAN")
            cd "${BASE_DIR}/CycleGAN"
            source activate cyclegan
            CUDA_VISIBLE_DEVICES=${gpu_id} python train.py \
                --dataroot "${DATA_ROOT}" \
                --name ${DATASET,,}-cyclegan \
                --model cycle_gan \
                --batch_size 1 \
                --load_size 256 \
                --crop_size 256 \
                --n_epochs 10 \
                --n_epochs_decay 10 \
                --lr 0.0002 \
                --save_epoch_freq 5 \
                &> "${log_file}"
            ;;

        "CUT")
            cd "${BASE_DIR}/contrastive-unpaired-translation"
            source activate CUT
            CUDA_VISIBLE_DEVICES=${gpu_id} python train.py \
                --dataroot "${DATA_ROOT}" \
                --name ${DATASET,,}-cut \
                --CUT_mode CUT \
                --batch_size 1 \
                --load_size 256 \
                --crop_size 256 \
                --n_epochs 10 \
                --n_epochs_decay 10 \
                --lr 0.0002 \
                --save_epoch_freq 5 \
                &> "${log_file}"
            ;;

        "AI-FFPE")
            cd "${BASE_DIR}/AI-FFPE"
            source activate AIFFPE
            CUDA_VISIBLE_DEVICES=${gpu_id} python train.py \
                --dataroot "${DATA_ROOT}" \
                --name ${DATASET,,}-aiffpe \
                --CUT_mode CUT \
                --batch_size 1 \
                --load_size 256 \
                --crop_size 256 \
                --n_epochs 10 \
                --n_epochs_decay 10 \
                --preprocess resize_and_crop \
                --save_epoch_freq 5 \
                &> "${log_file}"
            ;;

        "DDIB")
            cd "${BASE_DIR}/ddib"
            eval "$(conda shell.bash hook)"
            conda activate ddib
            export PYTHONPATH="${PYTHONPATH}:${BASE_DIR}/ddib"
            CUDA_VISIBLE_DEVICES=${gpu_id} python scripts/image_train.py \
                --data_dir "${DATA_ROOT}/trainA" \
                --save_dir ./experiments/${DATASET,,}-ddib \
                --image_size 256 \
                --num_channels 128 \
                --num_res_blocks 2 \
                --batch_size 1 \
                --num_train_epochs 20 \
                --save_interval 5000 \
                &> "${log_file}"
            ;;

        "UNSB")
            cd "${BASE_DIR}/UNSB"
            source activate UNSB
            CUDA_VISIBLE_DEVICES=${gpu_id} python train.py \
                --dataroot "${DATA_ROOT}" \
                --name ${DATASET,,}-unsb \
                --batch_size 1 \
                --load_size 256 \
                --crop_size 256 \
                --n_epochs 20 \
                --save_epoch_freq 5 \
                &> "${log_file}"
            ;;

        "ContourDiff")
            cd "${BASE_DIR}/ContourDiff"
            eval "$(conda shell.bash hook)"
            conda activate contourdiff
            export DIFFUSERS_ATTENTION_BACKEND=xformers

            # 检查轮廓数据
            if [ ! -d "${DATA_ROOT}/trainA_contours" ]; then
                echo "警告: ${DATA_ROOT}/trainA_contours 不存在，跳过 ContourDiff"
                return 1
            fi

            CUDA_VISIBLE_DEVICES=${gpu_id} python train.py \
                --input_domain frozen \
                --output_domain ffpe \
                --data_directory "${DATA_ROOT}" \
                --input_domain_img_folder trainA \
                --input_domain_contour_folder trainA_contours \
                --output_domain_img_folder trainB \
                --output_domain_contour_folder trainB_contours \
                --input_domain_meta_path trainA_meta.csv \
                --output_domain_meta_path trainB_meta.csv \
                --output_dir ./checkpoints/${DATASET,,}-contourdiff \
                --contour_guided \
                --num_epochs 20 \
                --train_batch_size 1 \
                &> "${log_file}"
            ;;

        "F2F-LDM")
            cd "${BASE_DIR}/f2f_ldm"
            if [ -f "/home/rent_user/miniconda3/etc/profile.d/conda.sh" ]; then
                source "/home/rent_user/miniconda3/etc/profile.d/conda.sh"
                conda activate f2fldm
            fi
            export PATH="/home/rent_user/miniconda3/envs/f2fldm/bin:$PATH"

            # 检查metadata.csv
            if [ ! -f "${DATA_ROOT}/metadata.csv" ]; then
                echo "警告: ${DATA_ROOT}/metadata.csv 不存在，跳过 F2F-LDM"
                return 1
            fi

            CUDA_VISIBLE_DEVICES=${gpu_id} python -m accelerate.commands.launch train.py \
                --pretrained_model_name_or_path="stabilityai/stable-diffusion-xl-base-1.0" \
                --dataset_dir="${DATA_ROOT}" \
                --train_data_dir="${DATA_ROOT}/metadata.csv" \
                --caption_column="text" \
                --resolution=512 \
                --random_flip \
                --center_crop \
                --train_batch_size=1 \
                --rank=8 \
                --max_train_steps=16000 \
                --checkpointing_steps=1000 \
                --learning_rate=1e-04 \
                --lr_scheduler="constant" \
                --lr_warmup_steps=0 \
                --seed=42 \
                --output_dir="./checkpoints/${DATASET,,}-f2fldm" \
                --train_text_encoder \
                --disable_crop_top_lefts \
                --unet_addition_embed_type="text_latent_addembeddingft" \
                &> "${log_file}"
            ;;

        *)
            echo "未知实验: ${exp_name}"
            return 1
            ;;
    esac

    local train_status=$?

    if [ ${train_status} -eq 0 ]; then
        echo "✓ ${exp_name} 训练完成 ($(date))"
        mark_completed "${exp_name}"
    else
        echo "✗ ${exp_name} 训练失败 ($(date))"
    fi

    return ${train_status}
}

# 主函数
main() {
    local start_time=$(date +%s)

    echo "=========================================="
    echo "实验自动运行系统"
    echo "=========================================="
    echo "数据集: ${DATASET}"
    echo "可用 GPU: ${GPUS[@]}"
    echo "实验总数: ${#EXPERIMENTS[@]}"
    echo "开始时间: $(date)"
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

    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local hours=$((duration / 3600))
    local minutes=$(((duration % 3600) / 60))

    echo ""
    echo "=========================================="
    echo "所有实验完成！"
    echo "结束时间: $(date)"
    echo "总耗时: ${hours}小时${minutes}分钟"
    echo "=========================================="
}

# 捕获中断信号
trap 'echo ""; echo "收到中断信号，正在清理..."; kill $(jobs -p) 2>/dev/null; exit 1' INT TERM

# 运行主函数
main
