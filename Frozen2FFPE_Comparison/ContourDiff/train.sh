#!/bin/bash

# ContourDiff 训练脚本
# 从 Frozen (A域) 到 FFPE (B域) 的域转换
cd /media/share/HDD_16T_1/Baseline/ContourDiff
conda activate ContourDiff
# 数据路径配置
DATA_DIRECTORY="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
OUTPUT_DIR="/media/share/HDD_16T_1/AIFFPE/ContourDiff_results/Frozen_to_FFPE"

# 域名称
INPUT_DOMAIN="Frozen"   # A域:  Frozen
OUTPUT_DOMAIN="FFPE"    # B域: FFPE

# 数据文件夹
INPUT_DOMAIN_IMG_FOLDER="trainA"              # Frozen 训练图像
INPUT_DOMAIN_CONTOUR_FOLDER="trainA_contours" # Frozen 训练轮廓
OUTPUT_DOMAIN_IMG_FOLDER="trainB"             # FFPE 训练图像
OUTPUT_DOMAIN_CONTOUR_FOLDER="trainB_contours" # FFPE 训练轮廓

# Meta 文件路径
INPUT_DOMAIN_META_PATH="trainA_meta.csv"   # Frozen 元数据（用于验证）
OUTPUT_DOMAIN_META_PATH="trainB_meta.csv"  # FFPE 元数据（用于训练）

# 训练参数
BATCH_SIZE=4
NUM_EPOCHS=600
IMG_SIZE=256
LEARNING_RATE=1e-4
SAVE_EPOCHS=20

# Near-guided 参数（如果不需要相邻切片引导，可以注释掉 --near_guided 和 --near_guided_ratio）
NEAR_GUIDED_RATIO=0.5

# GPU 配置
export CUDA_VISIBLE_DEVICES=0,1,2

echo "=========================================="
echo "Starting ContourDiff Training"
echo "=========================================="
echo "Input Domain:   ${INPUT_DOMAIN} (Frozen)"
echo "Output Domain:  ${OUTPUT_DOMAIN} (FFPE)"
echo "Data Directory: ${DATA_DIRECTORY}"
echo "Output Directory: ${OUTPUT_DIR}"
echo "Batch Size:  ${BATCH_SIZE}"
echo "Epochs: ${NUM_EPOCHS}"
echo "=========================================="
echo ""

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 开始训练
python3 train.py \
  --input_domain ${INPUT_DOMAIN} \
  --output_domain ${OUTPUT_DOMAIN} \
  --data_directory ${DATA_DIRECTORY} \
  --input_domain_img_folder ${INPUT_DOMAIN_IMG_FOLDER} \
  --input_domain_contour_folder ${INPUT_DOMAIN_CONTOUR_FOLDER} \
  --output_domain_img_folder ${OUTPUT_DOMAIN_IMG_FOLDER} \
  --output_domain_contour_folder ${OUTPUT_DOMAIN_CONTOUR_FOLDER} \
  --input_domain_meta_path ${INPUT_DOMAIN_META_PATH} \
  --output_domain_meta_path ${OUTPUT_DOMAIN_META_PATH} \
  --output_dir ${OUTPUT_DIR} \
  --train_batch_size ${BATCH_SIZE} \
  --num_epochs ${NUM_EPOCHS} \
  --img_size ${IMG_SIZE} \
  --learning_rate ${LEARNING_RATE} \
  --save_image_epochs ${SAVE_EPOCHS} \
  --save_model_epochs ${SAVE_EPOCHS} \
  --contour_guided \
  --near_guided \
  --near_guided_ratio ${NEAR_GUIDED_RATIO}

echo ""
echo "Training completed!"
echo "Model checkpoints saved to:  ${OUTPUT_DIR}"
echo ""
echo "Next step: Run translation. sh to translate images"