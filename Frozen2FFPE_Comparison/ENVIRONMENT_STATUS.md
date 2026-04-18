# Comparison 方法环境和脚本检查报告

## 环境状态总结

### ✓ 所有环境已安装 (7/7)

1. **AI-FFPE** (环境: AIFFPE) - 已安装 ✓
2. **CUT** (环境: CUT) - 已安装 ✓
3. **CycleGAN** (环境: cyclegan) - 已安装 ✓
4. **DDIB** (环境: ddib) - 已安装 ✓
5. **UNSB** (环境: UNSB) - 已安装 ✓
6. **ContourDiff** (环境: contourdiff) - 已安装 ✓
7. **F2F-LDM** (环境: f2fldm) - 已安装 ✓

### ✗ 已移除的方法

- **Cycle-Diffusion** - 已按要求移除

## 创建的脚本文件

### 数据准备
- `prepare_unified_dataset.py` - 从 LUAD_dataset 选取 1000 张图片（800 训练 + 200 测试）

### 环境检查
- `check_envs.sh` - 检查所有 conda 环境

### 训练和测试脚本 (unified_scripts/)

每个方法都有对应的 train.sh 和 test.sh：

1. `AI-FFPE_train.sh` / `AI-FFPE_test.sh`
2. `CUT_train.sh` / `CUT_test.sh`
3. `CycleGAN_train.sh` / `CycleGAN_test.sh`
4. `DDIB_train.sh` / `DDIB_test.sh`
5. `UNSB_train.sh` / `UNSB_test.sh`
6. `ContourDiff_preprocess.sh` / `ContourDiff_train.sh` / `ContourDiff_test.sh`
7. `F2F-LDM_train.sh` / `F2F-LDM_test.sh`

### 文档
- `unified_scripts/README.md` - 详细使用说明

## 使用流程

### 1. 准备数据集
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python prepare_unified_dataset.py
```

### 2. 验证环境
```bash
bash check_envs.sh
```

所有 7 个环境都已配置完成！

### 3. 运行训练和测试

所有脚本都在 `unified_scripts/` 目录下，例如：
```bash
bash unified_scripts/AI-FFPE_train.sh
bash unified_scripts/AI-FFPE_test.sh
```

## 环境配置详情

### ContourDiff 环境
- Python 3.10
- PyTorch 2.7.1 (CUDA 11.8)
- diffusers, transformers, scipy, opencv-python, scikit-image

### F2F-LDM 环境
- Python 3.10
- PyTorch 2.5.1 (CUDA 12.1)
- diffusers (自定义版本), transformers, pytorch-lightning 2.1.2
- timm, accelerate, datasets

## 已知问题

### ContourDiff
- **原生无法直接运行**: 需要先运行预处理脚本提取图像轮廓
- **依赖**: 需要图像分割模型
- **解决方案**: 先运行 `ContourDiff_preprocess.sh`

### F2F-LDM
- **原生无法直接运行**: 需要特殊的数据格式（metadata.csv）
- **显存要求高**: 基于 SDXL，建议至少 24GB 显存
- **依赖**: 需要下载 Stable Diffusion XL 预训练模型
- **解决方案**: 需要准备 metadata.csv 文件，格式参考原项目

## 统一配置

所有方法使用相同的配置：
- **训练集**: 800 张图片（A 域 + B 域各 800 张）
- **测试集**: 200 张图片（A 域 200 张）
- **训练轮数**: 20 epochs
- **批次大小**: 1
- **图像大小**: 256x256
- **GPU**: CUDA_VISIBLE_DEVICES=0（可修改）

## 下一步操作

1. ✓ 所有环境已配置完成
2. 运行 `python prepare_unified_dataset.py` 准备数据集
3. 对于 ContourDiff，先运行预处理脚本
4. 对于 F2F-LDM，准备 metadata.csv 文件
5. 依次运行各方法的训练脚本
6. 训练完成后运行测试脚本
