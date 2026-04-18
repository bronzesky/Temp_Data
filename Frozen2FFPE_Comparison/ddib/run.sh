#!/usr/bin/env bash

# ============================================================
# DDIB (Dual Diffusion Implicit Bridges) - 综合运行脚本
# ============================================================
# 功能：
# - train: 训练合成/真实图像扩散模型
# - sample: 从训练好的模型采样生成
# - translation: 进行image-to-image翻译
# - cycle: 验证循环一致性
# ============================================================

set -euxo pipefail

# ============================================================
# 任务类型
# ============================================================

TASK=${1:-help}
MODE=${2:-synthetic}  # synthetic 或 imagenet

# ============================================================
# 通用超参数
# ============================================================

NUM_RES_BLOCKS=${NUM_RES_BLOCKS:-3}
DIFFUSION_STEPS=${DIFFUSION_STEPS:-4000}
NOISE_SCHEDULE=${NOISE_SCHEDULE:-linear}
BATCH_SIZE=${BATCH_SIZE:-20000}
LR=${LR:-1e-4}
GPU_ID=${3:-0}

export CUDA_VISIBLE_DEVICES=$GPU_ID

# ============================================================
# 输出目录设置
# ============================================================

export OPENAI_LOGDIR="./models/synthetic"
mkdir -p "./experiments/images"

# ============================================================
# 帮助信息
# ============================================================

if [ "$TASK" == "help" ]; then
    echo "============================================================"
    echo "DDIB (Dual Diffusion Implicit Bridges) 使用指南"
    echo "============================================================"
    echo ""
    echo "主要功能："
    echo "  - 在合成数据（2D）上进行翻译"
    echo "  - 在 ImageNet 真实图像上进行翻译"
    echo "  - 验证循环一致性"
    echo ""
    echo "快速开始（推荐）："
    echo "  # 1. 下载预训练合成模型"
    echo "  python download.py --exp synthetic"
    echo ""
    echo "  # 2. 进行合成数据翻译（Moons -> Checkerboards）"
    echo "  bash run.sh translation synthetic 0 0 1"
    echo ""
    echo "  # 3. 查看结果"
    echo "  ls experiments/images/"
    echo ""
    echo "完整命令列表："
    echo ""
    echo "【合成数据任务】"
    echo "  bash run.sh train synthetic <gpu_id> <task_id>"
    echo "    训练合成数据扩散模型"
    echo "    task_id: 0=Moons, 1=Checkerboards, 2=Rings, 3=Squares, 4=Parallel Rings, 5=Parallel Squares"
    echo ""
    echo "  bash run.sh sample synthetic <gpu_id> <task_id> [num_samples]"
    echo "    从模型采样生成数据"
    echo "    示例：bash run.sh sample synthetic 0 1 80000"
    echo ""
    echo "  bash run.sh translation synthetic <gpu_id> <source_id> <target_id>"
    echo "    执行image-to-image翻译"
    echo "    示例：bash run.sh translation synthetic 0 0 1  (Moons->Checkerboards)"
    echo ""
    echo "  bash run.sh cycle synthetic <gpu_id> <domain1_id> <domain2_id>"
    echo "    验证循环一致性（domain1->domain2->domain1）"
    echo "    示例：bash run.sh cycle synthetic 0 0 1"
    echo ""
    echo "【预训练模型】"
    echo "  python download.py --exp synthetic"
    echo "    下载所有预训练合成模型（约 300MB）"
    echo ""
    echo "参数说明："
    echo "  gpu_id: GPU 编号（默认 0，多 GPU 用 0,1,2）"
    echo "  batch_size: 批次大小（默认 20000，需要足够显存）"
    echo ""
    exit 0
fi

# ============================================================
# 模式1：合成数据
# ============================================================

