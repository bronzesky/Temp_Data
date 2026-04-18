# Comparison 方法统一测试脚本

本目录包含了对多个 Frozen-to-FFPE 转换方法的统一测试脚本。

## 数据集准备

所有方法使用统一的数据集：从 LUAD_dataset 中选取 1000 张图片（800 训练 + 200 测试）

### 1. 准备统一数据集

```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python prepare_unified_dataset.py
```

这将创建数据集：`/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified/`

数据集结构：
```
LUAD_1000_unified/
├── train/
│   ├── A/  # 800 张 Frozen 图片
│   └── B/  # 800 张 FFPE 图片
└── test/
    ├── A/  # 200 张 Frozen 图片
    └── B/  # 200 张 FFPE 图片
```

## 环境检查

### 检查所有环境是否安装

```bash
bash check_envs.sh
```

### 已安装的环境 (7/7)

- ✓ AIFFPE - AI-FFPE
- ✓ CUT - Contrastive Unpaired Translation
- ✓ cyclegan - CycleGAN
- ✓ ddib - DDIB
- ✓ UNSB - UNSB
- ✓ contourdiff - ContourDiff
- ✓ f2fldm - F2F-LDM

## 训练和测试脚本

所有脚本位于 `unified_scripts/` 目录下。

### 训练脚本

每个方法训练 20 个 epoch：

```bash
# AI-FFPE
bash unified_scripts/AI-FFPE_train.sh

# CUT
bash unified_scripts/CUT_train.sh

# CycleGAN
bash unified_scripts/CycleGAN_train.sh

# DDIB
bash unified_scripts/DDIB_train.sh

# UNSB
bash unified_scripts/UNSB_train.sh

# ContourDiff (需要先运行预处理)
bash unified_scripts/ContourDiff_preprocess.sh
bash unified_scripts/ContourDiff_train.sh

# F2F-LDM
bash unified_scripts/F2F-LDM_train.sh
```

### 测试脚本

```bash
# AI-FFPE
bash unified_scripts/AI-FFPE_test.sh

# CUT
bash unified_scripts/CUT_test.sh

# CycleGAN
bash unified_scripts/CycleGAN_test.sh

# DDIB
bash unified_scripts/DDIB_test.sh

# UNSB
bash unified_scripts/UNSB_test.sh

# ContourDiff
bash unified_scripts/ContourDiff_test.sh

# F2F-LDM
bash unified_scripts/F2F-LDM_test.sh
```

## 已知问题和注意事项

### 1. ContourDiff
- **需要预处理**: 必须先运行 `ContourDiff_preprocess.sh` 提取图像轮廓
- **依赖**: 需要图像分割模型来提取轮廓
- **环境已配置**: ✓ contourdiff 环境已创建

### 2. F2F-LDM
- **基于 SDXL**: 需要下载 Stable Diffusion XL 预训练模型
- **显存要求高**: 建议至少 24GB 显存
- **需要特殊数据格式**: 需要准备 metadata.csv 文件
- **环境已配置**: ✓ f2fldm 环境已创建

### 3. 其他方法
- AI-FFPE, CUT, CycleGAN, DDIB, UNSB 的环境已安装，可以直接运行

## GPU 设置

所有脚本默认使用 `CUDA_VISIBLE_DEVICES=0`，如需使用其他 GPU，请修改脚本中的设置。

## 输出目录

- 训练检查点: 各方法的 `checkpoints/` 目录
- 测试结果: 各方法的 `results/` 目录

## 参数说明

- `--n_epochs`: 训练轮数（设置为 20）
- `--batch_size`: 批次大小（设置为 1）
- `--load_size`: 加载图像大小（256）
- `--crop_size`: 裁剪图像大小（256）
- `--num_test`: 测试图像数量（200）
