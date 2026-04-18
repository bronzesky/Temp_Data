#!/usr/bin/env bash
# CycleGAN 训练脚本 - 20 epochs, 1000 张图片

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/CycleGAN
source activate cyclegan

python train.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train \
  --name luad-cyclegan-1000 \
  --model cycle_gan \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --n_epochs 10 \
  --n_epochs_decay 10 \
  --save_epoch_freq 5
