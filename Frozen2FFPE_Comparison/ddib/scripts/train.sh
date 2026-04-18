#!/bin/bash

# DDIB 训练脚本
# 分别训练 Frozen (A域) 和 FFPE (B域) 的扩散模型

# 激活 conda 环境
cd /media/share/HDD_16T_1/Baseline/ddib
if [[ "$CONDA_DEFAULT_ENV" != "ddib" ]]; then
    conda activate ddib
fi

# 数据路径
DATA_ROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"
TRAIN_A_DIR="${DATA_ROOT}/trainA"  # Frozen 训练数据
TRAIN_B_DIR="${DATA_ROOT}/trainB"  # FFPE 训练数据

# 模型保存路径
CHECKPOINT_DIR="./checkpoints"
MODEL_A_DIR="${CHECKPOINT_DIR}/frozen_diffusion"    # Frozen 模型保存目录
MODEL_B_DIR="${CHECKPOINT_DIR}/ffpe_diffusion"      # FFPE 模型保存目录

# 训练参数
IMAGE_SIZE=256              # 图像大小
NUM_CHANNELS=128            # UNet 通道数 (128 或 256)
NUM_RES_BLOCKS=2            # 残差块数量
ATTENTION_RESOLUTIONS="32,16,8"  # 注意力分辨率
DIFFUSION_STEPS=1000        # 扩散步数
NOISE_SCHEDULE="linear"     # 噪声调度:  linear | cosine
BATCH_SIZE=8                # 批次大小（根据GPU显存调整）
LR=1e-4                     # 学习率
EMA_RATE="0.9999"           # EMA 率

# 训练设置
NUM_EPOCHS=200000           # 训练迭代次数
SAVE_INTERVAL=10000         # 每隔多少步保存模型
LOG_INTERVAL=100            # 每隔多少步打印日志
RESUME_CHECKPOINT=""        # 恢复训练的检查点路径（留空表示从头开始）

# GPU 设置
export CUDA_VISIBLE_DEVICES=0  # 使用的 GPU

# 训练 Frozen 域模型 (A域)



echo "Training Diffusion Model for Frozen Domain (A)"
echo "Data Directory: ${TRAIN_A_DIR}"
echo "Model Save Path: ${MODEL_A_DIR}"
echo "Image Size: ${IMAGE_SIZE}"
echo "Batch Size: ${BATCH_SIZE}"
echo "Diffusion Steps: ${DIFFUSION_STEPS}"
echo ""

# 设置日志目录
export OPENAI_LOGDIR="${MODEL_A_DIR}"
mkdir -p ${OPENAI_LOGDIR}

# 训练命令
python scripts/image_train.py \
  --data_dir ${TRAIN_A_DIR} \
  --image_size ${IMAGE_SIZE} \
  --num_channels ${NUM_CHANNELS} \
  --num_res_blocks ${NUM_RES_BLOCKS} \
  --attention_resolutions ${ATTENTION_RESOLUTIONS} \
  --diffusion_steps ${DIFFUSION_STEPS} \
  --noise_schedule ${NOISE_SCHEDULE} \
  --lr ${LR} \
  --batch_size ${BATCH_SIZE} \
  --ema_rate ${EMA_RATE} \
  --save_interval ${SAVE_INTERVAL} \
  --log_interval ${LOG_INTERVAL} \
  --use_fp16 False \
  --class_cond False \
  --learn_sigma False

echo ""
echo "Frozen Domain Model Training Completed!"
echo "Model saved to: ${MODEL_A_DIR}"
echo ""


echo "Training Diffusion Model for FFPE Domain (B)"
echo "Data Directory: ${TRAIN_B_DIR}"
echo "Model Save Path: ${MODEL_B_DIR}"
echo ""

# 设置日志目录
export OPENAI_LOGDIR="${MODEL_B_DIR}"
mkdir -p ${OPENAI_LOGDIR}

# 训练命令
python scripts/image_train.py \
  --data_dir ${TRAIN_B_DIR} \
  --image_size ${IMAGE_SIZE} \
  --num_channels ${NUM_CHANNELS} \
  --num_res_blocks ${NUM_RES_BLOCKS} \
  --attention_resolutions ${ATTENTION_RESOLUTIONS} \
  --diffusion_steps ${DIFFUSION_STEPS} \
  --noise_schedule ${NOISE_SCHEDULE} \
  --lr ${LR} \
  --batch_size ${BATCH_SIZE} \
  --ema_rate ${EMA_RATE} \
  --save_interval ${SAVE_INTERVAL} \
  --log_interval ${LOG_INTERVAL} \
  --use_fp16 False \
  --class_cond False \
  --learn_sigma False

echo ""
echo "FFPE Domain Model Training Completed!"
echo "Model saved to:  ${MODEL_B_DIR}"
echo ""

echo "All Training Completed!"
echo "Frozen Model: ${MODEL_A_DIR}/model*. pt"
echo "FFPE Model:    ${MODEL_B_DIR}/model*.pt"
echo ""
echo "Next step: Run test_ddib.sh to perform image translation"