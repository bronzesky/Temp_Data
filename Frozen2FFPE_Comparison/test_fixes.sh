#!/usr/bin/env bash
# 测试所有修复是否有效

echo "=========================================="
echo "测试实验修复"
echo "=========================================="
echo ""

# 测试DDIB
echo "1. 测试DDIB..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib
eval "$(conda shell.bash hook)"
conda activate ddib
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"
python -c "from guided_diffusion import dist_util; print('✓ DDIB: guided_diffusion导入成功')" || echo "✗ DDIB: 失败"
echo ""

# 测试ContourDiff
echo "2. 测试ContourDiff..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
eval "$(conda shell.bash hook)"
conda activate contourdiff
export DIFFUSERS_ATTENTION_BACKEND=xformers
python -c "from diffusers import UNet2DModel; print('✓ ContourDiff: diffusers导入成功')" || echo "✗ ContourDiff: 失败"
echo ""

# 测试F2F-LDM
echo "3. 测试F2F-LDM..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm
eval "$(conda shell.bash hook)"
conda activate f2fldm
python -c "import datasets; print('✓ F2F-LDM: datasets导入成功')" || echo "✗ F2F-LDM: 失败"
echo ""

# 检查metadata.csv
echo "4. 检查metadata.csv..."
if [ -f "/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/metadata.csv" ]; then
    lines=$(wc -l < /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/metadata.csv)
    echo "✓ metadata.csv存在，共 $lines 行"
else
    echo "✗ metadata.csv不存在"
fi
echo ""

echo "=========================================="
echo "测试完成"
echo "=========================================="
