# 快速启动指南 - 更新版

## 数据集信息

**实际数据规模**:
- **LUAD**: `/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset`
  - trainA: 528,775张
  - trainB: ~528,775张 (预估)
  
- **LUSC**: `/media/share/HDD_16T_1/AIFFPE/datasets/LUSC_dataset`
  - trainA: 129,167张
  - trainB: ~129,167张 (预估)

---

## 一、立即开始训练

### 使用快速启动脚本
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash start_parallel_training.sh
```

这将在两个tmux会话中启动:
- **frozen2ffpe_luad**: GPU 2上运行LUAD训练
- **frozen2ffpe_lusc**: GPU 3上运行LUSC训练

---

## 二、预计训练时间 (20 epochs)

### LUAD数据集 (528,775张)
| 模型 | 20 epochs | GPU |
|------|-----------|-----|
| CycleGAN | 55天 | GPU 2 |
| CUT | 55天 | GPU 2 |
| AI-FFPE | 73天 | GPU 2 |
| DDIB | 147天 | GPU 2 |
| UNSB | 110天 | GPU 2 |
| ContourDiff | 183天 | GPU 2 |
| F2F-LDM | 147天 | GPU 2 |
| **串行总计** | **770天** | - |

### LUSC数据集 (129,167张)
| 模型 | 20 epochs | GPU |
|------|-----------|-----|
| CycleGAN | 13.3天 | GPU 3 |
| CUT | 13.3天 | GPU 3 |
| AI-FFPE | 18.3天 | GPU 3 |
| DDIB | 36.7天 | GPU 3 |
| UNSB | 27.5天 | GPU 3 |
| ContourDiff | 45.8天 | GPU 3 |
| F2F-LDM | 36.7天 | GPU 3 |
| **串行总计** | **192天** | - |

**并行执行总时长**: 约**770天** (LUAD完成时间)

---

## 三、推荐方案

### ⚠️ 重要提示
由于LUAD数据集非常大(528k张)，20 epochs训练需要770天，**强烈建议**:

### 方案A: 减少训练轮数 (推荐)
修改脚本中的epochs参数:
- **5 epochs**: 时间缩短到1/4 → LUAD: 192天, LUSC: 48天
- **10 epochs**: 时间缩短到1/2 → LUAD: 385天, LUSC: 96天

修改方法:
```bash
# 编辑训练脚本
vim run_luad_train.sh
# 将 --n_epochs 10 改为 --n_epochs 2
# 将 --n_epochs_decay 10 改为 --n_epochs_decay 3
# 总共5 epochs
```

### 方案B: 只训练重要模型
优先训练这4个模型:
1. CycleGAN (基线)
2. CUT (对比学习)
3. AI-FFPE (医学专用)
4. F2F-LDM (最新方法)

修改方法: 注释掉脚本中不需要的模型部分

### 方案C: 先跑LUSC验证流程
LUSC数据集较小(129k张)，可以先跑完验证流程正确性:
- LUSC 20 epochs: 192天
- 然后根据结果决定LUAD的训练策略

---

## 四、监控训练

### 查看训练进度
```bash
# 进入LUAD训练会话
tmux attach -t frozen2ffpe_luad

# 进入LUSC训练会话
tmux attach -t frozen2ffpe_lusc

# 退出tmux: Ctrl+B 然后按 D
```

### 查看GPU使用
```bash
watch -n 1 nvidia-smi
```

### 查看日志
```bash
# 实时查看
tail -f /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/*.log

# 查看特定模型
tail -f /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/CycleGAN_LUAD_*.log
```

### 查看checkpoint
```bash
# LUAD
ls -lh /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/*/checkpoints/luad-*

# LUSC
ls -lh /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/*/checkpoints/lusc-*
```

---

## 五、修改训练轮数

### 快速修改为5 epochs

#### LUAD脚本
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison

# 备份原脚本
cp run_luad_train.sh run_luad_train_20epochs.sh

# 修改为5 epochs
sed -i 's/--n_epochs 10/--n_epochs 2/g' run_luad_train.sh
sed -i 's/--n_epochs_decay 10/--n_epochs_decay 3/g' run_luad_train.sh
sed -i 's/--num_train_epochs 20/--num_train_epochs 5/g' run_luad_train.sh
sed -i 's/--num_epochs 20/--num_epochs 5/g' run_luad_train.sh
sed -i 's/--max_train_steps=16000/--max_train_steps=4000/g' run_luad_train.sh
```

#### LUSC脚本
```bash
# 备份原脚本
cp run_lusc_train.sh run_lusc_train_20epochs.sh

# 修改为5 epochs
sed -i 's/--n_epochs 10/--n_epochs 2/g' run_lusc_train.sh
sed -i 's/--n_epochs_decay 10/--n_epochs_decay 3/g' run_lusc_train.sh
sed -i 's/--num_train_epochs 20/--num_train_epochs 5/g' run_lusc_train.sh
sed -i 's/--num_epochs 20/--num_epochs 5/g' run_lusc_train.sh
sed -i 's/--max_train_steps=16000/--max_train_steps=4000/g' run_lusc_train.sh
```

---

## 六、常见操作

### 停止训练
```bash
# 停止LUAD
tmux kill-session -t frozen2ffpe_luad

# 停止LUSC
tmux kill-session -t frozen2ffpe_lusc
```

### 恢复训练
所有脚本支持断点续训:
```bash
bash run_luad_train.sh  # 自动从最新checkpoint继续
bash run_lusc_train.sh
```

### 查看tmux会话
```bash
tmux ls
```

---

## 七、存储空间需求

### Checkpoint大小估算
- 每个模型: ~500MB - 2GB
- 保存频率: 每5 epochs
- 7个模型 × 2个数据集 × 4个checkpoint = 56-224GB

**建议预留**: 300GB存储空间

---

## 八、超参数配置

详见 `HYPERPARAMETER_VERIFICATION.md`

**关键配置**:
- batch_size: 1
- 训练轮数: 20 epochs (可调整为5或10)
- 学习率: 0.0002 (GAN) / 1e-04 (Diffusion)
- 图像尺寸: 256×256 / 512×512 (F2F-LDM)

---

## 九、建议的执行流程

### 第1步: 修改为5 epochs (推荐)
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
# 运行上面的sed命令修改epochs
```

### 第2步: 启动训练
```bash
bash start_parallel_training.sh
```

### 第3步: 监控进度
```bash
# 定期检查
tmux attach -t frozen2ffpe_luad
watch -n 60 nvidia-smi
```

### 第4步: 根据结果调整
- 如果5 epochs效果好 → 继续训练到10或20 epochs
- 如果效果不理想 → 调整超参数

---

## 十、时间对比表

| 配置 | LUAD | LUSC | 总时长 |
|------|------|------|--------|
| 20 epochs | 770天 | 192天 | 770天 |
| 10 epochs | 385天 | 96天 | 385天 |
| 5 epochs | 192天 | 48天 | 192天 |

**推荐**: 先用5 epochs快速验证，约6.4个月完成

---

**开始训练**: `bash start_parallel_training.sh`  
**修改epochs**: 见第五节  
**详细时间预估**: 见 `TIME_ESTIMATION_UPDATED.md`
