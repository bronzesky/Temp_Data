#!/bin/bash
# environment setup script for UNSB
export PYTHONNOUSERSITE=1

# Create conda environment with python and pip
conda create -n UNSB python=3.10 pip -y

# Initialize conda for this shell session
source $(conda info --base)/etc/profile.d/conda.sh

# Activate the environment
conda activate UNSB

# Install PyTorch with CUDA 12.4
python -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

# Install dependencies
conda install -c conda-forge packaging -y
conda install -c "conda-forge/label/cf201901" visdom -y
conda install -c conda-forge gputil -y
conda install -c conda-forge dominate -y

echo "Environment setup complete!"
echo "To activate the environment, run: conda activate UNSB"