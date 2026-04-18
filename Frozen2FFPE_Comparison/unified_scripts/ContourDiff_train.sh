#!/usr/bin/env bash
# ContourDiff 训练脚本 - 20 epochs, 1000 张图片

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
eval "$(conda shell.bash hook)"
conda activate contourdiff

# 禁用flash attention以避免兼容性问题
export DIFFUSERS_ATTENTION_BACKEND=xformers

python train.py \
  --input_domain frozen \
  --output_domain ffpe \
  --data_directory /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified \
  --input_domain_img_folder train/A \
  --input_domain_contour_folder train/A_contours \
  --output_domain_img_folder train/B \
  --output_domain_contour_folder train/B_contours \
  --input_domain_meta_path train/A_meta.csv \
  --output_domain_meta_path train/B_meta.csv \
  --output_dir ./checkpoints/luad-contourdiff-1000 \
  --contour_guided \
  --num_epochs 20 \
  --train_batch_size 1
