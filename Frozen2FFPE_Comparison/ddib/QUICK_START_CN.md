# DDIB (Dual Diffusion Implicit Bridges) - 快速使用指南

## 项目功能

DDIB 是一个基于扩散模型的 **Image-to-Image Translation** 方法，特点：
- ✅ **不需要成对数据**（Unpaired）
- ✅ **无需联合训练**：源域和目标域的模型独立训练
- ✅ **两步翻译过程**：源→潜在表示 → 目标
- ✅ **循环一致性**：A→B→A 回到原点
- ✅ **适用于合成数据和真实图像**

## 快速开始（只做生成，无需训练）

### 第 1 步：下载预训练模型

```bash
python download.py --exp synthetic
```

这会下载所有预训练的合成数据模型（~300MB）到 `models/synthetic/`

### 第 2 步：运行翻译

```bash
# 最简单的方式
bash generate.sh

# 或指定 GPU
bash generate.sh 0 translation

# 采样生成新数据
bash generate.sh 0 sample
```

### 第 3 步：查看结果

翻译结果保存在 `experiments/images/` 下：
- `scatter_source.png` - 源域数据可视化
- `scatter_target.png` - 翻译后的目标域
- `scatter_latent.png` - 中间潜在表示
- `.npy` 文件 - 原始数据

## 完整命令说明

### 方式 1：使用 `generate.sh`（推荐初学者）

**交互式翻译**：
```bash
bash generate.sh 0 translation
# 按提示选择源域和目标域
```

**采样**：
```bash
bash generate.sh 0 sample
# 按提示选择数据类型和采样数量
```

### 方式 2：使用 `run.sh`（完整功能）

**帮助信息**：
```bash
bash run.sh help
```

**训练模型**（需要数小时）：
```bash
# 训练任务 0（Moons）
bash run.sh train synthetic 0 0
```

**采样**：
```bash
# 采样任务 1（Checkerboards），80000 个样本
bash run.sh sample synthetic 0 1 80000
```

**翻译**：
```bash
# Moons (0) -> Checkerboards (1)
bash run.sh translation synthetic 0 0 1
```

**验证循环一致性**：
```bash
# Moons -> Checkerboards -> Moons
bash run.sh cycle synthetic 0 0 1
```

### 方式 3：直接调用 Python 脚本

**翻译**：
```bash
python scripts/synthetic_translation.py \
  --num_res_blocks 3 \
  --diffusion_steps 4000 \
  --batch_size 30000 \
  --source 0 \
  --target 1
```

**采样**：
```bash
python scripts/synthetic_sample.py \
  --num_res_blocks 3 \
  --diffusion_steps 4000 \
  --batch_size 20000 \
  --num_samples 80000 \
  --task 1
```

## 合成数据类型

| ID | 名称 | 说明 |
|----|----|------|
| 0 | Moons | 两个半月形弯曲分布 |
| 1 | Checkerboards | 棋盘式网格分布 |
| 2 | Rings | 同心圆形分布 |
| 3 | Squares | 同心方形分布 |
| 4 | Parallel Rings | 平行圆形分布 |
| 5 | Parallel Squares | 平行方形分布 |

## 只做生成的常见用法

### 用法 1：生成翻译样本

```bash
# 准备模型
python download.py --exp synthetic

# 执行翻译（会使用预训练模型）
bash run.sh translation synthetic 0 0 1

# 查看结果
ls experiments/images/translation_0_1/
```

### 用法 2：采样生成数据

```bash
# 从 Checkerboards 采样 50000 个点
bash run.sh sample synthetic 0 1 50000

# 查看采样结果
cat experiments/images/scatter_Checkerboards.png
```

### 用法 3：验证翻译质量（循环一致性）

```bash
# 验证 Moons -> Checkerboards -> Moons
bash run.sh cycle synthetic 0 0 1

# 对比结果（原始 Moons 和循环后的 Moons）
ls experiments/images/translation_0_1/scatter_source.png
ls experiments/images/translation_1_0/scatter_target.png
```

## 关键参数

```bash
--num_res_blocks       # ResBlock 数量（通常 3）
--diffusion_steps      # 扩散过程步数（通常 4000）
--batch_size           # 批次大小（需要足够显存，通常 20000-30000）
--noise_schedule       # 噪声调度（linear）
--source               # 源域 ID (0-5)
--target               # 目标域 ID (0-5)
--num_samples          # 采样样本数
--task                 # 任务 ID (0-5)
```

## ImageNet 真实图像翻译

**注意**：真实图像翻译需要：
1. 预训练的扩散模型
2. 预训练的分类器
3. ImageNet 验证集

详见原始 README.md 中的 "ImageNet Translation" 部分。

## GPU 显存要求

| 任务 | 显存需求 |
|------|---------|
| 翻译（合成） | ~4GB |
| 采样 | ~4GB |
| 训练（合成） | ~6GB |
| ImageNet 翻译 | ~12GB+ |

## 常见问题

### Q: 需要训练模型吗？
**A**: 不需要！直接运行 `python download.py --exp synthetic` 下载预训练模型，然后用 `bash generate.sh` 进行翻译即可。

### Q: 可以处理真实图像吗？
**A**: 可以，但需要：
1. 自己训练扩散模型或下载预训练模型
2. 准备 ImageNet 验证集
3. 使用 `imagenet_translation.py` 脚本

### Q: 翻译需要多久？
**A**: 合成数据翻译通常几分钟。真实图像取决于分辨率和模型大小，可能需要更长时间。

### Q: 输出尺寸是多少？
**A**: 合成数据是 2D 点云（.npy）。真实图像翻译输出原始分辨率图像。

### Q: 如何修改超参数？
**A**: 编辑脚本中的参数，或在命令行传入：
```bash
python scripts/synthetic_translation.py \
  --batch_size 40000 \
  --diffusion_steps 5000 \
  --source 0 --target 1
```

## 输出文件说明

### 翻译任务输出
```
experiments/images/translation_0_1/
├── source.npy              # 源域数据
├── scatter_source.png      # 源域散点图
├── heatmap_source.png      # 源域热力图
├── latent.npy              # 潜在表示
├── scatter_latent.png      # 潜在表示散点图
├── target.npy              # 翻译后的目标
├── scatter_target.png      # 翻译结果散点图
└── heatmap_target.png      # 翻译结果热力图
```

### 采样输出
```
experiments/images/
├── points_Checkerboards.npy     # 采样数据
├── scatter_Checkerboards.png    # 散点图
└── heatmap_Checkerboards.png    # 热力图
```

## 更多信息

- **原始论文**：[ICLR 2023 - DDIB](https://openreview.net/forum?id=5HLoTvVGDe)
- **arXiv**：[https://arxiv.org/abs/2203.08382](https://arxiv.org/abs/2203.08382)
- **GitHub**：[https://github.com/suxuann/ddib](https://github.com/suxuann/ddib)
- **在线 Colab**：[Try it online](https://colab.research.google.com/drive/1-AC-z3DKSpgtCwbt7gASSGNtQOFM0BT6?usp=sharing)

## 建议流程

### 初次使用
1. ✅ 下载模型：`python download.py --exp synthetic`
2. ✅ 尝试交互生成：`bash generate.sh`
3. ✅ 查看结果：`ls experiments/images/`

### 批量处理
1. 使用 `run.sh` 脚本自动化多个翻译任务
2. 修改批次大小以加速处理
3. 使用 GPU 列表进行并行处理

祝你使用愉快！🚀
