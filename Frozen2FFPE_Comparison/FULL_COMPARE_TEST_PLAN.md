# Frozen2FFPE 全量Compare测试计划

**创建时间**: 2026-04-18  
**测试范围**: 仅训练阶段 (train only)  
**数据集**: LUAD 和 LUSC  
**使用GPU**: 2, 3

---

## 一、测试概述

### 1.1 测试目标
- 对比7个模型在LUAD和LUSC两个数据集上的训练效果
- 只运行训练阶段，使用train数据集
- 保持原始论文/代码的超参数设置

### 1.2 模型列表
1. **AI-FFPE** - 基于GAN的方法
2. **CycleGAN** - 经典的cycle-consistency方法
3. **CUT** (Contrastive Unpaired Translation) - 对比学习方法
4. **DDIB** - 基于扩散模型的方法
5. **F2F-LDM** - 基于Latent Diffusion的方法
6. **ContourDiff** - 带轮廓引导的扩散模型
7. **UNSB** - Unpaired Schrödinger Bridge方法

---

## 二、数据集配置

### 2.1 LUAD数据集
- **路径**: `/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_1000_unified`
- **训练图片数**: 1600张 (train/A: 800张 + train/B: 800张)
- **结构**:
  ```
  LUAD_1000_unified/
  ├── train/
  │   ├── A/          # Frozen (源域)
  │   ├── B/          # FFPE (目标域)
  │   ├── A_contours/ # Frozen轮廓 (ContourDiff需要)
  │   ├── B_contours/ # FFPE轮廓
  │   └── metadata.csv # F2F-LDM需要
  └── test/
      ├── A/
      └── testA/
  ```

### 2.2 LUSC数据集
- **路径**: `/media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset`
- **训练图片数**: ~129,167张 (trainA + trainB)
- **结构**:
  ```
  LUSC_dataset/
  ├── trainA/  # Frozen (源域)
  ├── trainB/  # FFPE (目标域)
  ├── testA/
  ├── testB/
  ├── valA/
  └── valB/
  ```
- **注意**: LUSC数据集需要创建unified格式以匹配模型需求

---

## 三、超参数配置

### 3.1 通用超参数
- **训练轮数**: 20 epochs (大部分模型: 10 epochs + 10 epochs decay)
- **批次大小**: 1 (所有模型)
- **图像尺寸**: 256×256
- **保存频率**: 每5个epoch保存一次checkpoint

### 3.2 各模型超参数

#### CycleGAN
```bash
--batch_size 1
--load_size 256
--crop_size 256
--n_epochs 10
--n_epochs_decay 10
--save_epoch_freq 5
```

#### CUT
```bash
--CUT_mode CUT
--batch_size 1
--load_size 256
--crop_size 256
--n_epochs 10
--n_epochs_decay 10
--save_epoch_freq 5
```

#### DDIB
```bash
--image_size 256
--num_channels 128
--num_res_blocks 2
--batch_size 1
--num_train_epochs 20
--save_interval 5000
```

#### F2F-LDM
```bash
--resolution=512
--train_batch_size=1
--rank=8
--max_train_steps=16000
--checkpointing_steps=1000
--learning_rate=1e-04
--lr_scheduler="constant"
```

#### ContourDiff
- 需要先运行预处理生成轮廓
- 使用train/B作为训练数据，train/A作为验证

#### AI-FFPE & UNSB
- 参考各自的训练脚本配置

---

## 四、执行计划

### 4.1 准备工作

#### Step 1: 创建LUSC unified数据集
```bash
# 需要创建类似LUAD_1000_unified的结构
mkdir -p /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_unified/train/{A,B}
mkdir -p /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_unified/test/{A,testA}

# 复制或链接数据
ln -s /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset/trainA/* \
      /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_unified/train/A/
ln -s /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset/trainB/* \
      /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_unified/train/B/
ln -s /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset/testA/* \
      /media/share/HDD_16T_1/AIFFPE/datasets/LUSC_unified/test/A/
```

#### Step 2: 修改训练脚本
为每个模型创建两个版本的训练脚本:
- `{MODEL}_train_LUAD.sh` - 使用LUAD数据集
- `{MODEL}_train_LUSC.sh` - 使用LUSC数据集

主要修改:
- `--dataroot` 或 `--data_dir` 路径
- `--name` 参数 (luad-xxx-1000 → lusc-xxx)
- checkpoint保存路径

#### Step 3: 配置GPU使用
- 修改 `run_all_experiments.py` 中的 `AVAILABLE_GPUS = [2, 3]`
- 确保脚本使用 `CUDA_VISIBLE_DEVICES` 环境变量

### 4.2 执行顺序

#### 阶段1: LUAD数据集训练 (GPU 2)
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
CUDA_VISIBLE_DEVICES=2 python run_all_experiments.py --dataset LUAD
```

**预计时长**: 
- 每个模型约2-4小时 (取决于模型复杂度)
- 7个模型串行: ~14-28小时
- **总计**: 约1-1.5天

#### 阶段2: LUSC数据集训练 (GPU 3)
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
CUDA_VISIBLE_DEVICES=3 python run_all_experiments.py --dataset LUSC
```

**预计时长**:
- LUSC数据集更大 (~129k vs 3.2k images)
- 每个epoch时间约为LUAD的40倍
- 每个模型约80-160小时
- **总计**: 约23-47天 (串行)

#### 并行执行 (推荐)
同时在GPU 2和GPU 3上运行:
```bash
# Terminal 1 (GPU 2 - LUAD)
CUDA_VISIBLE_DEVICES=2 python run_all_experiments.py --dataset LUAD

# Terminal 2 (GPU 3 - LUSC)
CUDA_VISIBLE_DEVICES=3 python run_all_experiments.py --dataset LUSC
```

