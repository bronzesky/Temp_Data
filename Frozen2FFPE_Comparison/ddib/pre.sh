#!/bin/bash
# environment setup script for ddib
export PYTHONNOUSERSITE=1

# Create conda environment with python and pip
conda create -n ddib python=3.10 pip -y

# Initialize conda for this shell session
source $(conda info --base)/etc/profile.d/conda.sh

# Activate the environment
conda activate ddib

# Install packages
python -m pip install torch torchvision  --index-url https://download.pytorch.org/whl/cu124
python -m pip install blobfile tqdm
python -m pip install numpy matplotlib scikit-image scikit-learn gdown

# Install MPI dependencies
conda install -c conda-forge mpi4py openmpi -y

echo "Environment setup complete!"
echo "To activate the environment, run: conda activate ddib"
