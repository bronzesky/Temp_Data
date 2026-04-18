#!/bin/bash

# DDIB 测试脚本 - 生成10张图片（使用简化版脚本）

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib

# 激活 conda 环境
if [[ "$CONDA_DEFAULT_ENV" != "ddib" ]]; then
    source ~/miniconda3/etc/profile.d/conda.sh
    conda activate ddib
fi

# 数据路径
TEST_A_DIR="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset/testA"

# 模型路径 - 使用训练好的checkpoint
MODEL_A_PATH="./experiments/luad-ddib-1000/frozen_model/model030000.pt"
MODEL_B_PATH="./experiments/luad-ddib-1000/ffpe_model/model030000.pt"

# 结果保存路径
RESULTS_DIR="./results/test_10_simple"

# 模型参数
IMAGE_SIZE=256
NUM_CHANNELS=128
NUM_RES_BLOCKS=2
NUM_HEADS=4
ATTENTION_RESOLUTIONS="16,8"
DIFFUSION_STEPS=1000
NOISE_SCHEDULE="linear"

# GPU 设置
export CUDA_VISIBLE_DEVICES=0

# 创建结果目录
mkdir -p ${RESULTS_DIR}

echo "=========================================="
echo "DDIB Image Translation Test (10 images)"
echo "=========================================="
echo "Source Model: ${MODEL_A_PATH}"
echo "Target Model: ${MODEL_B_PATH}"
echo "Test Data:    ${TEST_A_DIR}"
echo "Results Dir:  ${RESULTS_DIR}"
echo "=========================================="
echo ""

# Frozen → FFPE 转换
python scripts/image_translation.py \
  --source_model ${MODEL_A_PATH} \
  --target_model ${MODEL_B_PATH} \
  --test_dir ${TEST_A_DIR} \
  --output_dir ${RESULTS_DIR} \
  --image_size ${IMAGE_SIZE} \
  --num_channels ${NUM_CHANNELS} \
  --num_res_blocks ${NUM_RES_BLOCKS} \
  --num_heads ${NUM_HEADS} \
  --attention_resolutions ${ATTENTION_RESOLUTIONS} \
  --diffusion_steps ${DIFFUSION_STEPS} \
  --noise_schedule ${NOISE_SCHEDULE} \
  --batch_size 1 \
  --num_samples 10 \
  --in_channels 3 \
  --learn_sigma False \
  --use_scale_shift_norm True \
  --clip_denoised False

echo ""
echo "=========================================="
echo "Translation Completed!"
echo "Results saved to: ${RESULTS_DIR}"
echo "=========================================="
