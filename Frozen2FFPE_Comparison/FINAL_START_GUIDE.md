# 最终启动指南

## 📊 实际数据规模

- **LUAD**: 
  - trainA: 528,775张
  - trainB: 3,952,447张 (395万张!)
  
- **LUSC**: 
  - trainA: 129,167张
  - trainB: ~129,167张

## ⏱️ 预计训练时间 (20 epochs)

由于LUAD trainB有395万张图片，训练时间会非常长：

### LUAD
- 串行总时长: **数千天** (取决于trainB的使用)
- 如果只用trainA: ~770天

### LUSC  
- 串行总时长: ~192天

## 🚀 立即开始 (推荐方式)

### 使用改进的自动调度脚本

```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash start_parallel_compare.sh
```

### 特性
✅ **自动在GPU 2和3上并行调度**
✅ **一个模型跑完自动接下一个**
✅ **支持断点续训** - 中断后重新运行会自动继续
✅ **自动记录状态** - 保存在 `experiment_state_LUAD.txt` 和 `experiment_state_LUSC.txt`

## 📝 脚本说明

### run_compare_training.sh
- 主训练脚本，基于你原来可用的 `run_all_experiments.sh` 改进
- 用法: `bash run_compare_training.sh LUAD` 或 `bash run_compare_training.sh LUSC`
- 自动在GPU 2和3上轮流调度7个模型
- 一个跑完自动接下一个

### start_parallel_compare.sh
- 一键启动脚本
- 在两个tmux会话中分别启动LUAD和LUSC训练

## 🔍 监控训练

### 查看训练进度
```bash
# 进入LUAD训练会话
tmux attach -t frozen2ffpe_luad

# 进入LUSC训练会话
tmux attach -t frozen2ffpe_lusc

# 退出tmux: Ctrl+B 然后按 D
```

### 查看状态文件
```bash
# 查看LUAD状态
cat /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_state_LUAD.txt

# 查看LUSC状态
cat /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_state_LUSC.txt
```

### 查看日志
```bash
# 实时查看所有日志
tail -f /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/*.log

# 查看特定模型
tail -f /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/CycleGAN_LUAD_*.log
```

### 查看GPU
```bash
watch -n 1 nvidia-smi
```

## ⚙️ 修改训练轮数

如果想改为5 epochs快速训练，编辑 `run_compare_training.sh`:

```bash
# 找到对应模型的配置，修改epochs参数
# 例如CycleGAN:
--n_epochs 10        # 改为 2
--n_epochs_decay 10  # 改为 3

# DDIB和UNSB:
--num_train_epochs 20  # 改为 5
--n_epochs 20          # 改为 5

# F2F-LDM:
--max_train_steps=16000  # 改为 4000
```

## 🛑 停止训练

```bash
# 停止LUAD
tmux kill-session -t frozen2ffpe_luad

# 停止LUSC
tmux kill-session -t frozen2ffpe_lusc
```

## 🔄 恢复训练

如果训练中断，直接重新运行即可自动继续:

```bash
bash start_parallel_compare.sh
```

脚本会检查 `experiment_state_*.txt` 文件，跳过已完成的模型。

## 📂 输出文件

### 日志
- `experiment_logs/` - 所有训练日志
- 格式: `{MODEL}_{DATASET}_{TIMESTAMP}.log`

### 状态文件
- `experiment_state_LUAD.txt` - LUAD训练状态
- `experiment_state_LUSC.txt` - LUSC训练状态
- 格式: `{MODEL}:completed:{TIMESTAMP}`

### Checkpoints
- `{MODEL}/checkpoints/{dataset}-{model}/` - 各模型的checkpoint
- 例如: `CycleGAN/checkpoints/luad-cyclegan/`

## ⚠️ 重要提示

1. **数据量巨大**: LUAD trainB有395万张图片，训练时间会非常长
2. **建议先跑LUSC**: LUSC数据量较小，可以先验证流程
3. **考虑减少epochs**: 从20改为5或10，大幅缩短时间
4. **监控存储空间**: 确保有足够空间保存checkpoints

## 🎯 推荐执行流程

### 方案1: 先验证LUSC
```bash
# 只启动LUSC
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
tmux new -s frozen2ffpe_lusc
bash run_compare_training.sh LUSC
```

LUSC完成后(~192天)，再决定是否跑LUAD。

### 方案2: 并行执行
```bash
bash start_parallel_compare.sh
```

两个数据集同时跑，但LUAD会非常慢。

## 📞 检查运行状态

```bash
# 查看tmux会话
tmux ls

# 查看正在运行的模型
ps aux | grep python | grep train

# 查看GPU使用
nvidia-smi
```

---

**开始训练**: `bash start_parallel_compare.sh`  
**基于原有脚本**: 是的，改进自你之前可用的 `run_all_experiments.sh`  
**自动调度**: GPU 2和3会自动轮流运行模型
