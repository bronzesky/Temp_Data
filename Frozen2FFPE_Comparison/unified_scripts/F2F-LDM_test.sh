#!/usr/bin/env bash
# F2F-LDM 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm
if [ -f "/home/rent_user/miniconda3/etc/profile.d/conda.sh" ]; then
  source "/home/rent_user/miniconda3/etc/profile.d/conda.sh"
  conda activate f2fldm
fi

# 确保使用 f2fldm 环境中的 python
export PATH="/home/rent_user/miniconda3/envs/f2fldm/bin:$PATH"

python run.py \
  --input_path="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test/A" \
  --output_path="./results/luad-f2fldm-1000" \
  --sd_model_id="stabilityai/stable-diffusion-xl-base-1.0" \
  --lora_model_path="./checkpoints/luad-f2fldm-1000_lorarank=8" \
  --high_noise_frac=0.5 \
  --target_resolution=1024 \
  --unet_addition_embed_type="text_latent_addembeddingft" \
  --unet_add_embedding_input=4096 \
  --unet_add_embedding_output=1280 \
  --guidance_scale=12.0 \
  --feat_model_name="DINO" \
  --et_model_name="cyclegan" \
  --et_model_path="embedding_translation/checkpoints/et_cyclegan.ckpt" \
  --reg="l0" \
  --et_weight=0.25
