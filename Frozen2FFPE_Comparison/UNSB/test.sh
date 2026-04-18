#!/bin/bash

# UNSB 测试脚本
# 测试 Frozen ↔ FFPE 转换

# 激活 conda 环境
cd /media/share/HDD_16T_1/Baseline/UNSB
if [[ "$CONDA_DEFAULT_ENV" != "UNSB" ]]; then
    conda activate UNSB
fi


# 数据路径
DATAROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"

# 实验名称（需与训练时一致）
NAME="frozen_ffpe_unsb"

# 模型设置（需与训练时一致）
MODEL="sb"
MODE="sb"
DATASET_MODE="unaligned"

# GPU 设置
GPU_IDS="0"

# 图像参数（需与训练时一致）
LOAD_SIZE=256                 # 测试时通常不需要 resize
CROP_SIZE=256
INPUT_NC=3
OUTPUT_NC=3
NETG="resnet_9blocks"
NGF=64
NORM="instance"

# 测试参数
EPOCH="latest"                # 使用哪个 epoch 的模型:  latest | best | <数字>
NUM_TEST=500                  # 测试多少张图像
BATCH_SIZE=1                  # 测试批次大小
PHASE="test"                  # 测试阶段: test | val
EVAL=1                        # 是否计算评估指标

# 输出目录
CHECKPOINTS_DIR="./checkpoints"
RESULTS_DIR="./results/${NAME}"


# 选择测试方向
TEST_DIRECTION="AtoB"  # both | AtoB | BtoA


echo "Testing UNSB for Frozen ↔ FFPE"
echo "Data Root: ${DATAROOT}"
echo "Experiment Name: ${NAME}"
echo "Model Epoch: ${EPOCH}"
echo "Test Direction: ${TEST_DIRECTION}"
echo "Num Test: ${NUM_TEST}"
echo "Results Dir: ${RESULTS_DIR}"

echo ""

# 创建结果目录
mkdir -p ${RESULTS_DIR}



if [ "${TEST_DIRECTION}" == "both" ] || [ "${TEST_DIRECTION}" == "AtoB" ]; then
    echo "Testing:  Frozen (A) → FFPE (B)"
    echo ""
    
    python test. py \
      --dataroot ${DATAROOT} \
      --name ${NAME} \
      --model ${MODEL} \
      --mode ${MODE} \
      --dataset_mode ${DATASET_MODE} \
      --gpu_ids ${GPU_IDS} \
      --load_size ${LOAD_SIZE} \
      --crop_size ${CROP_SIZE} \
      --input_nc ${INPUT_NC} \
      --output_nc ${OUTPUT_NC} \
      --netG ${NETG} \
      --ngf ${NGF} \
      --norm ${NORM} \
      --epoch ${EPOCH} \
      --num_test ${NUM_TEST} \
      --batch_size ${BATCH_SIZE} \
      --phase ${PHASE} \
      --eval ${EVAL} \
      --checkpoints_dir ${CHECKPOINTS_DIR} \
      --results_dir ${RESULTS_DIR} \
      --direction AtoB
    
    echo ""
    echo "A→B Testing Completed!"
    echo ""
fi

if [ "${TEST_DIRECTION}" == "both" ] || [ "${TEST_DIRECTION}" == "BtoA" ]; then
    echo "Testing: FFPE (B) → Frozen (A)"
    echo ""
    
    python test.py \
      --dataroot ${DATAROOT} \
      --name ${NAME} \
      --model ${MODEL} \
      --mode ${MODE} \
      --dataset_mode ${DATASET_MODE} \
      --gpu_ids ${GPU_IDS} \
      --load_size ${LOAD_SIZE} \
      --crop_size ${CROP_SIZE} \
      --input_nc ${INPUT_NC} \
      --output_nc ${OUTPUT_NC} \
      --netG ${NETG} \
      --ngf ${NGF} \
      --norm ${NORM} \
      --epoch ${EPOCH} \
      --num_test ${NUM_TEST} \
      --batch_size ${BATCH_SIZE} \
      --phase ${PHASE} \
      --eval ${EVAL} \
      --checkpoints_dir ${CHECKPOINTS_DIR} \
      --results_dir ${RESULTS_DIR} \
      --direction BtoA
    
    echo ""
    echo "B→A Testing Completed!"
    echo ""
fi

echo "All Testing Completed!"
echo "Results saved to: ${RESULTS_DIR}"
echo ""
echo "View results:"
echo "  - Images:  ${RESULTS_DIR}/test_${EPOCH}/images/"
echo "  - HTML:    ${RESULTS_DIR}/test_${EPOCH}/index.html"
echo ""