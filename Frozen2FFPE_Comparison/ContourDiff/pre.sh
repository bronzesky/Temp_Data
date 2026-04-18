#!/bin/bash
# environment setup script for ContourDiff

# 1. 屏蔽系统本地库干扰
export PYTHONNOUSERSITE=1

# 2. 创建环境
conda create -n ContourDiff python=3.11 pip -y

# 3. 初始化 Conda 并激活环境
source $(conda info --base)/etc/profile.d/conda.sh
conda activate ContourDiff

# 4. 使用 conda 安装 PyTorch 及相关组件
conda install pytorch-cuda pytorch torchvision ittapi -c pytorch -c nvidia -y

# 5. 安装其他基础开发工具
conda install setuptools pip wheel conda-content-trust conda-libmamba-solver ipykernel cudatoolkit-dev -y

echo ""
echo "Environment setup complete!"
echo "To activate the environment, run: conda activate ContourDiff"