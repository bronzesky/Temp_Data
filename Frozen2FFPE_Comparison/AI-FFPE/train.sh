#!/usr/bin/env bash

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/AI-FFPE
conda activate AIFFPE

CUDA_VISIBLE_DEVICES=3 python train.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset \
  --name lusc-aiffpe \
  --CUT_mode CUT \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --preprocess resize_and_crop
