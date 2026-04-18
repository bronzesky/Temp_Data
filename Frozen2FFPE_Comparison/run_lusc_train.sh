#!/usr/bin/env bash
################################################################################
# LUSC数据集训练脚本 - 在GPU 3上运行
# 用法: 在tmux中运行: bash run_lusc_train.sh
################################################################################

set -e  # 遇到错误立即退出

# 配置
export CUDA_VISIBLE_DEVICES=3
DATASET="LUSC"
DATA_ROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset"
BASE_DIR="/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison"
LOG_DIR="${BASE_DIR}/experiment_logs"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

mkdir -p "${LOG_DIR}"

echo "========================================"
echo "LUSC训练任务开始"
echo "GPU: 3"
echo "数据集: ${DATASET}"
echo "开始时间: $(date)"
echo "========================================"

# 记录开始时间
START_TIME=$(date +%s)

################################################################################
# 1. CycleGAN
################################################################################
echo ""
echo "========== [1/7] CycleGAN 训练开始 =========="
cd "${BASE_DIR}/CycleGAN"
source activate cyclegan

python train.py \
  --dataroot "${DATA_ROOT}" \
  --name lusc-cyclegan \
  --model cycle_gan \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --n_epochs 10 \
  --n_epochs_decay 10 \
  --lr 0.0002 \
  --save_epoch_freq 5 \
  2>&1 | tee "${LOG_DIR}/CycleGAN_LUSC_${TIMESTAMP}.log"

echo "✓ CycleGAN 完成"

################################################################################
# 2. CUT
################################################################################
echo ""
echo "========== [2/7] CUT 训练开始 =========="
cd "${BASE_DIR}/contrastive-unpaired-translation"
source activate CUT

python train.py \
  --dataroot "${DATA_ROOT}" \
  --name lusc-cut \
  --CUT_mode CUT \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --n_epochs 10 \
  --n_epochs_decay 10 \
  --lr 0.0002 \
  --save_epoch_freq 5 \
  2>&1 | tee "${LOG_DIR}/CUT_LUSC_${TIMESTAMP}.log"

echo "✓ CUT 完成"

################################################################################
# 3. AI-FFPE
################################################################################
echo ""
echo "========== [3/7] AI-FFPE 训练开始 =========="
cd "${BASE_DIR}/AI-FFPE"
source activate AIFFPE

python train.py \
  --dataroot "${DATA_ROOT}" \
  --name lusc-aiffpe \
  --CUT_mode CUT \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --n_epochs 10 \
  --n_epochs_decay 10 \
  --preprocess resize_and_crop \
  --save_epoch_freq 5 \
  2>&1 | tee "${LOG_DIR}/AI-FFPE_LUSC_${TIMESTAMP}.log"

echo "✓ AI-FFPE 完成"

################################################################################
# 4. DDIB
################################################################################
echo ""
echo "========== [4/7] DDIB 训练开始 =========="
cd "${BASE_DIR}/ddib"
eval "$(conda shell.bash hook)"
conda activate ddib

export PYTHONPATH="${PYTHONPATH}:${BASE_DIR}/ddib"

python scripts/image_train.py \
  --data_dir "${DATA_ROOT}/trainA" \
  --save_dir ./experiments/lusc-ddib \
  --image_size 256 \
  --num_channels 128 \
  --num_res_blocks 2 \
  --batch_size 1 \
  --num_train_epochs 20 \
  --save_interval 5000 \
  2>&1 | tee "${LOG_DIR}/DDIB_LUSC_${TIMESTAMP}.log"

echo "✓ DDIB 完成"

################################################################################
# 5. UNSB
################################################################################
echo ""
echo "========== [5/7] UNSB 训练开始 =========="
cd "${BASE_DIR}/UNSB"
source activate UNSB

python train.py \
  --dataroot "${DATA_ROOT}" \
  --name lusc-unsb \
  --batch_size 1 \
  --load_size 256 \
  --crop_size 256 \
  --n_epochs 20 \
  --save_epoch_freq 5 \
  2>&1 | tee "${LOG_DIR}/UNSB_LUSC_${TIMESTAMP}.log"

echo "✓ UNSB 完成"

################################################################################
# 6. ContourDiff (需要预处理)
################################################################################
echo ""
echo "========== [6/7] ContourDiff 训练开始 =========="
echo "警告: LUSC数据集可能缺少轮廓数据，如果失败请先运行预处理"
cd "${BASE_DIR}/ContourDiff"
eval "$(conda shell.bash hook)"
conda activate contourdiff

export DIFFUSERS_ATTENTION_BACKEND=xformers

# 注意: LUSC数据集可能需要先生成轮廓
python train.py \
  --input_domain frozen \
  --output_domain ffpe \
  --data_directory "${DATA_ROOT}" \
  --input_domain_img_folder trainA \
  --input_domain_contour_folder trainA_contours \
  --output_domain_img_folder trainB \
  --output_domain_contour_folder trainB_contours \
  --input_domain_meta_path trainA_meta.csv \
  --output_domain_meta_path trainB_meta.csv \
  --output_dir ./checkpoints/lusc-contourdiff \
  --contour_guided \
  --num_epochs 20 \
  --train_batch_size 1 \
  2>&1 | tee "${LOG_DIR}/ContourDiff_LUSC_${TIMESTAMP}.log"

echo "✓ ContourDiff 完成"

################################################################################
# 7. F2F-LDM
################################################################################
echo ""
echo "========== [7/7] F2F-LDM 训练开始 =========="
echo "警告: LUSC数据集可能缺少metadata.csv，如果失败请先生成"
cd "${BASE_DIR}/f2f_ldm"
if [ -f "/home/rent_user/miniconda3/etc/profile.d/conda.sh" ]; then
  source "/home/rent_user/miniconda3/etc/profile.d/conda.sh"
  conda activate f2fldm
fi

export PATH="/home/rent_user/miniconda3/envs/f2fldm/bin:$PATH"

# 注意: LUSC数据集可能需要先生成metadata.csv
python -m accelerate.commands.launch train.py \
  --pretrained_model_name_or_path="stabilityai/stable-diffusion-xl-base-1.0" \
  --dataset_dir="${DATA_ROOT}" \
  --train_data_dir="${DATA_ROOT}/metadata.csv" \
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
  --output_dir="./checkpoints/lusc-f2fldm" \
  --train_text_encoder \
  --disable_crop_top_lefts \
  --unet_addition_embed_type="text_latent_addembeddingft" \
  2>&1 | tee "${LOG_DIR}/F2F-LDM_LUSC_${TIMESTAMP}.log"

echo "✓ F2F-LDM 完成"

################################################################################
# 完成
################################################################################
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))

echo ""
echo "========================================"
echo "LUSC训练任务全部完成！"
echo "结束时间: $(date)"
echo "总耗时: ${HOURS}小时${MINUTES}分钟"
echo "========================================"
