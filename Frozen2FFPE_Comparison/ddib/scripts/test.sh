#!/bin/bash

# DDIB 测试脚本
# 使用训练好的两个扩散模型进行图像转换

# 激活 conda 环境
cd /media/share/HDD_16T_1/Baseline/ddib
if [[ "$CONDA_DEFAULT_ENV" != "ddib" ]]; then
    conda activate ddib
fi


# 数据路径
DATA_ROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
TEST_A_DIR="${DATA_ROOT}/testA"    # Frozen 测试数据
TEST_B_DIR="${DATA_ROOT}/testB"    # FFPE 测试数据

# 模型路径
CHECKPOINT_DIR="./checkpoints"
MODEL_A_PATH="${CHECKPOINT_DIR}/frozen_diffusion/model200000.pt"   # Frozen 模型权重
MODEL_B_PATH="${CHECKPOINT_DIR}/ffpe_diffusion/model200000.pt"     # FFPE 模型权重

# 结果保存路径
RESULTS_DIR="./results"
RESULTS_A_TO_B="${RESULTS_DIR}/frozen_to_ffpe"    # A→B 转换结果
RESULTS_B_TO_A="${RESULTS_DIR}/ffpe_to_frozen"    # B→A 转换结果
RESULTS_CYCLE="${RESULTS_DIR}/cycle_consistency"  # 循环一致性结果

# 模型参数（需与训练时一致）
IMAGE_SIZE=256
NUM_CHANNELS=128
NUM_RES_BLOCKS=2
ATTENTION_RESOLUTIONS="32,16,8"
DIFFUSION_STEPS=1000
NOISE_SCHEDULE="linear"

# 采样参数
DDIM_STEPS=50               # DDIM 采样步数（越少越快，但质量可能下降）
BATCH_SIZE=4                # 测试批次大小
NUM_SAMPLES=100             # 测试图像数量（all 表示全部）
CLIP_DENOISED="False"       # 是否裁剪去噪结果

# GPU 设置
export CUDA_VISIBLE_DEVICES=0

# 创建结果目录
mkdir -p ${RESULTS_A_TO_B}
mkdir -p ${RESULTS_B_TO_A}
mkdir -p ${RESULTS_CYCLE}



# 设置要执行的功能（1=执行，0=跳过）
RUN_A_TO_B=1        # A→B 转换 (Frozen → FFPE)
RUN_B_TO_A=0        # B→A 转换 (FFPE → Frozen)
RUN_CYCLE=1         # 循环一致性测试 (A→B→A)

# Frozen → FFPE 转换 (A→B)

if [ ${RUN_A_TO_B} -eq 1 ]; then
    echo "Translating Frozen (A) → FFPE (B)"
    echo "Source Model: ${MODEL_A_PATH}"
    echo "Target Model:  ${MODEL_B_PATH}"
    echo "Test Data:     ${TEST_A_DIR}"
    echo "Results Dir:  ${RESULTS_A_TO_B}"
    echo "DDIM Steps:   ${DDIM_STEPS}"
    echo ""

    python scripts/image_translation.py \
      --source_model ${MODEL_A_PATH} \
      --target_model ${MODEL_B_PATH} \
      --test_dir ${TEST_A_DIR} \
      --output_dir ${RESULTS_A_TO_B} \
      --image_size ${IMAGE_SIZE} \
      --num_channels ${NUM_CHANNELS} \
      --num_res_blocks ${NUM_RES_BLOCKS} \
      --attention_resolutions ${ATTENTION_RESOLUTIONS} \
      --diffusion_steps ${DIFFUSION_STEPS} \
      --noise_schedule ${NOISE_SCHEDULE} \
      --ddim_steps ${DDIM_STEPS} \
      --batch_size ${BATCH_SIZE} \
      --num_samples ${NUM_SAMPLES} \
      --clip_denoised ${CLIP_DENOISED}

    echo ""
    echo "A→B Translation Completed!"
    echo "Results saved to: ${RESULTS_A_TO_B}"
    echo ""
fi

# FFPE → Frozen 转换 (B→A)

if [ ${RUN_B_TO_A} -eq 1 ]; then
    echo "Translating FFPE (B) → Frozen (A)"
    echo "Source Model: ${MODEL_B_PATH}"
    echo "Target Model: ${MODEL_A_PATH}"
    echo "Test Data:    ${TEST_B_DIR}"
    echo "Results Dir:  ${RESULTS_B_TO_A}"
    echo ""

    python scripts/image_translation.py \
      --source_model ${MODEL_B_PATH} \
      --target_model ${MODEL_A_PATH} \
      --test_dir ${TEST_B_DIR} \
      --output_dir ${RESULTS_B_TO_A} \
      --image_size ${IMAGE_SIZE} \
      --num_channels ${NUM_CHANNELS} \
      --num_res_blocks ${NUM_RES_BLOCKS} \
      --attention_resolutions ${ATTENTION_RESOLUTIONS} \
      --diffusion_steps ${DIFFUSION_STEPS} \
      --noise_schedule ${NOISE_SCHEDULE} \
      --ddim_steps ${DDIM_STEPS} \
      --batch_size ${BATCH_SIZE} \
      --num_samples ${NUM_SAMPLES} \
      --clip_denoised ${CLIP_DENOISED}

    echo ""
    echo "B→A Translation Completed!"
    echo "Results saved to: ${RESULTS_B_TO_A}"
    echo ""
fi

# 循环一致性测试 (A→B→A)

if [ ${RUN_CYCLE} -eq 1 ]; then
    echo "Testing Cycle Consistency (A→B→A)"
    echo "Test Data:    ${TEST_A_DIR}"
    echo "Results Dir:  ${RESULTS_CYCLE}"
    echo ""

    python scripts/image_cycle. py \
      --source_model ${MODEL_A_PATH} \
      --target_model ${MODEL_B_PATH} \
      --test_dir ${TEST_A_DIR} \
      --output_dir ${RESULTS_CYCLE} \
      --image_size ${IMAGE_SIZE} \
      --num_channels ${NUM_CHANNELS} \
      --num_res_blocks ${NUM_RES_BLOCKS} \
      --attention_resolutions ${ATTENTION_RESOLUTIONS} \
      --diffusion_steps ${DIFFUSION_STEPS} \
      --noise_schedule ${NOISE_SCHEDULE} \
      --ddim_steps ${DDIM_STEPS} \
      --batch_size ${BATCH_SIZE} \
      --num_samples ${NUM_SAMPLES}

    echo ""
    echo "Cycle Consistency Test Completed!"
    echo "Results saved to: ${RESULTS_CYCLE}"
    echo ""
fi


echo "All Testing Completed!"
if [ ${RUN_A_TO_B} -eq 1 ]; then
    echo "A→B Results: ${RESULTS_A_TO_B}"
fi
if [ ${RUN_B_TO_A} -eq 1 ]; then
    echo "B→A Results: ${RESULTS_B_TO_A}"
fi
if [ ${RUN_CYCLE} -eq 1 ]; then
    echo "Cycle Results: ${RESULTS_CYCLE}"
fi
echo ""