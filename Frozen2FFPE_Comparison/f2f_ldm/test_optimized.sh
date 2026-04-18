#!/bin/bash

# F2F-LDM优化测试脚本 - 解决显存问题
# 使用最新的checkpoint-16000

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm

# 设置环境变量减少显存占用
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
export CUDA_LAUNCH_BLOCKING=0

# 测试数据路径
INPUT_PATH="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test/A"
OUTPUT_PATH="./test_results"

# 使用最新的checkpoint
LORA_PATH="./checkpoints/luad-f2fldm-1000_lorarank=8/checkpoint-16000"

# 如果checkpoint-16000不存在，使用checkpoint-15000
if [ ! -d "$LORA_PATH" ]; then
    echo "checkpoint-16000 not found, using checkpoint-15000"
    LORA_PATH="./checkpoints/luad-f2fldm-1000_lorarank=8/checkpoint-15000"
fi

# 优化参数：
# - 降低分辨率到512避免OOM
# - 减少guidance_scale
# - 使用较小的high_noise_frac
CUDA_VISIBLE_DEVICES=0 python run.py \
    --input_path="$INPUT_PATH" \
    --output_path="$OUTPUT_PATH" \
    --sd_model_id="stabilityai/stable-diffusion-xl-base-1.0" \
    --lora_model_path="$LORA_PATH" \
    --high_noise_frac=0.4 \
    --target_resolution=512 \
    --unet_addition_embed_type="text_latent_addembeddingft" \
    --unet_add_embedding_input=4096 \
    --unet_add_embedding_output=1280 \
    --guidance_scale=8.0 \
    --feat_model_name="DINO" \
    --et_model_name="cyclegan" \
    --et_model_path="embedding_translation/checkpoints/et_cyclegan.ckpt" \
    --reg="l0" \
    --et_weight=0.25 \
    --max_samples=10

echo "F2F-LDM优化测试完成！"
echo "输出目录: $OUTPUT_PATH"
