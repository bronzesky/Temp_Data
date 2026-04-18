#!/bin/bash
# environment setup script for CycleGAN

# 1. 屏蔽系统本地库干扰
export PYTHONNOUSERSITE=1

# 2. 创建环境并包含 pip
conda create -n cyclegan python=3.10 pip -y

# 3. 初始化 Conda 并激活环境
source $(conda info --base)/etc/profile.d/conda.sh
conda activate cyclegan

# 4. 安装 PyTorch (使用 pip 安装，指定 CUDA 版本)
python -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cu124

# 5. 安装科学计算库
python -m pip install numpy scikit-image

# 6. 安装项目其他依赖
python -m pip install dominate Pillow wandb

echo ""
echo "Environment setup complete!"
echo "To activate the environment, run: conda activate cyclegan"