# CycleGAN 自定义图像域训练和测试 - 完整指南

## 项目功能

CycleGAN 是用于 **无成对图像翻译** 的深度学习模型，特点：
- ✅ 无需成对数据（Unpaired）
- ✅ 循环一致性保证翻译质量
- ✅ 双向翻译（A→B 和 B→A）
- ✅ 支持任意类型图像域翻译

## 快速开始

### 完整流程（5 步）

```bash
# 步骤 1：准备数据目录
bash cyclegan_custom.sh setup

# 步骤 2：放入你的数据
cp /source/images/*.jpg datasets/custom_domain/trainA/
cp /target/images/*.jpg datasets/custom_domain/trainB/
cp /source/test/*.jpg datasets/custom_domain/testA/
cp /target/test/*.jpg datasets/custom_domain/testB/

# 步骤 3：训练模型（需要数小时至数天）
bash cyclegan_custom.sh train 0

# 步骤 4：测试模型
bash cyclegan_custom.sh test 0

# 步骤 5：查看结果
results/custom_domain_cyclegan/
```

## 详细说明

### 第 1 步：准备数据

```bash
bash cyclegan_custom.sh setup
```

这会创建：
```
datasets/custom_domain/
├── trainA/          # 域 A 训练图像
├── trainB/          # 域 B 训练图像
├── testA/           # 域 A 测试图像
└── testB/           # 域 B 测试图像
```

**数据要求**：
- 图像格式：`.jpg`, `.png`
- 推荐数量：各 100-1000 张
- 推荐分辨率：256×256 或 512×512
- **无需对齐或配对**

### 第 2 步：放入你的数据

```bash
# 域 A（源域 - 要翻译的图像）
cp /path/to/sourceA/*.jpg datasets/custom_domain/trainA/
cp /path/to/sourceA_test/*.jpg datasets/custom_domain/testA/

# 域 B（目标域 - 风格参考）
cp /path/to/targetB/*.jpg datasets/custom_domain/trainB/
cp /path/to/targetB_test/*.jpg datasets/custom_domain/testB/
```

### 第 3 步：训练模型

```bash
# 基础用法
bash cyclegan_custom.sh train 0

# 自定义参数
IMAGE_SIZE=512 BATCH_SIZE=2 N_EPOCHS=50 bash cyclegan_custom.sh train 0

# 指定 GPU
bash cyclegan_custom.sh train 1  # 使用 GPU 1
```

**参数说明**：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `IMAGE_SIZE` | 256 | 图像尺寸（256 或 512） |
| `BATCH_SIZE` | 1 | 批次大小（显存限制） |
| `N_EPOCHS` | 100 | 训练轮数 |
| `N_EPOCHS_DECAY` | 100 | 学习率衰减轮数 |
| `LR` | 0.0002 | 初始学习率 |
| `LAMBDA_CYCLE` | 10.0 | 循环一致性损失权重 |
| `LAMBDA_IDENTITY` | 0.5 | 身份映射损失权重 |

**训练时间估计**：
- 256×256，100 epochs：8-16 小时（单 GPU）
- 512×512，100 epochs：24-48 小时（单 GPU）

**输出**：
- 模型保存在 `checkpoints/custom_domain_cyclegan/`
- 训练日志和可视化在 `checkpoints/custom_domain_cyclegan/web/`

### 第 4 步：继续训练

若训练中断，可从上次中断处继续：

```bash
bash cyclegan_custom.sh train_resume 0
```

### 第 5 步：测试模型

```bash
bash cyclegan_custom.sh test 0
```

**输出**：
```
results/custom_domain_cyclegan/
├── test_latest/
│   ├── index.html          # 可视化结果（用浏览器打开）
│   ├── images/             # 生成的图像
│   │   ├── real_A/
│   │   ├── fake_B/         # A→B 翻译结果
│   │   ├── rec_A/
│   │   ├── real_B/
│   │   ├── fake_A/         # B→A 翻译结果
│   │   └── rec_B/
│   └── ...
```

### 第 6 步：单张图像推理

```bash
# 推理单张图像
bash cyclegan_custom.sh demo 0 /path/to/image.jpg

# 结果保存在
results/custom_domain_cyclegan/single_latest/images/
```

## 自定义配置

### 使用环境变量自定义

```bash
# 自定义数据集名称
DATASET_NAME=my_dataset bash cyclegan_custom.sh setup

# 自定义图像尺寸
IMAGE_SIZE=512 bash cyclegan_custom.sh train 0

# 自定义批次大小（需要足够显存）
BATCH_SIZE=4 bash cyclegan_custom.sh train 0

# 自定义训练轮数和学习率
N_EPOCHS=50 LR=0.0001 bash cyclegan_custom.sh train 0

# 自定义损失权重
LAMBDA_CYCLE=15.0 LAMBDA_IDENTITY=1.0 bash cyclegan_custom.sh train 0

# 组合使用
DATASET_NAME=my_data IMAGE_SIZE=512 BATCH_SIZE=2 \
  N_EPOCHS=50 LR=0.0001 LAMBDA_CYCLE=15.0 \
  bash cyclegan_custom.sh train 0
```

## 显存和性能

### GPU 显存要求

| 图像尺寸 | 批次大小 | 显存需求 |
|---------|---------|---------|
| 256×256 | 1 | ~2GB |
| 256×256 | 4 | ~6GB |
| 512×512 | 1 | ~6GB |
| 512×512 | 2 | ~10GB |

