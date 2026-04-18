#!/bin/bash
# environment setup script for cycle-diffusion

# 1. 屏蔽系统本地库干扰
export PYTHONNOUSERSITE=1

ENV_NAME=cycle-diffusion

# 2. 创建环境
conda create -n "$ENV_NAME" python=3.10 pip -y

# 3. 初始化 Conda 并激活环境
source $(conda info --base)/etc/profile.d/conda.sh
conda activate "$ENV_NAME"

# 4. 安装基础科学计算包
conda install -y -c conda-forge \
  numpy scipy scikit-learn scikit-image pandas pillow matplotlib h5py pytables 
  


conda install -y -c conda-forge \
  jupyter jupyterlab ipykernel ipywidgets seaborn numba cython psutil mpich

#5. 安装pytorch
python -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

# 6. 安装项目依赖项
python -m pip install \
  absl-py aiohttp aiosignal antlr4-python3-runtime async-timeout blessings blobfile \
  boto3 botocore cachetools clean-fid configargparse datasets dill docker-pycreds

python -m pip install \
  einops freia frozenlist ftfy fvcore gdown gitdb gitpython google-auth \
  google-auth-oauthlib gpustat grpcio huggingface-hub idna imageio-ffmpeg iopath \
  jmespath

python -m pip install \
  kornia lmdb lpips markdown ml-collections multidict multiprocess munch \
  nvidia-ml-py3 oauthlib omegaconf opencv-python pathtools portalocker promise \
  protobuf pyarrow

python -m pip install \
  pyasn1 pyasn1-modules pydeprecate pytorch-fid pytorch-lightning requests \
  requests-oauthlib responses rsa s3transfer sacremoses sentry-sdk setproctitle \
  shortuuid smmap tabulate

python -m pip install \
  tensorboard tensorboard-data-server tensorboard-plugin-wit tensorboardx \
  termcolor timm tokenizers torchdiffeq torchmetrics transformers trimesh \
  typing-extensions wandb xxhash yacs yarl

# 7. 安装外部依赖库 taming-transformers
cd ../
if [ ! -d "taming-transformers" ]; then
    git clone https://github.com/CompVis/taming-transformers.git
fi
cd taming-transformers/
python -m pip install -e .
cd ../

echo ""
echo "Environment setup complete!"
echo "To activate the environment, run: conda activate $ENV_NAME"