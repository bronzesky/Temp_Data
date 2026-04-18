#!/usr/bin/env bash

# ============================================================
# DDIB训练脚本 - 针对LUAD Frozen->FFPE数据集
# ============================================================

set -e

TASK=${1:-help}
GPU_ID=${2:-0}

# 数据路径
FROZEN_DATA="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/A"
FFPE_DATA="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/B"
TEST_DATA="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test/A"

# 模型保存路径
MODEL_DIR="./experiments/luad-ddib-1000"
FROZEN_MODEL_DIR="$MODEL_DIR/frozen_model"
FFPE_MODEL_DIR="$MODEL_DIR/ffpe_model"
OUTPUT_DIR="$MODEL_DIR/translations"

# 训练参数
IMAGE_SIZE=256
BATCH_SIZE=4  # 根据显存调整
LR=1e-4
NUM_EPOCHS=30  # 增加训练轮数
SAVE_INTERVAL=2000
LOG_INTERVAL=100

# 模型参数
NUM_CHANNELS=128
NUM_RES_BLOCKS=2
NUM_HEADS=4
ATTENTION_RESOLUTIONS="16,8"
DIFFUSION_STEPS=1000
NOISE_SCHEDULE="linear"

export CUDA_VISIBLE_DEVICES=$GPU_ID

# ============================================================
# 帮助信息
# ============================================================

show_help() {
    cat << 'EOF'
============================================================
DDIB训练脚本 - LUAD Frozen->FFPE
============================================================

使用方法：

1. 训练Frozen域模型（源域）：
   bash train_luad.sh train_frozen 0

2. 训练FFPE域模型（目标域）：
   bash train_luad.sh train_ffpe 0

3. 进行图像翻译：
   bash train_luad.sh translate 0

4. 完整流程（训练+翻译）：
   bash train_luad.sh full 0

参数说明：
  - 第一个参数：任务类型
  - 第二个参数：GPU ID（默认0）

============================================================
EOF
}

# ============================================================
# 训练Frozen域模型
# ============================================================

train_frozen() {
    echo "============================================================"
    echo "开始训练Frozen域扩散模型..."
    echo "数据目录: $FROZEN_DATA"
    echo "保存目录: $FROZEN_MODEL_DIR"
    echo "============================================================"

    # 激活conda环境并安装包
    source ~/miniconda3/etc/profile.d/conda.sh
    conda activate ddib

    # 确保guided_diffusion包可用
    export PYTHONPATH="${PYTHONPATH}:$(pwd)"

    # 安装包（如果还没安装）
    if ! python -c "import guided_diffusion" 2>/dev/null; then
        echo "安装guided_diffusion包..."
        pip install -e .
    fi

    mkdir -p "$FROZEN_MODEL_DIR"

    python scripts/image_train.py \
        --data_dir "$FROZEN_DATA" \
        --save_dir "$FROZEN_MODEL_DIR" \
        --image_size $IMAGE_SIZE \
        --batch_size $BATCH_SIZE \
        --lr $LR \
        --num_train_epochs $NUM_EPOCHS \
        --save_interval $SAVE_INTERVAL \
        --log_interval $LOG_INTERVAL \
        --num_channels $NUM_CHANNELS \
        --num_res_blocks $NUM_RES_BLOCKS \
        --num_heads $NUM_HEADS \
        --attention_resolutions "$ATTENTION_RESOLUTIONS" \
        --diffusion_steps $DIFFUSION_STEPS \
        --noise_schedule $NOISE_SCHEDULE \
        --in_channels 3 \
        --learn_sigma False \
        --use_scale_shift_norm True \
        --schedule_sampler uniform \
        --use_fp16 False \
        --num_workers 4

    echo "✓ Frozen域模型训练完成！"
}

# ============================================================
# 训练FFPE域模型
# ============================================================

