#!/usr/bin/env bash
# ContourDiff 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
eval "$(conda shell.bash hook)"
conda activate contourdiff

# 禁用flash attention以避免兼容性问题
export DIFFUSERS_ATTENTION_BACKEND=xformers

python translation_2d.py \
  --input_domain frozen \
  --output_domain ffpe \
  --data_directory /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified \
  --input_domain_contour_folder test/A_contours \
  --input_domain_meta_path test/A_meta.csv \
  --output_dir ./checkpoints/luad-contourdiff-1000 \
  --selected_epoch 20 \
  --translating_folder_name ./results/luad-contourdiff-1000 \
  --device cuda:0 \
  --num_copy 1
