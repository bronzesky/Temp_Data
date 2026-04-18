#!/bin/bash

# UNSB 训练脚本

# 激活 conda 环境
cd /media/share/HDD_16T_1/Baseline/UNSB
if [[ "$CONDA_DEFAULT_ENV" != "UNSB" ]]; then
    conda activate UNSB
fi



# 数据路径
DATAROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"

# 实验名称
NAME="frozen_ffpe_unsb"

# 模型设置
MODEL="sb"                    # 模型类型:  sb (Schrödinger Bridge)
MODE="sb"                     # 训练模式: sb
DATASET_MODE="unaligned"      # 数据集模式: unaligned (无配对数据)

# GPU 设置
GPU_IDS="0"                   # 使用的 GPU ID

# 图像参数
LOAD_SIZE=286                 # 加载图像大小
CROP_SIZE=256                 # 裁剪图像大小
INPUT_NC=3                    # 输入通道数（RGB）
OUTPUT_NC=3                   # 输出通道数（RGB）
BATCH_SIZE=1                  # 批次大小（根据 GPU 显存调整）
NUM_THREADS=4                 # 数据加载线程数

# 网络架构
NETG="resnet_9blocks"         # 生成器架构:  resnet_9blocks | resnet_6blocks | unet_256
NETD="basic"                  # 判别器架构: basic | n_layers | pixel
NGF=64                        # 生成器第一层通道数
NDF=64                        # 判别器第一层通道数
NORM="instance"               # 归一化类型: instance | batch
INIT_TYPE="normal"            # 权重初始化类型
INIT_GAIN=0.02                # 初始化增益

# 训练参数
N_EPOCHS=100                  # 固定学习率的 epoch 数
N_EPOCHS_DECAY=100            # 学习率线性衰减的 epoch 数
EPOCH_COUNT=1                 # 开始的 epoch 计数
LR=0.0002                     # 学习率
BETA1=0.5                     # Adam 优化器 beta1
BETA2=0.999                   # Adam 优化器 beta2
LR_POLICY="linear"            # 学习率策略:  linear | step | plateau | cosine
LR_DECAY_ITERS=50             # step 策略下的衰减迭代数

# 损失权重
LAMBDA_SB=1.0                 # Schrödinger Bridge 损失权重
LAMBDA_NCE=1.0                # NCE (对比学习) 损失权重
LAMBDA_GAN=1.0                # GAN 损失权重
GAN_MODE="lsgan"              # GAN 目标函数: vanilla | lsgan | wgangp

# 显示和保存设置
DISPLAY_ID=-1                 # Visdom display ID (-1 表示不使用 visdom)
DISPLAY_FREQ=400              # 显示结果的频率
PRINT_FREQ=100                # 打印日志的频率
SAVE_LATEST_FREQ=5000         # 保存最新模型的频率
SAVE_EPOCH_FREQ=10            # 每隔多少 epoch 保存模��
UPDATE_HTML_FREQ=1000         # 更新 HTML 的频率

# 输出目录
CHECKPOINTS_DIR="./checkpoints"
SAMPLE_DIR=".  /results/${NAME}/samples"
LOG_DIR="./results/${NAME}/logs"




echo "Training UNSB for Frozen ↔ FFPE"

echo "Data Root: ${DATAROOT}"
echo "Experiment Name: ${NAME}"
echo "Model: ${MODEL}"
echo "Mode: ${MODE}"
echo "Batch Size: ${BATCH_SIZE}"
echo "Image Size: ${CROP_SIZE}"
echo "GPU IDs: ${GPU_IDS}"
echo "Epochs: ${N_EPOCHS} + ${N_EPOCHS_DECAY}"
echo "Lambda SB: ${LAMBDA_SB}"
echo "Lambda NCE: ${LAMBDA_NCE}"
echo ""


mkdir -p ${CHECKPOINTS_DIR}/${NAME}
mkdir -p ${SAMPLE_DIR}
mkdir -p ${LOG_DIR}

# 训练命令
python train. py \
  --dataroot ${DATAROOT} \
  --name ${NAME} \
  --model ${MODEL} \
  --mode ${MODE} \
  --dataset_mode ${DATASET_MODE} \
  --gpu_ids ${GPU_IDS} \
  --load_size ${LOAD_SIZE} \
  --crop_size ${CROP_SIZE} \
  --input_nc ${INPUT_NC} \
  --output_nc ${OUTPUT_NC} \
  --batch_size ${BATCH_SIZE} \
  --num_threads ${NUM_THREADS} \
  --netG ${NETG} \
  --netD ${NETD} \
  --ngf ${NGF} \
  --ndf ${NDF} \
  --norm ${NORM} \
  --init_type ${INIT_TYPE} \
  --init_gain ${INIT_GAIN} \
  --n_epochs ${N_EPOCHS} \
  --n_epochs_decay ${N_EPOCHS_DECAY} \
  --epoch_count ${EPOCH_COUNT} \
  --lr ${LR} \
  --beta1 ${BETA1} \
  --beta2 ${BETA2} \
  --lr_policy ${LR_POLICY} \
  --lr_decay_iters ${LR_DECAY_ITERS} \
  --lambda_SB ${LAMBDA_SB} \
  --lambda_NCE ${LAMBDA_NCE} \
  --gan_mode ${GAN_MODE} \
  --display_id ${DISPLAY_ID} \
  --display_freq ${DISPLAY_FREQ} \
  --print_freq ${PRINT_FREQ} \
  --save_latest_freq ${SAVE_LATEST_FREQ} \
  --save_epoch_freq ${SAVE_EPOCH_FREQ} \
  --update_html_freq ${UPDATE_HTML_FREQ} \
  --checkpoints_dir ${CHECKPOINTS_DIR}

echo ""
echo "Training Completed!"
echo "Checkpoints saved to: ${CHECKPOINTS_DIR}/${NAME}"
echo "Results saved to: ./results/${NAME}"
echo ""
echo "To continue training, add:  --continue_train"
echo "To test the model, run: bash test_unsb.sh"