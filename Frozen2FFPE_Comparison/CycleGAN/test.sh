#!/bin/bash

# CycleGAN 单向测试脚本
# 只测试 Frozen (A域) 到 FFPE (B域) 的转换
cd /media/share/HDD_16T_1/Baseline/CycleGAN
if [[ "$CONDA_DEFAULT_ENV" != "cyclegan" ]]; then
    conda activate cyclegan
fi

# 设置参数
DATAROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
NAME="frozen_to_ffpe_cyclegan"
GPU_IDS="0"
EPOCH="latest"
NUM_TEST="all"
RESULTS_DIR="./results"

# 测试参数
LOAD_SIZE=256
PREPROCESS="none"
NETG="resnet_9blocks"
NORM="instance"
NO_DROPOUT="--no_dropout"

# 选择测试方向
DIRECTION="AtoB"  # AtoB:  trainA→trainB (Frozen→FFPE) | BtoA: trainB→trainA (FFPE→Frozen)

# 根据方向设置 model_suffix
if [ "${DIRECTION}" == "AtoB" ]; then
    MODEL_SUFFIX="_A"  # 使用 G_A 生成器 (A→B)
    TEST_DIR="testA"   # 测试 A 域图像
    echo "Testing direction:  Frozen (A) → FFPE (B)"
else
    MODEL_SUFFIX="_B"  # 使用 G_B 生成器 (B→A)
    TEST_DIR="testB"   # 测试 B 域图像
    echo "Testing direction:  FFPE (B) → Frozen (A)"
fi

echo "=========================================="
echo "Testing CycleGAN (Single Direction)"
echo "=========================================="
echo "Experiment Name: ${NAME}"
echo "Test Data:  ${DATAROOT}/${TEST_DIR}"
echo "Model Epoch: ${EPOCH}"
echo "Model Suffix: ${MODEL_SUFFIX}"
echo "Results Dir: ${RESULTS_DIR}/${NAME}_${DIRECTION}"
echo "=========================================="
echo ""

python test.py \
  --dataroot ${DATAROOT}/${TEST_DIR} \
  --name ${NAME} \
  --model test \
  --gpu_ids ${GPU_IDS} \
  --epoch ${EPOCH} \
  --num_test ${NUM_TEST} \
  --load_size ${LOAD_SIZE} \
  --preprocess ${PREPROCESS} \
  --netG ${NETG} \
  --norm ${NORM} \
  ${NO_DROPOUT} \
  --model_suffix ${MODEL_SUFFIX} \
  --results_dir ${RESULTS_DIR}

echo ""
echo "=========================================="
echo "Testing Completed!"
echo "=========================================="
echo "Results saved to: ${RESULTS_DIR}/${NAME}/${EPOCH}/"