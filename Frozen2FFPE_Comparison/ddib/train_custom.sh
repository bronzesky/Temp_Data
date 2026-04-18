#!/usr/bin/env bash

# ============================================================
# DDIB 自定义图像域 Image-to-Image 翻译完整工作流
# ============================================================
# 支持：
# 1. 数据准备
# 2. 训练源域和目标域扩散模型
# 3. 进行 image-to-image 翻译
# 
# 使用流程：
# bash train_custom.sh setup_data         # 准备数据目录
# bash train_custom.sh train_source       # 训练源域模型
# bash train_custom.sh train_target       # 训练目标域模型
# bash train_custom.sh translate          # 进行翻译
# ============================================================

set -euxo pipefail

# ============================================================
# 配置
# ============================================================

TASK=${1:-help}

# 模型和数据配置
SOURCE_NAME="${SOURCE_NAME:-domain_source}"
TARGET_NAME="${TARGET_NAME:-domain_target}"

SOURCE_DATA_DIR="./data/$SOURCE_NAME"
TARGET_DATA_DIR="./data/$TARGET_NAME"

MODEL_DIR="./models/custom"
OUTPUT_DIR="./experiments/custom"

# 训练参数
IMAGE_SIZE=${IMAGE_SIZE:-256}  # 256 或 512
BATCH_SIZE=${BATCH_SIZE:-8}     # 批次大小（根据显存调整）
LR=${LR:-1e-4}
EPOCHS=${EPOCHS:-100}
NUM_RES_BLOCKS=${NUM_RES_BLOCKS:-2}
DIFFUSION_STEPS=${DIFFUSION_STEPS:-1000}
NOISE_SCHEDULE=${NOISE_SCHEDULE:-linear}

# GPU 设置
GPU_ID=${2:-0}
export CUDA_VISIBLE_DEVICES=$GPU_ID

# 创建必要目录
mkdir -p "$SOURCE_DATA_DIR"
mkdir -p "$TARGET_DATA_DIR"
mkdir -p "$MODEL_DIR"
mkdir -p "$OUTPUT_DIR"

# ============================================================
# 帮助信息
# ============================================================

