#!/usr/bin/env bash
# UNSB 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/UNSB
eval "$(conda shell.bash hook)"
conda activate UNSB

python test.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test \
  --name luad-unsb-1000 \
  --phase test \
  --epoch latest \
  --num_test 200
