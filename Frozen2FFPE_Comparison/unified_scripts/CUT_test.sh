#!/usr/bin/env bash
# CUT 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/contrastive-unpaired-translation
eval "$(conda shell.bash hook)"
conda activate CUT

# 创建临时符号链接，让测试数据目录也包含 trainA/trainB
TEST_DIR="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test"
TRAIN_DIR="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train"

# 如果 test 目录下没有 trainA/trainB，创建符号链接指向 train 目录
if [ ! -e "$TEST_DIR/trainA" ]; then
  ln -sf "$TRAIN_DIR/trainA" "$TEST_DIR/trainA"
fi
if [ ! -e "$TEST_DIR/trainB" ]; then
  ln -sf "$TRAIN_DIR/trainB" "$TEST_DIR/trainB"
fi

python test.py \
  --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test \
  --name luad-cut-1000 \
  --CUT_mode CUT \
  --phase test \
  --epoch latest \
  --num_test 200
