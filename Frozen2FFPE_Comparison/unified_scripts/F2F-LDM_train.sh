#!/usr/bin/env bash
# F2F-LDM 训练脚本 - 1000 张图片

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm
if [ -f "/home/rent_user/miniconda3/etc/profile.d/conda.sh" ]; then
  source "/home/rent_user/miniconda3/etc/profile.d/conda.sh"
  conda activate f2fldm
fi

# 确保使用 f2fldm 环境中的 python 和 accelerate
export PATH="/home/rent_user/miniconda3/envs/f2fldm/bin:$PATH"

# 注意: F2F-LDM 基于 SDXL，需要先准备数据集格式
python -m accelerate.commands.launch train.py \
  --pretrained_model_name_or_path="stabilityai/stable-diffusion-xl-base-1.0" \
  --dataset_dir="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train" \
  --train_data_dir="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/metadata.csv" \
  --caption_column="text" \
  --resolution=512 \
  --random_flip \
  --center_crop \
  --train_batch_size=1 \
  --rank=8 \
  --max_train_steps=16000 \
  --checkpointing_steps=1000 \
  --learning_rate=1e-04 \
  --lr_scheduler="constant" \
  --lr_warmup_steps=0 \
  --seed=42 \
  --output_dir="./checkpoints/luad-f2fldm-1000" \
  --train_text_encoder \
  --disable_crop_top_lefts \
  --unet_addition_embed_type="text_latent_addembeddingft"
