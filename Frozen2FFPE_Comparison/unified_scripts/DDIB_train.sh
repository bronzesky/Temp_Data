#!/usr/bin/env bash
# DDIB 训练脚本 - 20 epochs, 1000 张图片

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib
eval "$(conda shell.bash hook)"
conda activate ddib

# 添加guided_diffusion到Python路径
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"

# DDIB使用scripts/image_train.py进行训练
python scripts/image_train.py \
  --data_dir /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/A \
  --save_dir ./experiments/luad-ddib-1000 \
  --image_size 256 \
  --num_channels 128 \
  --num_res_blocks 2 \
  --batch_size 1 \
  --num_train_epochs 20 \
  --save_interval 5000