train_ffpe() {
    echo "============================================================"
    echo "开始训练FFPE域扩散模型..."
    echo "数据目录: $FFPE_DATA"
    echo "保存目录: $FFPE_MODEL_DIR"
    echo "============================================================"

    # 激活conda环境
    source ~/miniconda3/etc/profile.d/conda.sh
    conda activate ddib

    # 确保guided_diffusion包可用
    export PYTHONPATH="${PYTHONPATH}:$(pwd)"

    mkdir -p "$FFPE_MODEL_DIR"

    python scripts/image_train.py \
        --data_dir "$FFPE_DATA" \
        --save_dir "$FFPE_MODEL_DIR" \
        --image_size $IMAGE_SIZE \
        --batch_size $BATCH_SIZE \
        --lr $LR \
        --num_train_epochs $NUM_EPOCHS \
        --save_interval $SAVE_INTERVAL \
        --log_interval $LOG_INTERVAL \
        --num_channels $NUM_CHANNELS \
        --num_res_blocks $NUM_RES_BLOCKS \
        --num_heads $NUM_HEADS \
        --attention_resolutions "$ATTENTION_RESOLUTIONS" \
        --diffusion_steps $DIFFUSION_STEPS \
        --noise_schedule $NOISE_SCHEDULE \
        --in_channels 3 \
        --learn_sigma False \
        --use_scale_shift_norm True \
        --schedule_sampler uniform \
        --use_fp16 False \
        --num_workers 4

    echo "✓ FFPE域模型训练完成！"
}

# ============================================================
# 图像翻译
# ============================================================

translate() {
    echo "============================================================"
    echo "开始图像翻译 Frozen -> FFPE"
    echo "============================================================"

    # 激活conda环境
    source ~/miniconda3/etc/profile.d/conda.sh
    conda activate ddib

    # 确保guided_diffusion包可用
    export PYTHONPATH="${PYTHONPATH}:$(pwd)"

    # 查找最新的checkpoint
    FROZEN_CKPT=$(ls -t "$FROZEN_MODEL_DIR"/model*.pt 2>/dev/null | head -1)
    FFPE_CKPT=$(ls -t "$FFPE_MODEL_DIR"/model*.pt 2>/dev/null | head -1)

    if [ -z "$FROZEN_CKPT" ] || [ -z "$FFPE_CKPT" ]; then
        echo "错误：找不到训练好的模型！"
        echo "请先运行 train_frozen 和 train_ffpe"
        exit 1
    fi

    echo "使用模型："
    echo "  源域: $FROZEN_CKPT"
    echo "  目标域: $FFPE_CKPT"

    mkdir -p "$OUTPUT_DIR"

    python scripts/image_translation.py \
        --source_model "$FROZEN_CKPT" \
        --target_model "$FFPE_CKPT" \
        --test_dir "$TEST_DATA" \
        --output_dir "$OUTPUT_DIR" \
        --image_size $IMAGE_SIZE \
        --batch_size 1 \
        --num_samples all \
        --num_channels $NUM_CHANNELS \
        --num_res_blocks $NUM_RES_BLOCKS \
        --num_heads $NUM_HEADS \
        --attention_resolutions "$ATTENTION_RESOLUTIONS" \
        --diffusion_steps $DIFFUSION_STEPS \
        --noise_schedule $NOISE_SCHEDULE \
        --in_channels 3 \
        --learn_sigma False \
        --use_scale_shift_norm True \
        --clip_denoised True

    echo "✓ 翻译完成！结果保存在: $OUTPUT_DIR"
}

# ============================================================
# 完整流程
# ============================================================

full_pipeline() {
    echo "============================================================"
    echo "开始完整训练+翻译流程"
    echo "============================================================"

    train_frozen
    echo ""
    train_ffpe
    echo ""
    translate

    echo "============================================================"
    echo "✓ 完整流程结束！"
    echo "  翻译结果: $OUTPUT_DIR"
    echo "============================================================"
}

# ============================================================
# 主程序
# ============================================================

case "$TASK" in
  help)
    show_help
    ;;
  train_frozen)
    train_frozen
    ;;
  train_ffpe)
    train_ffpe
    ;;
  translate)
    translate
    ;;
  full)
    full_pipeline
    ;;
  *)
    echo "未知命令：$TASK"
    echo ""
    show_help
    exit 1
    ;;
esac
