#!/bin/bash
# environment setup script for CUT (Contrastive Unpaired Translation)

# 1. 屏蔽系统本地库干扰
export PYTHONNOUSERSITE=1

# 2. 创建环境
conda create -n CUT python=3.10 pip -y

# 3. 初始化 Conda 并激活环境
source $(conda info --base)/etc/profile.d/conda.sh
conda activate CUT

python -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cu124
python -m pip install dominate visdom packaging GPUtil

echo ""
echo "Environment setup complete!"
echo "To activate the environment, run: conda activate CUT"