#!/bin/bash
# StarGAN 训练脚本
# Frozen (类别 0) ↔ FFPE (类别 1) 转换

# 激活环境
cd /media/share/HDD_16T_1/Baseline/stargan
if [[ "$CONDA_DEFAULT_ENV" != "stargan" ]]; then
    conda activate stargan
fi



# 数据路径
DATA_DIR="./data/medical/train"  

# 模型保存路径
EXPERIMENT_NAME="frozen_ffpe_stargan"
SAMPLE_DIR="${EXPERIMENT_NAME}/samples"
LOG_DIR="${EXPERIMENT_NAME}/logs"
MODEL_SAVE_DIR="${EXPERIMENT_NAME}/models"
RESULT_DIR="${EXPERIMENT_NAME}/results"

# 模型参数
C_DIM=2                    # 域的数量:  frozen(0) + ffpe(1) = 2
IMAGE_SIZE=256             # 图像大小
CROP_SIZE=256              # 裁剪大小（RaFD 模式）
G_CONV_DIM=64              # 生成器通道数
D_CONV_DIM=64              # 判别器通道数
G_REPEAT_NUM=6             # 生成器残差块数量
D_REPEAT_NUM=6             # 判别器层数

# 训练参数
BATCH_SIZE=16              # 批次大小（根据 GPU 显存调整）
NUM_ITERS=200000           # 总迭代次数
NUM_ITERS_DECAY=100000     # 学习率衰减迭代次数
G_LR=0.0001                # 生成器学习率
D_LR=0.0001                # 判别器学习率
N_CRITIC=5                 # 每训练 5 次判别器训练 1 次生成器
BETA1=0.5                  # Adam beta1
BETA2=0.999                # Adam beta2

# 损失权重
LAMBDA_CLS=1               # 分类损失权重
LAMBDA_REC=10              # 重建损失权重
LAMBDA_GP=10               # 梯度惩罚权重

# 日志和保存频率
LOG_STEP=10                # 每隔多少步打印日志
SAMPLE_STEP=1000           # 每隔多少步保存样本
MODEL_SAVE_STEP=10000      # 每隔多少步保存模型

# 其他设置
NUM_WORKERS=4              # 数据加载线程数
USE_TENSORBOARD=True       # 是否使用 TensorBoard

# GPU 设置
export CUDA_VISIBLE_DEVICES=0




echo "Training StarGAN for Frozen ↔ FFPE"
echo "Data Directory: ${DATA_DIR}"
echo "Experiment Name: ${EXPERIMENT_NAME}"
echo "Image Size: ${IMAGE_SIZE}"
echo "Batch Size: ${BATCH_SIZE}"
echo "Number of Domains: ${C_DIM} (Frozen, FFPE)"
echo "Total Iterations: ${NUM_ITERS}"
echo ""


mkdir -p ${SAMPLE_DIR}
mkdir -p ${LOG_DIR}
mkdir -p ${MODEL_SAVE_DIR}
mkdir -p ${RESULT_DIR}

# 训练命令
python main.py \
  --mode train \
  --dataset RaFD \
  --rafd_image_dir ${DATA_DIR} \
  --rafd_crop_size ${CROP_SIZE} \
  --image_size ${IMAGE_SIZE} \
  --c_dim ${C_DIM} \
  --sample_dir ${SAMPLE_DIR} \
  --log_dir ${LOG_DIR} \
  --model_save_dir ${MODEL_SAVE_DIR} \
  --result_dir ${RESULT_DIR} \
  --g_conv_dim ${G_CONV_DIM} \
  --d_conv_dim ${D_CONV_DIM} \
  --g_repeat_num ${G_REPEAT_NUM} \
  --d_repeat_num ${D_REPEAT_NUM} \
  --lambda_cls ${LAMBDA_CLS} \
  --lambda_rec ${LAMBDA_REC} \
  --lambda_gp ${LAMBDA_GP} \
  --batch_size ${BATCH_SIZE} \
  --num_iters ${NUM_ITERS} \
  --num_iters_decay ${NUM_ITERS_DECAY} \
  --g_lr ${G_LR} \
  --d_lr ${D_LR} \
  --n_critic ${N_CRITIC} \
  --beta1 ${BETA1} \
  --beta2 ${BETA2} \
  --num_workers ${NUM_WORKERS} \
  --log_step ${LOG_STEP} \
  --sample_step ${SAMPLE_STEP} \
  --model_save_step ${MODEL_SAVE_STEP}

echo ""
echo "Training Completed!"
echo "Models saved to: ${MODEL_SAVE_DIR}"
echo "Samples saved to: ${SAMPLE_DIR}"
echo "Logs saved to: ${LOG_DIR}"
echo ""
echo "To resume training, add:  --resume_iters <iteration_number>"
echo "To test the model, run: bash test_stargan.sh"