#!/usr/bin/env bash
echo "=== 最终测试 ==="

# ContourDiff
echo "1. ContourDiff..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
eval "$(conda shell.bash hook)"
conda activate contourdiff
export DIFFUSERS_ATTENTION_BACKEND=xformers
python -c "from config import TrainingConfig; from dataset import ContourDiffDataset; print('✓ ContourDiff完全正常')" 2>&1 || echo "✗ 失败"

# F2F-LDM
echo "2. F2F-LDM..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm
eval "$(conda shell.bash hook)"
conda activate f2fldm
python -c "import diffusers, scipy, datasets, transformers; print('✓ F2F-LDM完全正常')" 2>&1 || echo "✗ 失败"

# DDIB
echo "3. DDIB..."
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib
eval "$(conda shell.bash hook)"
conda activate ddib
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"
python -c "from guided_diffusion import dist_util; print('✓ DDIB正常')" 2>&1 || echo "✗ 失败"