show_help() {
    cat << 'EOF'
============================================================
DDIB 自定义图像域 Image-to-Image 翻译
============================================================

完整工作流程：

【步骤 1】准备数据
  bash train_custom.sh setup_data
  
  这会创建目录结构：
    data/domain_source/  # 放入源域图像
    data/domain_target/  # 放入目标域图像

【步骤 2】放入你的数据
  cp /path/to/source/*.jpg data/domain_source/
  cp /path/to/target/*.jpg data/domain_target/

【步骤 3】训练源域模型
  bash train_custom.sh train_source 0

【步骤 4】训练目标域模型
  bash train_custom.sh train_target 0

【步骤 5】进行翻译
  bash train_custom.sh translate 0

【步骤 6】查看结果
  ls experiments/custom/
  # 生成的翻译图像和参考图像

============================================================

可用命令：

  setup_data              创建数据目录结构
  train_source <gpu>      训练源域扩散模型
  train_target <gpu>      训练目标域扩散模型
  translate <gpu>         使用训练好的模型进行翻译
  cycle <gpu>             验证循环一致性（需要先训练）
  full_pipeline           一键运行完整流程（需要准备好数据）

环境变量配置：

  SOURCE_NAME=my_source TARGET_NAME=my_target  # 自定义域名称
  IMAGE_SIZE=512          # 图像尺寸（256 或 512，默认 256）
  BATCH_SIZE=8            # 批次大小（根据显存调整，默认 8）
  LR=1e-4                 # 学习率（默认 1e-4）
  EPOCHS=100              # 训练轮数（默认 100）

示例（自定义参数）：
  SOURCE_NAME=medical TARGET_NAME=biopsy IMAGE_SIZE=512 BATCH_SIZE=4 bash train_custom.sh train_source 0

============================================================
EOF
}

# ============================================================
# 数据准备
# ============================================================

setup_data() {
    echo "【步骤 1】创建数据目录..."
    mkdir -p "$SOURCE_DATA_DIR"
    mkdir -p "$TARGET_DATA_DIR"
    
    echo ""
    echo "✓ 已创建数据目录："
    echo "  源域：$SOURCE_DATA_DIR"
    echo "  目标域：$TARGET_DATA_DIR"
    echo ""
    echo "接下来："
    echo "  1. 将源域图像放入：$SOURCE_DATA_DIR/"
    echo "  2. 将目标域图像放入：$TARGET_DATA_DIR/"
    echo "  3. 图像格式：.jpg, .png, .jpeg"
    echo "  4. 推荐数量：各至少 100-500 张图像"
    echo "  5. 推荐分辨率：$IMAGE_SIZE x $IMAGE_SIZE"
    echo ""
    
    # 检查是否已有数据
    SOURCE_COUNT=$(find "$SOURCE_DATA_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | wc -l)
    TARGET_COUNT=$(find "$TARGET_DATA_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | wc -l)
    
    if [ $SOURCE_COUNT -gt 0 ] || [ $TARGET_COUNT -gt 0 ]; then
        echo "当前数据状态："
        echo "  源域图像：$SOURCE_COUNT 张"
        echo "  目标域图像：$TARGET_COUNT 张"
    fi
}

# ============================================================
# 训练源域模型
# ============================================================

train_source() {
    echo "【步骤 3】训练源域模型..."
    echo "数据路径：$SOURCE_DATA_DIR"
    
    # 检查数据
    SOURCE_COUNT=$(find "$SOURCE_DATA_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | wc -l)
    
    if [ $SOURCE_COUNT -eq 0 ]; then
        echo "❌ 错误：源域目录为空！"
        echo "请先放入数据到：$SOURCE_DATA_DIR/"
        exit 1
    fi
    
    echo "源域图像数：$SOURCE_COUNT"
    echo ""
    echo "训练参数："
    echo "  图像尺寸：$IMAGE_SIZE"
    echo "  批次大小：$BATCH_SIZE"
    echo "  学习率：$LR"
    echo "  训练轮数：$EPOCHS"
    echo ""
    
    # 创建源域模型目录
    mkdir -p "$MODEL_DIR/source"
    
    # 运行训练
    export OPENAI_LOGDIR="$MODEL_DIR/source"
    
    python scripts/image_train.py \
      --data_dir "$SOURCE_DATA_DIR" \
      --save_dir "$MODEL_DIR/source" \
      --image_size $IMAGE_SIZE \
      --batch_size $BATCH_SIZE \
      --num_channels 128 \
      --num_res_blocks $NUM_RES_BLOCKS \
      --diffusion_steps $DIFFUSION_STEPS \
      --noise_schedule $NOISE_SCHEDULE \
      --lr $LR \
      --num_train_epochs $EPOCHS \
      --log_interval 100 \
      --save_interval 1000 \
      --num_workers 4
    
    echo ""
    echo "✓ 源域模型训练完成！"
    echo "  模型保存位置：$MODEL_DIR/source/"
}

# ============================================================
# 训练目标域模型
# ============================================================

train_target() {
    echo "【步骤 4】训练目标域模型..."
    echo "数据路径：$TARGET_DATA_DIR"
    
    # 检查数据
    TARGET_COUNT=$(find "$TARGET_DATA_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | wc -l)
    
    if [ $TARGET_COUNT -eq 0 ]; then
        echo "❌ 错误：目标域目录为空！"
        echo "请先放入数据到：$TARGET_DATA_DIR/"
        exit 1
    fi
    
    echo "目标域图像数：$TARGET_COUNT"
    echo ""
    echo "训练参数："
    echo "  图像尺寸：$IMAGE_SIZE"
    echo "  批次大小：$BATCH_SIZE"
    echo "  学习率：$LR"
    echo "  训练轮数：$EPOCHS"
    echo ""
    
    # 创建目标域模型目录
    mkdir -p "$MODEL_DIR/target"
    
    # 运行训练
    export OPENAI_LOGDIR="$MODEL_DIR/target"
    
    python scripts/image_train.py \
      --data_dir "$TARGET_DATA_DIR" \
      --save_dir "$MODEL_DIR/target" \
      --image_size $IMAGE_SIZE \
      --batch_size $BATCH_SIZE \
      --num_channels 128 \
      --num_res_blocks $NUM_RES_BLOCKS \
      --diffusion_steps $DIFFUSION_STEPS \
      --noise_schedule $NOISE_SCHEDULE \
      --lr $LR \
      --num_train_epochs $EPOCHS \
      --log_interval 100 \
      --save_interval 1000 \
      --num_workers 4
    
    echo ""
    echo "✓ 目标域模型训练完成！"
    echo "  模型保存位置：$MODEL_DIR/target/"
}

# ============================================================
# 进行翻译
# ============================================================

translate() {
    echo "【步骤 5】进行图像翻译..."
    
    # 检查模型
    if [ ! -f "$MODEL_DIR/source/model.pt" ] || [ ! -f "$MODEL_DIR/target/model.pt" ]; then
        echo "❌ 错误：模型文件不存在！"
        echo "请先训练模型："
        echo "  bash train_custom.sh train_source"
        echo "  bash train_custom.sh train_target"
        exit 1
    fi
    
    echo "源域模型：$MODEL_DIR/source/model.pt"
    echo "目标域模型：$MODEL_DIR/target/model.pt"
    echo ""
    
    # 创建输出目录
    mkdir -p "$OUTPUT_DIR"
    
    # 运行翻译
    python scripts/image_translate.py \
      --source_dir "$SOURCE_DATA_DIR" \
      --target_dir "$TARGET_DATA_DIR" \
      --source_model_path "$MODEL_DIR/source/model.pt" \
      --target_model_path "$MODEL_DIR/target/model.pt" \
      --output_dir "$OUTPUT_DIR" \
      --image_size $IMAGE_SIZE \
      --num_channels 128 \
      --num_res_blocks $NUM_RES_BLOCKS \
      --diffusion_steps $DIFFUSION_STEPS \
      --noise_schedule $NOISE_SCHEDULE \
      --batch_size $BATCH_SIZE
    
    echo ""
    echo "✓ 翻译完成！"
    echo "  结果保存位置：$OUTPUT_DIR/"
    echo ""
    echo "输出文件："
    echo "  - translated/ 目录：翻译后的图像"
    echo "  - source/ 目录：原始源域图像"
    echo "  - reference/ 目录：目标域参考图像"
}

# ============================================================
# 循环一致性验证
# ============================================================

cycle() {
    echo "【循环一致性验证】进行 A->B->A 翻译..."
    
    if [ ! -f "$MODEL_DIR/source/model.pt" ] || [ ! -f "$MODEL_DIR/target/model.pt" ]; then
        echo "❌ 错误：模型文件不存在！"
        exit 1
    fi
    
    mkdir -p "$OUTPUT_DIR/cycle"
    
    # 第一步：source -> target
    echo "第 1 步：源域 -> 目标域"
    python scripts/image_translate.py \
      --source_dir "$SOURCE_DATA_DIR" \
      --target_dir "$TARGET_DATA_DIR" \
      --source_model_path "$MODEL_DIR/source/model.pt" \
      --target_model_path "$MODEL_DIR/target/model.pt" \
      --output_dir "$OUTPUT_DIR/cycle/step1" \
      --image_size $IMAGE_SIZE \
      --num_channels 128 \
      --num_res_blocks $NUM_RES_BLOCKS \
      --diffusion_steps $DIFFUSION_STEPS \
      --noise_schedule $NOISE_SCHEDULE \
      --batch_size $BATCH_SIZE
    
    # 第二步：target -> source（循环回来）
    echo "第 2 步：目标域 -> 源域（循环）"
    python scripts/image_translate.py \
      --source_dir "$OUTPUT_DIR/cycle/step1/translated" \
      --target_dir "$SOURCE_DATA_DIR" \
      --source_model_path "$MODEL_DIR/target/model.pt" \
      --target_model_path "$MODEL_DIR/source/model.pt" \
      --output_dir "$OUTPUT_DIR/cycle/step2" \
      --image_size $IMAGE_SIZE \
      --num_channels 128 \
      --num_res_blocks $NUM_RES_BLOCKS \
      --diffusion_steps $DIFFUSION_STEPS \
      --noise_schedule $NOISE_SCHEDULE \
      --batch_size $BATCH_SIZE
    
    echo ""
    echo "✓ 循环一致性验证完成！"
    echo "  对比以下结果评估循环一致性："
    echo "  - 原始源域：$SOURCE_DATA_DIR/"
    echo "  - 循环后：$OUTPUT_DIR/cycle/step2/translated/"
}

# ============================================================
# 完整流程（一键运行）
# ============================================================

full_pipeline() {
    echo "============================================================"
    echo "DDIB 完整工作流程"
    echo "============================================================"
    echo ""
    
    # 检查数据
    SOURCE_COUNT=$(find "$SOURCE_DATA_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | wc -l)
    TARGET_COUNT=$(find "$TARGET_DATA_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | wc -l)
    
    if [ $SOURCE_COUNT -eq 0 ] || [ $TARGET_COUNT -eq 0 ]; then
        echo "❌ 错误：数据不完整！"
        echo "  源域图像：$SOURCE_COUNT 张（至少需要 100 张）"
        echo "  目标域图像：$TARGET_COUNT 张（至少需要 100 张）"
        exit 1
    fi
    
    echo "开始完整流程..."
    echo ""
    
    # 训练源域
    echo ">>> 开始训练源域模型..."
    train_source
    echo ""
    
    # 训练目标域
    echo ">>> 开始训练目标域模型..."
    train_target
    echo ""
    
    # 翻译
    echo ">>> 开始进行翻译..."
    translate
    echo ""
    
    echo "============================================================"
    echo "✓ 完整流程结束！"
    echo "  结果保存在：$OUTPUT_DIR/"
    echo "============================================================"
}

# ============================================================
# 主程序
# ============================================================

case "$TASK" in
  help)
    show_help
    ;;
  setup_data)
    setup_data
    ;;
  train_source)
    train_source
    ;;
  train_target)
    train_target
    ;;
  translate)
    translate
    ;;
  cycle)
    cycle
    ;;
  full_pipeline)
    full_pipeline
    ;;
  *)
    echo "未知命令：$TASK"
    echo ""
    show_help
    exit 1
    ;;
esac
