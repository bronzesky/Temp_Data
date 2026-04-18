#!/bin/bash

# CycleGAN 训练脚本
# 用于 Frozen (A域) 到 FFPE (B域) 的无配对图像转换
cd /media/share/HDD_16T_1/Baseline/CycleGAN
if [[ "$CONDA_DEFAULT_ENV" != "cyclegan" ]]; then
    conda activate cyclegan
fi

# 设置参数
DATAROOT="/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset"  # 数据根目录
NAME="frozen_to_ffpe_cyclegan"                                   # 实验名称
MODEL="cycle_gan"                                                # 模型类型
GPU_IDS="0"                                                      # 使用的 GPU (多GPU:  "0,1,2,3")
BATCH_SIZE=1                                                     # 批次大小
LOAD_SIZE=286                                                    # 加载图像大小
CROP_SIZE=256                                                    # 裁剪图像大小
N_EPOCHS=100                                                     # 固定学习率的 epoch 数
N_EPOCHS_DECAY=100                                               # 学习率衰减的 epoch 数
SAVE_EPOCH_FREQ=5                                                # 每隔多少 epoch 保存一次模型
DISPLAY_FREQ=400                                                 # 每隔多少 iteration 显示一次结果
PRINT_FREQ=100                                                   # 每隔多少 iteration 打印一次损失

# 可选参数
PREPROCESS="resize_and_crop"     # 预处理方式:  resize_and_crop | crop | scale_width | none
NETG="resnet_9blocks"            # 生成器架构: resnet_9blocks | resnet_6blocks | unet_256 | unet_128
NETD="basic"                     # 判别器架构: basic | n_layers | pixel
NORM="instance"                  # 归一化类型: instance | batch
NO_DROPOUT="--no_dropout"        # 是否使用 dropout (如果需要 dropout, 删除这一行)
LAMBDA_A=10.0                    # A→B→A 循环一致性损失权重
LAMBDA_B=10.0                    # B→A→B 循环一致性损失权重
LAMBDA_IDENTITY=0.5              # 身份映射损失权重 (0.5 表示是循环损失的 0.05 倍)
POOL_SIZE=50                     # 图像池大小

# 训练命令
echo ""
echo "Starting CycleGAN Training"
echo "Experiment Name: ${NAME}"
echo "Data Root:  ${DATAROOT}"
echo "GPU IDs: ${GPU_IDS}"
echo "Batch Size:  ${BATCH_SIZE}"
echo "Image Size: ${CROP_SIZE}"
echo "Total Epochs: $((N_EPOCHS + N_EPOCHS_DECAY))"
echo ""

python train.py \
  --dataroot ${DATAROOT} \
  --name ${NAME} \
  --model ${MODEL} \
  --gpu_ids ${GPU_IDS} \
  --batch_size ${BATCH_SIZE} \
  --load_size ${LOAD_SIZE} \
  --crop_size ${CROP_SIZE} \
  --preprocess ${PREPROCESS} \
  --n_epochs ${N_EPOCHS} \
  --n_epochs_decay ${N_EPOCHS_DECAY} \
  --save_epoch_freq ${SAVE_EPOCH_FREQ} \
  --display_freq ${DISPLAY_FREQ} \
  --print_freq ${PRINT_FREQ} \
  --netG ${NETG} \
  --netD ${NETD} \
  --norm ${NORM} \
  ${NO_DROPOUT} \
  --lambda_A ${LAMBDA_A} \
  --lambda_B ${LAMBDA_B} \
  --lambda_identity ${LAMBDA_IDENTITY} \
  --pool_size ${POOL_SIZE} \
  --display_id -1  # 禁用 visdom (如果需要可视化, 删除这一行)

echo ""
echo "Training Completed!"
echo "Checkpoints saved to: ./checkpoints/${NAME}/"
echo "Training visualizations saved to: ./checkpoints/${NAME}/web/"
echo ""
echo "To resume training, add:  --continue_train --epoch_count <last_epoch>"
echo "To test the model, run: bash test_cyclegan.sh"