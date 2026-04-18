#!/bin/bash
# ContourDiff 数据预处理脚本
# 从 Frozen (trainA/valA) 到 FFPE (trainB/valB) 的域转换
cd /media/share/HDD_16T_1/Baseline/ContourDiff
if [[ "$CONDA_DEFAULT_ENV" != "ContourDiff" ]]; then
    conda activate ContourDiff
fi
DATA_DIRECTORY="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"

# 预处理 trainA (Frozen - 输入域)
echo "Processing trainA (Frozen - Input Domain)..."
python preprocess.py \
  --data_directory ${DATA_DIRECTORY} \
  --domain_img_folder trainA \
  --domain_contour_folder trainA_contours \
  --domain_meta_path trainA_meta. csv \
  --remove_artifact \
  --min_size 8000 \
  --area_threshold 3000 \
  --low_threshold 80 \
  --high_threshold 150 \
  --kernel_size 3

echo "trainA preprocessing completed!"
echo ""

# 预处理 trainB (FFPE - 输出域)
echo "Processing trainB (FFPE - Output Domain)..."
python preprocess.py \
  --data_directory ${DATA_DIRECTORY} \
  --domain_img_folder trainB \
  --domain_contour_folder trainB_contours \
  --domain_meta_path trainB_meta.csv \
  --remove_artifact \
  --min_size 8000 \
  --area_threshold 3000 \
  --low_threshold 80 \
  --high_threshold 150 \
  --kernel_size 3

echo "trainB preprocessing completed!"
echo ""

# 预处理 valA (Frozen - 验证集)
echo "Processing valA (Frozen - Validation)..."
python preprocess.py \
  --data_directory ${DATA_DIRECTORY} \
  --domain_img_folder valA \
  --domain_contour_folder valA_contours \
  --domain_meta_path valA_meta.csv \
  --remove_artifact \
  --min_size 8000 \
  --area_threshold 3000 \
  --low_threshold 80 \
  --high_threshold 150 \
  --kernel_size 3

echo "valA preprocessing completed!"
echo ""

# 预处理 valB (FFPE - 验证集)
echo "Processing valB (FFPE - Validation)..."
python preprocess.py \
  --data_directory ${DATA_DIRECTORY} \
  --domain_img_folder valB \
  --domain_contour_folder valB_contours \
  --domain_meta_path valB_meta.csv \
  --remove_artifact \
  --min_size 8000 \
  --area_threshold 3000 \
  --low_threshold 80 \
  --high_threshold 150 \
  --kernel_size 3

echo "valB preprocessing completed!"
echo ""
echo "All preprocessing completed!"
echo "Next step: Run train.sh to train the model"