### 优化建议

**显存不足**：
```bash
# 减小图像尺寸
IMAGE_SIZE=256 bash cyclegan_custom.sh train 0

# 减小批次大小
BATCH_SIZE=1 bash cyclegan_custom.sh train 0
```

**加速训练**：
```bash
# 减少训练轮数
N_EPOCHS=50 bash cyclegan_custom.sh train 0

# 增加批次大小（如显存允许）
BATCH_SIZE=4 bash cyclegan_custom.sh train 0

# 使用更小的图像
IMAGE_SIZE=256 bash cyclegan_custom.sh train 0
```

## 模型评估

### 计算 FID 分数

```bash
# 先安装依赖
pip install pytorch-fid clean-fid

# 计算 FID
bash cyclegan_custom.sh eval_model 0
```

### 定性评估

1. **查看训练过程**：
   ```bash
   # 用浏览器打开
   checkpoints/custom_domain_cyclegan/web/index.html
   ```

2. **查看测试结果**：
   ```bash
   results/custom_domain_cyclegan/test_latest/index.html
   ```

## 故障排查

### Q1：显存不足

**错误信息**：`RuntimeError: CUDA out of memory`

**解决方案**：
```bash
# 减小批次和图像尺寸
IMAGE_SIZE=256 BATCH_SIZE=1 bash cyclegan_custom.sh train 0
```

### Q2：找不到数据

**错误信息**：`No images found`

**检查**：
```bash
# 确认数据路径
ls datasets/custom_domain/trainA/
ls datasets/custom_domain/trainB/

# 确认文件格式
file datasets/custom_domain/trainA/*.jpg
```

### Q3：模型训练中断

**恢复训练**：
```bash
bash cyclegan_custom.sh train_resume 0
```

### Q4：测试时找不到模型

**确保模型已训练**：
```bash
ls checkpoints/custom_domain_cyclegan/

# 如果为空，先训练模型
bash cyclegan_custom.sh train 0
```

## 高级用法

### 多 GPU 训练

编辑脚本，使用 `torchrun`：

```bash
torchrun --nproc_per_node=4 train.py --dataroot ./datasets/custom_domain ...
```

### 使用不同的归一化

```bash
# 批量归一化（BatchNorm）
NORM_LAYER=batch bash cyclegan_custom.sh train 0

# 实例归一化（InstanceNorm，默认）
NORM_LAYER=instance bash cyclegan_custom.sh train 0
```

### 调整损失函数

```bash
# 增加循环一致性权重（更强的约束）
LAMBDA_CYCLE=20.0 bash cyclegan_custom.sh train 0

# 增加身份损失（保留颜色）
LAMBDA_IDENTITY=1.0 bash cyclegan_custom.sh train 0
```

### 从预训练模型继续训练

编辑 `train.py`，添加 `--pretrained_model_path` 参数

## 输出文件说明

### 模型权重

```
checkpoints/custom_domain_cyclegan/
├── latest_net_G_A.pth         # 生成器 A→B
├── latest_net_G_B.pth         # 生成器 B→A
├── latest_net_D_A.pth         # 判别器 A
├── latest_net_D_B.pth         # 判别器 B
├── latest_net_G_A_optimizer.pth
├── latest_net_G_B_optimizer.pth
├── {epoch}_net_G_A.pth        # 按 epoch 保存的模型
└── web/                        # 训练可视化
    └── index.html
```

### 测试结果

```
results/custom_domain_cyclegan/test_latest/
├── index.html                 # 交互式结果查看
└── images/
    ├── real_A/               # 真实 A 域图像
    ├── fake_B/               # A→B 翻译结果
    ├── rec_A/                # B→A→B 循环
    ├── real_B/               # 真实 B 域图像
    ├── fake_A/               # B→A 翻译结果
    └── rec_B/                # A→B→A 循环
```

## 常见问题

**Q：需要多长时间？**
- 256×256 图像：8-16 小时（单 GPU）
- 512×512 图像：24-48 小时（单 GPU）
- 可通过增加 GPU 数量加速

**Q：可以中断并继续吗？**
- 可以，使用 `bash cyclegan_custom.sh train_resume 0`

**Q：需要成对数据吗？**
- 不需要，CycleGAN 支持无成对（unpaired）翻译

**Q：如何改善翻译质量？**
- 增加训练数据数量
- 增加训练轮数（N_EPOCHS）
- 调整损失权重（LAMBDA_CYCLE）
- 使用更高分辨率（512×512）

**Q：可以用于视频吗？**
- 可以，提取视频帧后逐帧处理即可

**Q：如何保存特定 epoch 的模型？**
- 模型按 epoch 自动保存在 `checkpoints/` 目录
- 在 `test.py` 中指定 `--epoch` 参数

## 下一步

1. ✅ 准备你的数据集
2. ✅ 运行 `bash cyclegan_custom.sh setup`
3. ✅ 放入你的图像
4. ✅ 训练模型
5. ✅ 评估翻译结果

## 参考资源

- **CycleGAN 论文**：[Unpaired Image-to-Image Translation using Cycle-Consistent Adversarial Networks](https://arxiv.org/abs/1703.10593)
- **官方 GitHub**：https://github.com/junyanz/pytorch-CycleGAN-and-pix2pix
- **项目网站**：https://junyanz.github.io/CycleGAN/

祝你使用愉快！🚀
