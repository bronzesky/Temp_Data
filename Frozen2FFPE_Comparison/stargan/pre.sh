#!/bin/bash
# environment setup script for stargan
export PYTHONNOUSERSITE=1

# Create conda environment
conda create -n stargan python=3.10 pip -y

# Initialize conda for this shell session
source $(conda info --base)/etc/profile.d/conda.sh

# Activate the environment
conda activate stargan

# Install PyTorch
python -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

# Install required dependencies
python -m pip install numpy pillow

# Optional: install TensorFlow for logger/tensorboard
# python -m pip install tensorflow

echo "Environment setup complete!"
echo "To activate the environment, run: conda activate stargan"
