#!/bin/bash

# ContourDiff 图像转换脚本
# 将 Frozen (A域) 图像转换为 FFPE (B域) 风格
cd /media/share/HDD_16T_1/Baseline/ContourDiff
if [[ "$CONDA_DEFAULT_ENV" != "ContourDiff" ]]; then
    conda activate ContourDiff
fi
# 数据路径配置
DATA_DIRECTORY="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
OUTPUT_DIR="/media/share/HDD_16T_1/AIFFPE/ContourDiff_results/Frozen_to_FFPE"
TRANSLATING_FOLDER_NAME="${OUTPUT_DIR}/translated_images"

# 域名称
INPUT_DOMAIN="Frozen"   # 要转换的域 (Frozen)
OUTPUT_DOMAIN="FFPE"    # 目标域 (FFPE)

# 输入数据配置 (转换 valA 的图像)
INPUT_DOMAIN_CONTOUR_FOLDER="valA_contours"  # 使用验证集的轮廓
INPUT_DOMAIN_META_PATH="valA_meta.csv"       # 使用验证集的元数据

# 模型配置
SELECTED_EPOCH=600  # 选择要使用的模型 epoch（可以根据训练结果调整）
DENOISE_STEP=50     # DDIM 去噪步数
IMG_SIZE=256
BATCH_SIZE=1

# GPU 配置
DEVICE="cuda: 0"
export CUDA_VISIBLE_DEVICES=0

# 并行处理配置（如果数据量大，可以分多个进程处理）
NUM_PARTITION=1  # 总分区数
PARTITION=0      # 当前处理的分区 (0 到 NUM_PARTITION-1)

# Volume-based translation 配置
# 如果你的 meta CSV 中有 volume 和 slice 列信息，可以启用 --by_volume
# 否则注释掉 BY_VOLUME_FLAG 和相关参数
BY_VOLUME_FLAG=""  # 留空表示不使用 volume-based translation
# BY_VOLUME_FLAG="--by_volume"  # 取消注释以启用
VOLUME_SPECIFIER="volume"  # CSV 中表示体积的列名
SLICE_SPECIFIER="slice"    # CSV 中表示切片编号的列名

echo "=========================================="
echo "Starting ContourDiff Translation"
echo "=========================================="
echo "Input Domain:  ${INPUT_DOMAIN} (Frozen)"
echo "Output Domain: ${OUTPUT_DOMAIN} (FFPE)"
echo "Data Directory: ${DATA_DIRECTORY}"
echo "Model Directory: ${OUTPUT_DIR}"
echo "Translation Output:  ${TRANSLATING_FOLDER_NAME}"
echo "Selected Epoch: ${SELECTED_EPOCH}"
echo "Device: ${DEVICE}"
echo "=========================================="
echo ""

# 创建输出目录
mkdir -p ${TRANSLATING_FOLDER_NAME}

# 执行图像转换
if [ -z "${BY_VOLUME_FLAG}" ]; then
  # 2D translation (不使用 volume-based 模式)
  echo "Running 2D translation (slice-by-slice)..."
  python translation_2d.py \
    --input_domain ${INPUT_DOMAIN} \
    --output_domain ${OUTPUT_DOMAIN} \
    --data_directory ${DATA_DIRECTORY} \
    --input_domain_contour_folder ${INPUT_DOMAIN_CONTOUR_FOLDER} \
    --input_domain_meta_path ${INPUT_DOMAIN_META_PATH} \
    --selected_epoch ${SELECTED_EPOCH} \
    --translating_folder_name ${TRANSLATING_FOLDER_NAME} \
    --device ${DEVICE} \
    --num_partition ${NUM_PARTITION} \
    --partition ${PARTITION} \
    --denoise_step ${DENOISE_STEP} \
    --img_size ${IMG_SIZE} \
    --eval_batch_size ${BATCH_SIZE} \
    --model_type ddim \
    --contour_channel_mode single
else
  # Volume-based translation (需要 meta CSV 中有 volume 和 slice 信息)
  echo "Running volume-based translation..."
  python translation_2d. py \
    --input_domain ${INPUT_DOMAIN} \
    --output_domain ${OUTPUT_DOMAIN} \
    --data_directory ${DATA_DIRECTORY} \
    --input_domain_contour_folder ${INPUT_DOMAIN_CONTOUR_FOLDER} \
    --input_domain_meta_path ${INPUT_DOMAIN_META_PATH} \
    --selected_epoch ${SELECTED_EPOCH} \
    --translating_folder_name ${TRANSLATING_FOLDER_NAME} \
    --device ${DEVICE} \
    --num_partition ${NUM_PARTITION} \
    --partition ${PARTITION} \
    --denoise_step ${DENOISE_STEP} \
    --img_size ${IMG_SIZE} \
    --eval_batch_size ${BATCH_SIZE} \
    --model_type ddim \
    --contour_channel_mode single \
    --by_volume \
    --volume_specifier ${VOLUME_SPECIFIER} \
    --slice_specifier ${SLICE_SPECIFIER} \
    --num_copy 1
fi

echo ""
echo "Translation completed!"
echo "Translated images saved to: ${TRANSLATING_FOLDER_NAME}"
echo ""