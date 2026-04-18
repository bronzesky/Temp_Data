# DDIB 自定义图像域训练和翻译 - 完整指南

## 快速开始

### 完整流程（5 步）

```bash
# 步骤 1：准备数据目录
bash train_custom.sh setup_data

# 步骤 2：放入你的图像
cp /你的源域图像/*.jpg data/domain_source/
cp /你的目标域参考图像/*.jpg data/domain_target/

# 步骤 3：训练源域模型（需要数小时）
bash train_custom.sh train_source 0

# 步骤 4：训练目标域模型（需要数小时）
bash train_custom.sh train_target 0

# 步骤 5：进行翻译
bash train_custom.sh translate 0

# 查看结果
ls experiments/custom/translated/
```

## 详细说明

### 第 1 步：准备数据

```bash
bash train_custom.sh setup_data
```

这会创建：
```
data/
  domain_source/     # 放入源域图像
  domain_target/     # 放入目标域参考图像
```

**数据要求**：
- 图像格式：`.jpg`, `.png`, `.jpeg`
- 推荐数量：各 100-1000 张
- 推荐分辨率：256×256 或 512×512
- 无需成对数据

### 第 2 步：放入你的数据

```bash
# 源域图像（要翻译的图像）
cp /path/to/source_images/*.jpg data/domain_source/

# 目标域图像（参考/目标风格）
cp /path/to/target_images/*.jpg data/domain_target/
```

### 第 3 步：训练源域模型

```bash
# 基础用法
bash train_custom.sh train_source 0

# 自定义参数
IMAGE_SIZE=512 BATCH_SIZE=4 bash train_custom.sh train_source 0

# 指定不同的 GPU
bash train_custom.sh train_source 1  # 使用 GPU 1
```

**参数说明**：
- `IMAGE_SIZE`：图像尺寸（256 或 512，默认 256）
- `BATCH_SIZE`：批次大小（根据显存调整，默认 8）
- `LR`：学习率（默认 1e-4）
- `EPOCHS`：训练轮数（默认 100）

**输出**：
- 模型保存在 `models/custom/source/`
- 日志和检查点保存在 `models/custom/source/logs/`

### 第 4 步：训练目标域模型

```bash
# 基础用法
bash train_custom.sh train_target 0

# 自定义参数（与源域保持一致）
IMAGE_SIZE=512 BATCH_SIZE=4 bash train_custom.sh train_target 0
```

### 第 5 步：进行翻译

```bash
# 基础用法
bash train_custom.sh translate 0

# 输出位置
ls experiments/custom/
# ├── translated/      # 翻译后的图像
# ├── source/          # 原始源域图像
# └── reference/       # 目标域参考图像
```

## 一键运行完整流程

如果数据已准备好：

```bash
bash train_custom.sh full_pipeline 0
```

这会自动执行：
1. 训练源域模型
2. 训练目标域模型
3. 进行翻译

## 自定义配置

### 环境变量配置

```bash
# 自定义域名称
SOURCE_NAME=medical TARGET_NAME=histology bash train_custom.sh train_source 0

# 自定义图像尺寸和批次大小
IMAGE_SIZE=512 BATCH_SIZE=4 bash train_custom.sh train_source 0

# 自定义训练参数
IMAGE_SIZE=512 LR=5e-5 EPOCHS=50 bash train_custom.sh train_source 0

# 组合使用
SOURCE_NAME=my_source TARGET_NAME=my_target \
  IMAGE_SIZE=512 BATCH_SIZE=4 LR=1e-4 EPOCHS=100 \
  bash train_custom.sh train_source 0
```

### 可用环境变量

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `SOURCE_NAME` | `domain_source` | 源域名称 |
| `TARGET_NAME` | `domain_target` | 目标域名称 |
| `IMAGE_SIZE` | 256 | 图像尺寸 (256 或 512) |
| `BATCH_SIZE` | 8 | 批次大小 |
| `LR` | 1e-4 | 学习率 |
| `EPOCHS` | 100 | 训练轮数 |
| `NUM_RES_BLOCKS` | 2 | ResBlock 数量 |
| `DIFFUSION_STEPS` | 1000 | 扩散步数 |

## 显存要求

| 任务 | 图像尺寸 | 批次大小 | 显存需求 |
|------|---------|---------|---------|
| 训练 | 256×256 | 8 | ~6GB |
| 训练 | 256×256 | 4 | ~4GB |
| 训练 | 512×512 | 2 | ~8GB |
| 翻译 | 256×256 | - | ~4GB |
| 翻译 | 512×512 | - | ~6GB |

**显存不足的解决方案**：
- 减小 `BATCH_SIZE`
- 使用 `IMAGE_SIZE=256`
- 增加 `NUM_RES_BLOCKS=1`

