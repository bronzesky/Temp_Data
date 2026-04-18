#!/usr/bin/env bash
# UNSB 训练脚本 - 20 epochs, 1000 张图片

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/UNSB
source activate UNSB

python train.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train \
  --name luad-unsb-1000 \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --n_epochs 20 \
  --save_epoch_freq 5