**总时长**: 约23-47天 (取决于LUSC训练速度)

---

## 五、时间预估详细分析

### 5.1 单个epoch时间估算

假设GPU性能: RTX 3090/4090级别

#### LUAD (3200张图片, batch_size=1)
- **GAN类模型** (CycleGAN, CUT, AI-FFPE): ~10-15分钟/epoch
- **扩散模型** (DDIB, ContourDiff, F2F-LDM): ~20-30分钟/epoch
- **UNSB**: ~15-20分钟/epoch

#### LUSC (129,167张图片, batch_size=1)
- **GAN类模型**: ~400-600分钟/epoch (6.7-10小时)
- **扩散模型**: ~800-1200分钟/epoch (13-20小时)
- **UNSB**: ~600-800分钟/epoch (10-13小时)

### 5.2 完整训练时间

#### LUAD (20 epochs)
| 模型 | 单epoch | 20 epochs | 备注 |
|------|---------|-----------|------|
| CycleGAN | 12分钟 | 4小时 | GAN |
| CUT | 12分钟 | 4小时 | GAN |
| AI-FFPE | 15分钟 | 5小时 | GAN |
| DDIB | 25分钟 | 8.3小时 | Diffusion |
| ContourDiff | 30分钟 | 10小时 | Diffusion+Contour |
| F2F-LDM | 25分钟 | 8.3小时 | Latent Diffusion |
| UNSB | 18分钟 | 6小时 | Bridge |
| **总计** | - | **45.6小时** | **~2天** |

#### LUSC (20 epochs)
| 模型 | 单epoch | 20 epochs | 备注 |
|------|---------|-----------|------|
| CycleGAN | 8小时 | 160小时 | 6.7天 |
| CUT | 8小时 | 160小时 | 6.7天 |
| AI-FFPE | 10小时 | 200小时 | 8.3天 |
| DDIB | 16小时 | 320小时 | 13.3天 |
| ContourDiff | 20小时 | 400小时 | 16.7天 |
| F2F-LDM | 16小时 | 320小时 | 13.3天 |
| UNSB | 12小时 | 240小时 | 10天 |
| **总计** | - | **1800小时** | **75天** |

### 5.3 并行执行总时长

**方案1: 两个GPU并行 (GPU 2: LUAD, GPU 3: LUSC)**
- LUAD完成: ~2天
- LUSC完成: ~75天
- **总时长**: **75天**

**方案2: 两个GPU都跑LUSC (交替运行不同模型)**
- 可以将7个模型分配到2个GPU
- GPU 2: CycleGAN, CUT, AI-FFPE, DDIB (4个)
- GPU 3: ContourDiff, F2F-LDM, UNSB (3个)
- **总时长**: ~40-45天

---

## 六、监控与日志

### 6.1 日志文件
所有日志保存在: `/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/`

- `{MODEL}_train.log` - 训练日志
- `{MODEL}_test.log` - 测试日志
- `{MODEL}_preprocess.log` - 预处理日志 (ContourDiff)

### 6.2 状态文件
`experiment_state.json` - 记录每个实验的状态:
```json
{
  "CycleGAN_LUAD": {
    "status": "running",
    "gpu": 2,
    "start_time": "2026-04-18T10:00:00",
    "current_epoch": 5
  }
}
```

### 6.3 监控命令
```bash
# 查看GPU使用情况
watch -n 1 nvidia-smi

# 查看训练日志
tail -f experiment_logs/CycleGAN_train.log

# 查看实验状态
cat experiment_state.json | jq

# 查看checkpoint
ls -lh {MODEL}/checkpoints/
```

---

## 七、注意事项

### 7.1 数据集差异
- LUAD: 小数据集 (3.2k), 适合快速验证
- LUSC: 大数据集 (129k), 训练时间长，需要充足的存储空间

### 7.2 存储需求
- 每个模型checkpoint: ~500MB - 2GB
- 7个模型 × 2个数据集 × 4个checkpoint (每5 epochs): ~56-224GB
- 建议预留: **300GB** 存储空间

### 7.3 中断恢复
- 所有脚本支持断点续训
- 自动检测最新checkpoint并继续训练
- 可以随时Ctrl+C中断，状态会保存

### 7.4 超参数验证
- 当前配置基于现有脚本
- 需要与GitHub原始仓库对比验证:
  - [AI-FFPE](https://github.com/DeepMIALab/AI-FFPE)
  - [F2F-LDM](https://github.com/minhmanho/f2f_ldm)
  - CycleGAN, CUT等标准方法

---

## 八、下一步行动

### 立即执行
1. ✅ 确认GPU 2和3可用
2. ⬜ 创建LUSC unified数据集
3. ⬜ 修改训练脚本支持LUAD/LUSC切换
4. ⬜ 验证超参数与原始代码一致
5. ⬜ 启动LUAD训练 (GPU 2)
6. ⬜ 启动LUSC训练 (GPU 3)

### 后续工作
7. ⬜ 监控训练进度
8. ⬜ 定期检查日志和checkpoint
9. ⬜ 训练完成后运行测试
10. ⬜ 收集和分析结果

---

## 九、联系与支持

如有问题，请查看:
- 实验日志: `experiment_logs/`
- 状态文件: `experiment_state.json`
- 原始文档: `AUTO_RUN_GUIDE.md`, `DATA_SPLIT_SUMMARY.md`

---

**预计总时长**: 75天 (并行执行LUAD+LUSC)  
**建议**: 先运行LUAD验证流程正确性，再启动LUSC长时间训练
