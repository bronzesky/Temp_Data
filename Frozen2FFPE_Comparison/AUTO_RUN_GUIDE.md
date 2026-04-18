# 自动实验运行脚本使用说明

## 概述

提供了三个脚本来自动运行所有 Comparison 实验，支持断点续训和多 GPU 并行。

## 脚本说明

### 1. smart_scheduler.py（推荐）

**最智能的调度器**，支持：
- ✓ 自动检测已完成的 epoch，从断点继续
- ✓ 智能识别各种 checkpoint 格式
- ✓ 多 GPU 并行调度（GPU 0, 2, 3）
- ✓ 自动预处理（ContourDiff）
- ✓ 训练完成后自动运行测试
- ✓ 中断后可继续（Ctrl+C 安全退出）
- ✓ 详细的日志记录

**使用方法：**
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python smart_scheduler.py
```

**特点：**
- 自动检测 checkpoint 文件，识别已完成的 epoch
- 支持多种 checkpoint 命名格式
- 实时监控进程状态
- 状态保存在 `experiment_state.json`
- 日志保存在 `experiment_logs/` 目录

### 2. run_all_experiments.sh

**简化的 Bash 版本**，适合快速使用：
- ✓ 简单易懂
- ✓ 多 GPU 并行
- ✓ 记录完成状态
- ✓ 支持中断恢复

**使用方法：**
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash run_all_experiments.sh
```

**特点：**
- 状态保存在 `experiment_state.txt`
- 已完成的实验会被跳过
- 日志保存在 `experiment_logs/` 目录

### 3. run_all_experiments.py

**完整的 Python 版本**，功能全面：
- ✓ 详细的状态管理
- ✓ 多 GPU 调度
- ✓ 预处理支持
- ✓ 测试自动化

**使用方法：**
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python run_all_experiments.py
```

## GPU 配置

所有脚本默认使用 GPU **0, 2, 3**。

如需修改，编辑脚本中的配置：
- Python 脚本: `AVAILABLE_GPUS = [0, 2, 3]`
- Bash 脚本: `GPUS=(0 2 3)`

## 实验顺序

脚本会按以下顺序运行实验：
1. AI-FFPE
2. CUT
3. CycleGAN
4. DDIB
5. UNSB
6. ContourDiff（自动预处理）
7. F2F-LDM

## 并行策略

- 每个实验使用 1 个 GPU
- 最多同时运行 3 个实验（对应 3 个 GPU）
- 当一个实验完成后，自动启动下一个

## 断点续训

### smart_scheduler.py（最智能）
自动检测 checkpoint 文件，识别已完成的 epoch：
- 支持多种命名格式：`epoch_20.pth`, `20_net_G.pth`, `checkpoint-1000`, 等
- 自动从最新的 epoch 继续训练
- 无需手动配置

### 其他脚本
- 检查实验是否完成（达到 20 epochs）
- 已完成的实验会被跳过
- 未完成的实验会重新开始

## 中断恢复

如果脚本被中断（Ctrl+C 或系统重启）：

1. 重新运行相同的脚本
2. 脚本会自动：
   - 检查已完成的实验（跳过）
   - 检查进行中的实验（从断点继续）
   - 继续运行未开始的实验

## 日志文件

所有日志保存在 `experiment_logs/` 目录：
- `{实验名}_train.log` - 训练日志
- `{实验名}_test.log` - 测试日志
- `{实验名}_preprocess.log` - 预处理日志（ContourDiff）

## 状态文件

### smart_scheduler.py
`experiment_state.json` - JSON 格式，包含详细信息：
```json
{
  "AI-FFPE": {
    "status": "completed",
    "epoch": 20,
    "completed_time": "2026-03-29T10:30:00"
  },
  "CUT": {
    "status": "running",
    "gpu": 2,
    "start_time": "2026-03-29T10:00:00",
    "resume_epoch": 5
  }
}
```

### run_all_experiments.sh
`experiment_state.txt` - 简单文本格式：
```
AI-FFPE:completed:2026-03-29 10:30:00
CUT:completed:2026-03-29 11:45:00
```

## 监控进度

### 实时查看日志
```bash
# 查看某个实验的训练日志
tail -f experiment_logs/AI-FFPE_train.log

# 查看所有正在运行的实验
ps aux | grep train.sh
```

### 检查 GPU 使用情况
```bash
watch -n 1 nvidia-smi
```

### 查看实验状态
```bash
# Python 脚本
cat experiment_state.json | python -m json.tool

# Bash 脚本
cat experiment_state.txt
```

## 手动控制

### 停止所有实验
```bash
# 安全停止（推荐）
# 按 Ctrl+C，脚本会保存状态并退出

# 强制停止
pkill -f "train.sh"
```

### 跳过某个实验
编辑状态文件，标记为已完成：

**smart_scheduler.py:**
```json
{
  "实验名": {
    "status": "completed",
    "epoch": 20
  }
}
```

**run_all_experiments.sh:**
```
实验名:completed:2026-03-29 10:00:00
```

### 重新运行某个实验
删除状态文件中对应的条目，或删除整个状态文件。

## 特殊注意

### ContourDiff
- 首次运行会自动执行预处理（提取轮廓）
- 预处理完成后才开始训练
- 预处理只需运行一次

### F2F-LDM
- 需要下载 SDXL 预训练模型
- 显存要求高（建议 24GB+）
- 如果显存不足，可能需要单独运行

## 故障排查

### 实验失败
1. 查看日志文件：`experiment_logs/{实验名}_train.log`
2. 检查 GPU 显存是否足够
3. 检查数据集是否准备好

### 脚本卡住
1. 检查是否有进程在等待输入
2. 查看日志文件最后几行
3. 使用 `ps aux | grep train.sh` 检查进程状态

### 断点续训不工作
1. 检查 checkpoint 目录是否存在
2. 确认 checkpoint 文件命名格式
3. 使用 `smart_scheduler.py`（最智能）

## 推荐使用流程

### 首次运行
```bash
# 1. 准备数据集
python prepare_unified_dataset.py

# 2. 运行实验（推荐使用智能调度器）
python smart_scheduler.py
```

### 中断后继续
```bash
# 直接重新运行，会自动从断点继续
python smart_scheduler.py
```

### 后台运行
```bash
# 使用 nohup 后台运行
nohup python smart_scheduler.py > scheduler.log 2>&1 &

# 查看进度
tail -f scheduler.log
```

### 使用 tmux/screen（推荐）
```bash
# 创建 tmux 会话
tmux new -s experiments

# 运行脚本
python smart_scheduler.py

# 分离会话：Ctrl+B, 然后按 D
# 重新连接：tmux attach -t experiments
```

## 预计运行时间

根据数据集大小（1000 张图片，20 epochs）：
- 每个实验约 2-6 小时
- 总计约 14-42 小时
- 使用 3 个 GPU 并行，约 5-14 小时

## 完成后

所有实验完成后：
- 训练 checkpoint 保存在各方法的 `checkpoints/` 目录
- 测试结果保存在各方法的 `results/` 目录
- 日志文件保存在 `experiment_logs/` 目录
- 可以使用评估脚本进行结果对比
