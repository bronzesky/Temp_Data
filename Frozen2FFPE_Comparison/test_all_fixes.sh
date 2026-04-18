#!/usr/bin/env bash
# 完整测试所有实验的修复

echo "=========================================="
echo "测试所有实验修复 - 详细版"
echo "=========================================="
echo ""

# 1. 测试DDIB
echo "1. 测试DDIB..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib
eval "$(conda shell.bash hook)"
conda activate ddib
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"

# 测试导入
python -c "from guided_diffusion import dist_util; print('  ✓ guided_diffusion导入成功')" 2>&1 || echo "  ✗ guided_diffusion导入失败"

# 测试参数
python scripts/image_train.py --help > /dev/null 2>&1 && echo "  ✓ 参数解析正常" || echo "  ✗ 参数解析失败"
echo ""

# 2. 测试ContourDiff
echo "2. 测试ContourDiff..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
eval "$(conda shell.bash hook)"
conda activate contourdiff
export DIFFUSERS_ATTENTION_BACKEND=xformers

# 测试导入
python -c "from diffusers import UNet2DModel; print('  ✓ diffusers导入成功')" 2>&1 || echo "  ✗ diffusers导入失败"

# 测试参数
python train.py --help > /dev/null 2>&1 && echo "  ✓ 参数解析正常" || echo "  ✗ 参数解析失败"
echo ""

# 3. 测试F2F-LDM
echo "3. 测试F2F-LDM..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm
eval "$(conda shell.bash hook)"
conda activate f2fldm
export PATH="/home/rent_user/miniconda3/envs/f2fldm/bin:$PATH"

# 测试导入
python -c "import datasets, accelerate; print('  ✓ datasets和accelerate导入成功')" 2>&1 || echo "  ✗ 导入失败"

# 测试accelerate路径
which_python=$(which python)
which_accel=$(which accelerate 2>/dev/null || echo "not found")
if [[ "$which_python" == *"f2fldm"* ]] && [[ "$which_accel" == *"f2fldm"* || "$which_accel" == "not found" ]]; then
    echo "  ✓ Python路径正确: $which_python"
else
    echo "  ⚠ Python路径: $which_python"
fi
echo ""

# 4. 检查metadata.csv
echo "4. 检查数据集..."
if [ -f "/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/metadata.csv" ]; then
    lines=$(wc -l < /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/metadata.csv)
    echo "  ✓ metadata.csv存在，共 $lines 行"
else
    echo "  ✗ metadata.csv不存在"
fi

# 检查轮廓文件夹
if [ -d "/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/A_contours" ]; then
    count=$(ls /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/train/A_contours | wc -l)
    echo "  ✓ A_contours存在，共 $count 个文件"
else
    echo "  ⚠ A_contours不存在（ContourDiff需要预处理）"
fi
echo ""

# 5. 测试训练脚本语法
echo "5. 测试训练脚本语法..."
bash -n /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/unified_scripts/DDIB_train.sh && echo "  ✓ DDIB_train.sh语法正确" || echo "  ✗ DDIB_train.sh语法错误"
bash -n /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/unified_scripts/ContourDiff_train.sh && echo "  ✓ ContourDiff_train.sh语法正确" || echo "  ✗ ContourDiff_train.sh语法错误"
bash -n /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/unified_scripts/F2F-LDM_train.sh && echo "  ✓ F2F-LDM_train.sh语法正确" || echo "  ✗ F2F-LDM_train.sh语法错误"
echo ""

echo "=========================================="
echo "测试完成"
echo "=========================================="
