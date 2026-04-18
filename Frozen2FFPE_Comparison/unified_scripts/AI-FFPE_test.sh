#!/usr/bin/env bash
# AI-FFPE 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/AI-FFPE
eval "$(conda shell.bash hook)"
conda activate AIFFPE

python test.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test \
  --name luad-aiffpe-1000 \
  --CUT_mode CUT \
  --phase test \
  --epoch latest \
  --num_test 200
