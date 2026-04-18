#!/bin/bash

# StarGAN 数据准备脚本
# 将 trainA/trainB 格式转换为 StarGAN 需要的分类文件夹格式

# 激活环境
cd /media/share/HDD_16T_1/Baseline/stargan
if [[ "$CONDA_DEFAULT_ENV" != "stargan" ]]; then
    conda activate stargan
fi

# 原始数据路径
SOURCE_DIR="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"

# 目标数据路径
TARGET_DIR="./data/medical"

echo "=========================================="
echo "Preparing data for StarGAN"
echo "=========================================="
echo "Source:  ${SOURCE_DIR}"
echo "Target: ${TARGET_DIR}"
echo ""

# 创建目录结构
mkdir -p ${TARGET_DIR}/train/frozen
mkdir -p ${TARGET_DIR}/train/ffpe
mkdir -p ${TARGET_DIR}/test/frozen
mkdir -p ${TARGET_DIR}/test/ffpe

# 链接文件
echo "Linking training images..."
# 使用软链接节省空间（或用 cp 复制）
ln -sf ${SOURCE_DIR}/trainA/* ${TARGET_DIR}/train/frozen/
ln -sf ${SOURCE_DIR}/trainB/* ${TARGET_DIR}/train/ffpe/

echo "Copying/linking test images..."
ln -sf ${SOURCE_DIR}/testA/* ${TARGET_DIR}/test/frozen/
ln -sf ${SOURCE_DIR}/testB/* ${TARGET_DIR}/test/ffpe/

# 统计图像数量
TRAIN_FROZEN=$(ls ${TARGET_DIR}/train/frozen/ | wc -l)
TRAIN_FFPE=$(ls ${TARGET_DIR}/train/ffpe/ | wc -l)
TEST_FROZEN=$(ls ${TARGET_DIR}/test/frozen/ | wc -l)
TEST_FFPE=$(ls ${TARGET_DIR}/test/ffpe/ | wc -l)

echo ""
echo "Data Preparation Completed!"
echo "Training set:"
echo "  - Frozen: ${TRAIN_FROZEN} images"
echo "  - FFPE:    ${TRAIN_FFPE} images"
echo "Testing set:"
echo "  - Frozen: ${TEST_FROZEN} images"
echo "  - FFPE:   ${TEST_FFPE} images"
echo ""