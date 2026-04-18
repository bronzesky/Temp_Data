#!/bin/bash
# environment setup script for torchcfm
export PYTHONNOUSERSITE=1
# Create conda environment with python and pip
conda create -n torchcfm python=3.10 pip -y

# Initialize conda for this shell session
source $(conda info --base)/etc/profile.d/conda.sh

# Activate the environment
conda activate torchcfm

# Install packages using python -m pip to ensure they go into the virtual environment
python -m pip install torch torchvision torchaudio 
python -m pip install pytorch-lightning torchmetrics

python -m pip install lightning-bolts matplotlib numpy scipy scikit-learn scprep scanpy timm pot
python -m pip install torchdyn   # 1.0.4 is broken on pypi
python -m pip install torchdiffeq
python -m pip install absl-py
python -m pip install clean-fid

python -m pip install hydra-core hydra-colorlog hydra-optuna-sweeper

python -m pip install wandb

python -m pip install black
python -m pip install isort
python -m pip install flake8
python -m pip install Flake8-pyproject  # for configuration via pyproject
python -m pip install pyrootutils       # standardizing the project root setup
python -m pip install pre-commit        # hooks for applying linters on commit
python -m pip install rich              # beautiful text formatting in terminal
python -m pip install pytest            # tests
python -m pip install sh              # for running bash commands in some tests

echo "Environment setup complete!"
echo "To activate the environment, run: conda activate torchcfm"




