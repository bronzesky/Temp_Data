#!/usr/bin/env bash
# CycleGAN 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/CycleGAN
eval "$(conda shell.bash hook)"
conda activate cyclegan

python test.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test \
  --name luad-cyclegan-1000 \
  --model cycle_gan \
  --phase test \
  --epoch latest \
  --num_test 200
