# CycleDiffusion 自定义域到域翻译 - 完整使用指南

## 快速开始（3 步）

### 步骤 1：准备数据

```bash
# 创建数据目录
mkdir -p data/my_translation/source_domain
mkdir -p data/my_translation/target_domain

# 将你的源域图像放入 source_domain/
# 将你的目标域参考图像放入 target_domain/
cp /path/to/your/images/*.jpg data/my_translation/source_domain/
cp /path/to/your/reference/*.jpg data/my_translation/target_domain/
```

### 步骤 2：一键运行

```bash
bash run_custom_translation.sh
```

脚本会自动：
- ✓ 验证数据
- ✓ 检查配置文件
- ✓ 检查环境（CUDA、PyTorch）
- ✓ 运行翻译任务
- ✓ 保存结果到 `output/` 目录

### 步骤 3：查看结果

翻译后的图像保存在：
```
output/my_translation_42/
  ├── temp_gen/          # 生成的翻译图像
  ├── temp_ref/          # 参考图像
  └── ...（其他日志文件）
```

## 高级用法

### 自定义数据路径

```bash
# 指定源域和目标域数据路径
bash run_custom_translation.sh /path/to/source /path/to/target 0 42
```

参数说明：
- 第 1 个：源域数据路径（默认：./__demo_data__/source）
- 第 2 个：目标域数据路径（默认：./__demo_data__/target）
- 第 3 个：GPU 编号（默认：0）
- 第 4 个：随机种子（默认：42）

### 自定义图像尺寸

编辑 `run_custom_translation.sh`，修改：
```bash
IMG_SIZE=256  # 改为 512 用于更高分辨率
```

或编辑 `preprocess/my_translation.py`：
```python
self.img_size = 512  # 修改此行
```

### 使用 wandb 监控

编辑 `main.py` 中的 `setup_wandb` 函数，设置你的 wandb 项目：
```python
project=os.getenv("WANDB_PROJECT", "your-project-name"),
entity=os.getenv("WANDB_ENTITY", "your-entity"),
```

### 运行训练/优化

如果要对生成结果进行优化：

```bash
bash run.sh train my_translation 0 42
```

这会：
- 使用扩散模型对源域图像进行迭代优化
- 最大化与目标域的相似性
- 生成更接近目标风格的翻译结果

## 常见问题

### Q1：需要成对数据吗？

**不需要**。CycleDiffusion 支持无成对（unpaired）翻译。源域和目标域图像不需要一一对应。

### Q2：图像尺寸有要求吗？

推荐 256x256 或 512x512。脚本会自动将图像缩放到指定尺寸。

### Q3：没有 GPU 可以运行吗？

可以，但会非常慢。脚本会自动检测 GPU 并使用 CPU 作为备选。

### Q4：需要训练多久？

- **评估/推理**（default）：取决于源域图像数量，通常几分钟
- **优化/训练**：使用 `bash run.sh train ...`，通常需要数小时（1 个 epoch）

### Q5：如何修改超参数？

编辑 `run.sh` 或 `run_custom_translation.sh`，修改以下参数：
```bash
--learning_rate 1e-3       # 学习率
--num_train_epochs 1       # 训练轮数
--per_device_train_batch_size 1  # 批次大小
--gradient_accumulation_steps 4  # 梯度累积步数
```

### Q6：如何修改扩散模型？

在 `config/tasks/my_translation.cfg` 中配置（需要查看源码了解更多选项）。

## 文件结构

```
cycle-diffusion-main/
  ├── run_custom_translation.sh      # 一键运行脚本（你所需）
  ├── prepare_demo_data.sh           # 数据准备脚本
  ├── preprocess/my_translation.py   # 预处理程序
  ├── config/tasks/my_translation.cfg  # 任务配置
  ├── data/
  │   └── my_translation/
  │       ├── source_domain/         # 源域图像
  │       └── target_domain/         # 目标域图像
  └── output/                        # 结果输出
```

## 模板文件说明

| 文件 | 说明 | 是否需要修改 |
|------|------|-----------|
| `run_custom_translation.sh` | 主运行脚本 | 可选（参数已参数化） |
| `preprocess/my_translation.py` | 数据加载器 | 仅需修改数据路径 |
| `config/tasks/my_translation.cfg` | 任务配置 | 通常不需要修改 |

## 调试

### 检查数据是否正确加载

```bash
python -c "
from preprocess.my_translation import DevDataset
from torch.utils.data import DataLoader
dataset = DevDataset(None, None, 'output/cache')
loader = DataLoader(dataset, batch_size=1)
for batch in loader:
    print('Batch keys:', batch.keys())
    print('Image shape:', batch['original_image'].shape)
    break
"
```

### 查看生成的图像

```bash
ls output/my_translation_42/temp_gen/
# 使用图像查看器打开生成的图像
```

## 性能优化

### 使用多 GPU

```bash
# 编辑 run_custom_translation.sh，修改：
export CUDA_VISIBLE_DEVICES=0,1,2,3

# 或直接：
bash run_custom_translation.sh __demo_data__/source __demo_data__/target 0,1,2,3 42
```

### 增加批次大小

在 `run.sh` 中修改：
```bash
--per_device_eval_batch_size 8  # 从 4 改为 8 或更大
```

（需要足够的 GPU 显存）

## 更多信息

- 详细的自定义指南：见 `CUSTOM_TRANSLATION_GUIDE.md`
- 原始项目论文：[CycleDiffusion - ICCV 2023](https://arxiv.org/abs/2210.05559)
- GitHub 仓库：https://github.com/ChenWu98/cycle-diffusion

## 支持

有问题？
1. 检查数据是否正确放入
2. 验证环境中已安装所有依赖
3. 查看输出日志查找具体错误信息

祝你使用愉快！🚀
