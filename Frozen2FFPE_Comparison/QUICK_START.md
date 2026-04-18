# 快速启动指南

## 一、立即开始训练

### 方法1: 使用快速启动脚本 (推荐)
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash start_parallel_training.sh
```

这将自动在两个tmux会话中启动:
- **frozen2ffpe_luad**: GPU 2上运行LUAD训练
- **frozen2ffpe_lusc**: GPU 3上运行LUSC训练

### 方法2: 手动启动
```bash
# Terminal 1 - LUAD (GPU 2)
tmux new -s frozen2ffpe_luad
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash run_luad_train.sh

# Terminal 2 - LUSC (GPU 3)
tmux new -s frozen2ffpe_lusc
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash run_lusc_train.sh
```

---

## 二、监控训练

### 查看训练进度
```bash
# 进入LUAD训练会话
tmux attach -t frozen2ffpe_luad

# 进入LUSC训练会话
tmux attach -t frozen2ffpe_lusc

# 退出tmux (不中断训练): Ctrl+B 然后按 D
```

### 查看GPU使用情况
```bash
watch -n 1 nvidia-smi
```

### 查看日志
```bash
# 实时查看所有日志
tail -f /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/*.log

# 查看特定模型日志
tail -f /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/CycleGAN_LUAD_*.log
```

### 查看checkpoint
```bash
# LUAD checkpoints
ls -lh /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/*/checkpoints/luad-*

# LUSC checkpoints
ls -lh /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/*/checkpoints/lusc-*
```

---

## 三、预计训练时间

### LUAD数据集 (1600张图片)
| 模型 | 单epoch | 20 epochs | GPU |
|------|---------|-----------|-----|
| CycleGAN | 6分钟 | 2小时 | GPU 2 |
| CUT | 6分钟 | 2小时 | GPU 2 |
| AI-FFPE | 8分钟 | 2.7小时 | GPU 2 |
| DDIB | 12分钟 | 4小时 | GPU 2 |
| UNSB | 9分钟 | 3小时 | GPU 2 |
| ContourDiff | 15分钟 | 5小时 | GPU 2 |
| F2F-LDM | 12分钟 | 4小时 | GPU 2 |
| **总计** | - | **22.7小时** | **~1天** |

### LUSC数据集 (129,167张图片)
| 模型 | 单epoch | 20 epochs | GPU |
|------|---------|-----------|-----|
| CycleGAN | 8小时 | 160小时 (6.7天) | GPU 3 |
| CUT | 8小时 | 160小时 (6.7天) | GPU 3 |
| AI-FFPE | 10小时 | 200小时 (8.3天) | GPU 3 |
| DDIB | 16小时 | 320小时 (13.3天) | GPU 3 |
| UNSB | 12小时 | 240小时 (10天) | GPU 3 |
| ContourDiff | 20小时 | 400小时 (16.7天) | GPU 3 |
| F2F-LDM | 16小时 | 320小时 (13.3天) | GPU 3 |
| **总计** | - | **1800小时** | **75天** |

**并行执行总时长**: 约75天 (LUSC完成时，LUAD早已完成)

---

## 四、常见操作

### 停止训练
```bash
# 停止LUAD训练
tmux kill-session -t frozen2ffpe_luad

# 停止LUSC训练
tmux kill-session -t frozen2ffpe_lusc

# 或者进入tmux会话后按 Ctrl+C
```

### 恢复训练
所有脚本支持断点续训，直接重新运行即可:
```bash
bash run_luad_train.sh  # 自动从最新checkpoint继续
bash run_lusc_train.sh
```

### 查看tmux会话列表
```bash
tmux ls
```

### 清理旧的tmux会话
```bash
tmux kill-server  # 杀死所有tmux会话 (慎用!)
```

---

## 五、文件说明

### 训练脚本
- `run_luad_train.sh` - LUAD数据集训练脚本 (GPU 2)
- `run_lusc_train.sh` - LUSC数据集训练脚本 (GPU 3)
- `start_parallel_training.sh` - 并行启动脚本

### 文档
- `QUICK_START.md` - 本文档
- `HYPERPARAMETER_VERIFICATION.md` - 超参数验证文档
- `FULL_COMPARE_TEST_PLAN.md` - 完整测试计划

### 日志和输出
- `experiment_logs/` - 训练日志目录
- `*/checkpoints/` - 各模型的checkpoint目录

---

## 六、注意事项

### LUSC数据集可能的问题
1. **ContourDiff**: 可能缺少轮廓数据，需要先运行预处理
2. **F2F-LDM**: 可能缺少metadata.csv，需要先生成

如果遇到这些问题，脚本会显示警告并跳过该模型。

### 存储空间
- 每个模型checkpoint: ~500MB - 2GB
- 7个模型 × 2个数据集 × 4个checkpoint: ~56-224GB
- **建议预留**: 300GB存储空间

### 中断恢复
- 所有脚本支持断点续训
- 自动检测最新checkpoint并继续训练
- 可以随时Ctrl+C中断，重新运行即可继续

---

## 七、超参数配置

所有超参数已验证，详见 `HYPERPARAMETER_VERIFICATION.md`

**关键配置**:
- **批次大小**: 1 (所有模型)
- **训练轮数**: 20 epochs (GAN类: 10+10 decay)
- **学习率**: 0.0002 (GAN) / 1e-04 (Diffusion)
- **图像尺寸**: 256×256 (大部分) / 512×512 (F2F-LDM)

---

## 八、下一步

训练完成后:
1. 查看checkpoint: `ls -lh */checkpoints/`
2. 运行测试脚本 (如果需要)
3. 分析结果和对比

---

**开始训练**: `bash start_parallel_training.sh`  
**预计完成时间**: LUAD ~1天, LUSC ~75天