if [ "$MODE" == "synthetic" ]; then

    case "$TASK" in

      train)
        echo "=== 训练合成数据扩散模型 ==="
        TASK_ID=${3:-0}
        echo "Task ID: $TASK_ID (0=Moons, 1=Checkerboards, 2=Rings, etc.)"
        
        python scripts/synthetic_train.py \
          --num_res_blocks $NUM_RES_BLOCKS \
          --diffusion_steps $DIFFUSION_STEPS \
          --noise_schedule $NOISE_SCHEDULE \
          --lr $LR \
          --batch_size $BATCH_SIZE \
          --task $TASK_ID
        ;;

      sample)
        echo "=== 从合成模型采样 ==="
        TASK_ID=${3:-1}
        NUM_SAMPLES=${4:-80000}
        echo "Task ID: $TASK_ID"
        echo "Samples: $NUM_SAMPLES"
        
        python scripts/synthetic_sample.py \
          --num_res_blocks $NUM_RES_BLOCKS \
          --diffusion_steps $DIFFUSION_STEPS \
          --batch_size $BATCH_SIZE \
          --num_samples $NUM_SAMPLES \
          --task $TASK_ID
        
        echo "✓ 采样完成，结果保存在 experiments/images/"
        ;;

      translation)
        echo "=== 执行合成数据翻译 ==="
        SOURCE=${3:-0}
        TARGET=${4:-1}
        echo "Translation: $SOURCE -> $TARGET"
        echo "源域：$(get_synthetic_name $SOURCE)"
        echo "目标域：$(get_synthetic_name $TARGET)"
        
        python scripts/synthetic_translation.py \
          --num_res_blocks $NUM_RES_BLOCKS \
          --diffusion_steps $DIFFUSION_STEPS \
          --batch_size $BATCH_SIZE \
          --source $SOURCE \
          --target $TARGET
        
        echo ""
        echo "✓ 翻译完成！"
        echo "  结果位置：experiments/images/translation_${SOURCE}_${TARGET}/"
        echo "  - scatter_source.png: 源域散点图"
        echo "  - scatter_target.png: 翻译后的目标域散点图"
        echo "  - scatter_latent.png: 潜在表示散点图"
        echo "  - heatmap_*.png: 热力图"
        ;;

      cycle)
        echo "=== 验证循环一致性 ==="
        DOMAIN1=${3:-0}
        DOMAIN2=${4:-1}
        echo "循环：$DOMAIN1 -> $DOMAIN2 -> $DOMAIN1"
        
        # 第一步翻译：domain1 -> domain2
        echo "第1步：$DOMAIN1 -> $DOMAIN2"
        python scripts/synthetic_translation.py \
          --num_res_blocks $NUM_RES_BLOCKS \
          --diffusion_steps $DIFFUSION_STEPS \
          --batch_size $BATCH_SIZE \
          --source $DOMAIN1 \
          --target $DOMAIN2
        
        # 第二步翻译：domain2 -> domain1
        echo "第2步：$DOMAIN2 -> $DOMAIN1"
        python scripts/synthetic_translation.py \
          --num_res_blocks $NUM_RES_BLOCKS \
          --diffusion_steps $DIFFUSION_STEPS \
          --batch_size $BATCH_SIZE \
          --source $DOMAIN2 \
          --target $DOMAIN1
        
        echo ""
        echo "✓ 循环一致性检验完成！"
        echo "  结果位置：experiments/images/"
        echo "  对比以下目录的结果进行评估："
        echo "  - translation_${DOMAIN1}_${DOMAIN2}/"
        echo "  - translation_${DOMAIN2}_${DOMAIN1}/"
        ;;

      *)
        echo "未知任务: $TASK"
        echo "可用任务：train, sample, translation, cycle"
        echo "运行 'bash run.sh help' 查看完整说明"
        exit 1
        ;;

    esac

# ============================================================
# 模式2：ImageNet（真实图像）
# ============================================================

elif [ "$MODE" == "imagenet" ]; then

    case "$TASK" in

      translation)
        echo "=== ImageNet 真实图像翻译 ==="
        SOURCE_CLASS=${3:-404}  # 默认：羚羊
        TARGET_CLASS=${4:-205}  # 默认：绵羊
        
        echo "源类别 ID: $SOURCE_CLASS"
        echo "目标类别 ID: $TARGET_CLASS"
        echo "（需要提供预训练模型和分类器）"
        
        # 此处需要用户自行准备模型
        # 详见 README.md ImageNet Translation 部分
        echo ""
        echo "注意：ImageNet 翻译需要："
        echo "  1. 预训练扩散模型"
        echo "  2. 预训练分类器"
        echo "  3. ImageNet 验证集"
        echo ""
        echo "详见 README.md 中的 ImageNet Translation 部分"
        ;;

      *)
        echo "未知任务: $TASK"
        echo "ImageNet 可用任务：translation"
        exit 1
        ;;

    esac

else
    echo "未知模式: $MODE"
    echo "可用模式：synthetic, imagenet"
    exit 1
fi

# ============================================================
# 辅助函数
# ============================================================

get_synthetic_name() {
    case $1 in
        0) echo "Moons (月亮)" ;;
        1) echo "Checkerboards (棋盘)" ;;
        2) echo "Rings (同心圆)" ;;
        3) echo "Squares (同心方)" ;;
        4) echo "Parallel Rings (平行圆)" ;;
        5) echo "Parallel Squares (平行方)" ;;
        *) echo "Unknown" ;;
    esac
}

echo ""
echo "✓ 任务完成！"
