#!/bin/bash

# DDIB 测试脚本 - 生成10张图片
# 使用训练好的两个扩散模型进行图像转换

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib

# 激活 conda 环境
if [[ "$CONDA_DEFAULT_ENV" != "ddib" ]]; then
    source ~/miniconda3/etc/profile.d/conda.sh
    conda activate ddib
fi

# 数据路径
DATA_ROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
TEST_A_DIR="${DATA_ROOT}/testA"    # Frozen 测试数据

# 模型路径 - 使用训练好的checkpoint
MODEL_A_PATH="./experiments/luad-ddib-1000/frozen_model/model030000.pt"   # Frozen 模型权重
MODEL_B_PATH="./experiments/luad-ddib-1000/ffpe_model/model030000.pt"     # FFPE 模型权重

# 结果保存路径
RESULTS_DIR="./results/test_10_images"
RESULTS_A_TO_B="${RESULTS_DIR}/frozen_to_ffpe"    # A→B 转换结果

# 模型参数（需与训练时一致）
IMAGE_SIZE=256
NUM_CHANNELS=128
NUM_RES_BLOCKS=2
NUM_HEADS=4
ATTENTION_RESOLUTIONS="16,8"
DIFFUSION_STEPS=1000
NOISE_SCHEDULE="linear"

# 采样参数
BATCH_SIZE=1                # 测试批次大小
NUM_SAMPLES=10              # 测试图像数量

# GPU 设置
export CUDA_VISIBLE_DEVICES=0

# 创建结果目录
mkdir -p ${RESULTS_A_TO_B}

echo "=========================================="
echo "DDIB Image Translation Test (10 images)"
echo "=========================================="
echo "Source Model: ${MODEL_A_PATH}"
echo "Target Model: ${MODEL_B_PATH}"
echo "Test Data:    ${TEST_A_DIR}"
echo "Results Dir:  ${RESULTS_A_TO_B}"
echo "Num Samples:  ${NUM_SAMPLES}"
echo "=========================================="
echo ""

# Frozen → FFPE 转换 (A→B)
python scripts/image_translate.py \
  --source_dir ${TEST_A_DIR} \
  --target_dir ${DATA_ROOT}/testB \
  --source_model_path ${MODEL_A_PATH} \
  --target_model_path ${MODEL_B_PATH} \
  --output_dir ${RESULTS_A_TO_B} \
  --image_size ${IMAGE_SIZE} \
  --num_channels ${NUM_CHANNELS} \
  --num_res_blocks ${NUM_RES_BLOCKS} \
  --num_heads ${NUM_HEADS} \
  --attention_resolutions ${ATTENTION_RESOLUTIONS} \
  --diffusion_steps ${DIFFUSION_STEPS} \
  --noise_schedule ${NOISE_SCHEDULE} \
  --batch_size ${BATCH_SIZE} \
  --num_samples ${NUM_SAMPLES} \
  --in_channels 3 \
  --learn_sigma False \
  --use_scale_shift_norm True

echo ""
echo "=========================================="
echo "Translation Completed!"
echo "Results saved to: ${RESULTS_A_TO_B}"
echo "=========================================="
