#!/usr/bin/env bash
echo "快速测试修复..."

# ContourDiff
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ContourDiff
eval "$(conda shell.bash hook)"
conda activate contourdiff
export DIFFUSERS_ATTENTION_BACKEND=xformers
python -c "from config import TrainingConfig; TrainingConfig(model_type='ddpm', dataset='t', input_domain='a', output_domain='b', near_guided=True)" && echo "✓ ContourDiff config修复成功" || echo "✗ ContourDiff失败"

# F2F-LDM
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/f2f_ldm
eval "$(conda shell.bash hook)"
conda activate f2fldm
python -c "import scipy, datasets, transformers" && echo "✓ F2F-LDM依赖完整" || echo "✗ F2F-LDM失败"

# DDIB
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib
eval "$(conda shell.bash hook)"
conda activate ddib
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"
python -c "from guided_diffusion import dist_util" && echo "✓ DDIB正常" || echo "✗ DDIB失败"
