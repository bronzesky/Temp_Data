#!/bin/bash

# StarGAN 测试脚本
# 测试 Frozen ↔ FFPE 转换

# 激活环境
cd /media/share/HDD_16T_1/Baseline/stargan
if [[ "$CONDA_DEFAULT_ENV" != "stargan" ]]; then
    conda activate stargan
fi



# 数据路径
TEST_DATA_DIR="./data/medical/test"  # 包含 frozen/ 和 ffpe/ 子文件夹

# 模型路径（与训练时一致）
EXPERIMENT_NAME="frozen_ffpe_stargan"
MODEL_SAVE_DIR="${EXPERIMENT_NAME}/models"
RESULT_DIR="${EXPERIMENT_NAME}/results"

# 模型参数（必须与训练时一致）
C_DIM=2
IMAGE_SIZE=256
CROP_SIZE=256
G_CONV_DIM=64
D_CONV_DIM=64
G_REPEAT_NUM=6
D_REPEAT_NUM=6

# 测试参数
TEST_ITERS=200000          # 使用哪个迭代的模型（latest 或具体数字）
BATCH_SIZE=1               # 测试批次大小（通常为1）
NUM_WORKERS=1

# GPU 设置
export CUDA_VISIBLE_DEVICES=0


# 选择测试模式
TEST_MODE="both"  # both | frozen_only | ffpe_only

echo "Testing StarGAN for Frozen ↔ FFPE"
echo "Test Data:  ${TEST_DATA_DIR}"
echo "Model: ${MODEL_SAVE_DIR}/${TEST_ITERS}-G. ckpt"
echo "Results Dir: ${RESULT_DIR}"
echo "Test Mode: ${TEST_MODE}"
echo ""

# 创建结果目录
mkdir -p ${RESULT_DIR}

if [ "${TEST_MODE}" == "both" ] || [ "${TEST_MODE}" == "frozen_only" ]; then
    echo "Testing:  Frozen → FFPE and FFPE → Frozen"
    python main.py \
      --mode test \
      --dataset RaFD \
      --rafd_image_dir ${TEST_DATA_DIR} \
      --rafd_crop_size ${CROP_SIZE} \
      --image_size ${IMAGE_SIZE} \
      --c_dim ${C_DIM} \
      --model_save_dir ${MODEL_SAVE_DIR} \
      --result_dir ${RESULT_DIR} \
      --g_conv_dim ${G_CONV_DIM} \
      --d_conv_dim ${D_CONV_DIM} \
      --g_repeat_num ${G_REPEAT_NUM} \
      --d_repeat_num ${D_REPEAT_NUM} \
      --test_iters ${TEST_ITERS} \
      --batch_size ${BATCH_SIZE} \
      --num_workers ${NUM_WORKERS}
fi

echo ""
echo "Testing Completed!"
echo "Results saved to:  ${RESULT_DIR}"
echo ""
echo "Result images:"
ls -lh ${RESULT_DIR}/*. jpg | head -10
echo ""