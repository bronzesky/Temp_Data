#!/bin/bash
export PYTHONNOUSERSITE=1
conda create -n AIFFPE python=3.10 pip -y


source $(conda info --base)/etc/profile.d/conda.sh

conda activate AIFFPE


python -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cu124
python -m pip install dominate visdom packaging GPUtil
python -m pip install numpy pillow scipy opencv-python matplotlib

echo "Environment setup complete!"
echo "To activate the environment, run: conda activate AIFFPE"