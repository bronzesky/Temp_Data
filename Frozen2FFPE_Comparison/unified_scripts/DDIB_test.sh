#!/usr/bin/env bash
# DDIB 测试脚本

cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib
eval "$(conda shell.bash hook)"
conda activate ddib

# 添加guided_diffusion到Python路径
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"

# 创建输出目录
mkdir -p ./results/luad-ddib-1000/test_latest/images

# 找到最新的checkpoint (使用EMA模型效果更好)
CHECKPOINT=$(ls -t ./experiments/luad-ddib-1000/ema_*.pt 2>/dev/null | head -1)

if [ -z "$CHECKPOINT" ]; then
    # 如果没有EMA模型，使用普通模型
    CHECKPOINT=$(ls -t ./experiments/luad-ddib-1000/model*.pt 2>/dev/null | head -1)
fi

if [ -z "$CHECKPOINT" ]; then
    echo "错误: 未找到训练好的模型"
    exit 1
fi

echo "使用模型: $CHECKPOINT"

# 使用image_translate.py进行图像翻译
# DDIB是单向扩散模型，只需要一个模型
python scripts/image_translate.py \
  --source_dir /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/test/testA \
  --source_model_path "$CHECKPOINT" \
  --target_model_path "$CHECKPOINT" \
  --output_dir ./results/luad-ddib-1000/test_latest/images \
  --image_size 256 \
  --num_channels 128 \
  --num_res_blocks 2 \
  --batch_size 1 \
  --num_samples 200 \
  --timestep_respacing ddim25

echo "DDIB 测试完成，结果保存在 ./results/luad-ddib-1000/test_latest/images"
