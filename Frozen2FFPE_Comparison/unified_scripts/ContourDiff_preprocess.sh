#!/usr/bin/env bash
# ContourDiff 预处理脚本 - 提取轮廓
# 注意: ContourDiff 需要先创建环境

# 检查环境是否存在
if ! conda env list | grep -q "contourdiff"; then
    echo "创建 ContourDiff 环境..."
    cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
    conda env create -f environment.yml -n contourdiff
fi

conda activate contourdiff

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff

# 预处理 A 域 (Frozen)
python preprocess.py \
  --data_directory /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified \
  --domain_img_folder train/A \
  --domain_contour_folder train/A_contours \
  --domain_meta_path train/A_meta.csv

# 预处理 B 域 (FFPE)
python preprocess.py \
  --data_directory /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified \
  --domain_img_folder train/B \
  --domain_contour_folder train/B_contours \
  --domain_meta_path train/B_meta.csv

# 预处理测试集 A
python preprocess.py \
  --data_directory /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified \
  --domain_img_folder test/A \
  --domain_contour_folder test/A_contours \
  --domain_meta_path test/A_meta.csv

echo "ContourDiff 预处理完成"