## 循环一致性验证

验证翻译质量（A→B→A）：

```bash
bash train_custom.sh cycle 0
```

这会进行：
1. 源域 → 目标域
2. 目标域 → 源域（循环）

对比结果：
```bash
# 原始源域图像
ls data/domain_source/

# 循环后的源域图像
ls experiments/custom/cycle/step2/translated/
```

## 故障排查

### Q1：显存不足

**错误信息**：`CUDA out of memory`

**解决方案**：
```bash
# 减小批次大小
BATCH_SIZE=2 bash train_custom.sh train_source 0

# 或使用更小的图像
IMAGE_SIZE=256 BATCH_SIZE=4 bash train_custom.sh train_source 0

# 或简化模型
NUM_RES_BLOCKS=1 bash train_custom.sh train_source 0
```

### Q2：找不到数据文件

**错误信息**：`Error: No images found`

**解决方案**：
```bash
# 检查数据路径
ls data/domain_source/
ls data/domain_target/

# 确保文件格式正确
file data/domain_source/*.jpg

# 如需修改路径，编辑 train_custom.sh 中的变量
SOURCE_DATA_DIR="./my_data/source" bash train_custom.sh train_source 0
```

### Q3：模型训练中断

**恢复训练**：
```bash
# 脚本会自动检测和加载最新的检查点
bash train_custom.sh train_source 0
```

### Q4：翻译速度慢

**优化方案**：
- 减少源域图像数量
- 使用 `IMAGE_SIZE=256` 而非 512
- 增加 GPU 数量

## 输出文件说明

### 模型文件
```
models/custom/
├── source/
│   ├── model.pt              # 源域模型
│   ├── ema_0.9999.pt         # EMA 模型（推荐用于推理）
│   └── logs/
│       └── training_logs.txt
└── target/
    ├── model.pt
    ├── ema_0.9999.pt
    └── logs/
```

### 翻译结果
```
experiments/custom/
├── translated/               # 翻译后的图像
│   ├── image_1_translated.jpg
│   ├── image_2_translated.jpg
│   └── ...
├── source/                   # 原始源域图像
│   └── ...
└── reference/                # 目标域参考
    └── ...
```

## 高级用法

### 多 GPU 训练

编辑 `train_custom.sh`，修改分布式设置（需要支持 PyTorch DDP）

### 使用预训练模型

```bash
# 如果已有源域预训练模型
bash train_custom.sh train_target 0  # 只训练目标域

# 然后进行翻译
bash train_custom.sh translate 0
```

### 批量处理多个域对

```bash
# 训练域 1
SOURCE_NAME=domain1 TARGET_NAME=domain2 bash train_custom.sh full_pipeline 0

# 训练域 2
SOURCE_NAME=domain2 TARGET_NAME=domain3 bash train_custom.sh full_pipeline 0
```

## 性能优化建议

### 加速训练
- 增加 `BATCH_SIZE`（如果显存允许）
- 减少 `EPOCHS`（从 100 改为 50）
- 使用 `IMAGE_SIZE=256` 而非 512
- 使用 GPU：多 GPU 数据并行

### 改善翻译质量
- 增加 `EPOCHS`（100-200）
- 增加源域/目标域图像数量
- 增加 `DIFFUSION_STEPS`（从 1000 到 2000）
- 使用 `IMAGE_SIZE=512`

## 常见问题

**Q：需要多长时间？**
- 源域训练：1-4 小时（取决于数据量和图像尺寸）
- 目标域训练：1-4 小时
- 翻译：几分钟到几小时（取决于图像数量）

**Q：可以中断并继续吗？**
- 可以，脚本会自动从最新检查点恢复

**Q：需要成对数据吗？**
- 不需要，DDIB 支持无成对（unpaired）翻译

**Q：如何评估翻译质量？**
- 查看 `experiments/custom/translated/` 中的图像
- 运行循环一致性验证：`bash train_custom.sh cycle 0`

**Q：可以用于真实图像吗？**
- 可以，只需将图像放入 `data/domain_source/` 和 `data/domain_target/`

## 下一步

1. ✅ 准备你的数据集
2. ✅ 运行 `bash train_custom.sh setup_data`
3. ✅ 放入你的图像
4. ✅ 训练模型
5. ✅ 评估翻译结果

祝你使用愉快！🚀

---

## 相关资源

- **DDIB 论文**：[ICLR 2023](https://openreview.net/forum?id=5HLoTvVGDe)
- **arXiv**：[https://arxiv.org/abs/2203.08382](https://arxiv.org/abs/2203.08382)
- **GitHub**：[https://github.com/suxuann/ddib](https://github.com/suxuann/ddib)
