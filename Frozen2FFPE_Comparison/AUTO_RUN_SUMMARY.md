# 自动实验运行系统 - 完成总结

## ✓ 已创建的脚本

### 1. 智能调度器（推荐）
**文件**: `smart_scheduler.py`

**特点**:
- ✓ 自动检测 checkpoint，识别已完成的 epoch
- ✓ 支持多种 checkpoint 命名格式
- ✓ 智能断点续训（从最新 epoch 继续）
- ✓ 多 GPU 并行（GPU 0, 2, 3）
- ✓ 自动预处理（ContourDiff）
- ✓ 训练完成后自动测试
- ✓ 安全中断恢复（Ctrl+C）

**使用**:
```bash
python smart_scheduler.py
```

### 2. 简化 Bash 版本
**文件**: `run_all_experiments.sh`

**特点**:
- ✓ 简单易懂
- ✓ 多 GPU 并行
- ✓ 记录完成状态
- ✓ 支持中断恢复

**使用**:
```bash
bash run_all_experiments.sh
```

### 3. 完整 Python 版本
**文件**: `run_all_experiments.py`

**特点**:
- ✓ 详细状态管理
- ✓ 多 GPU 调度
- ✓ 预处理支持
- ✓ 测试自动化

**使用**:
```bash
python run_all_experiments.py
```

### 4. 快速启动脚本
**文件**: `start_experiments.sh`

**特点**:
- ✓ 交互式菜单
- ✓ 自动检查数据集
- ✓ 支持 tmux 后台运行
- ✓ 一键启动

**使用**:
```bash
bash start_experiments.sh
```

## 核心功能

### 多 GPU 并行
- 使用 GPU 0, 2, 3
- 每个实验占用 1 个 GPU
- 最多同时运行 3 个实验
- 一个完成后自动启动下一个

### 智能断点续训
**smart_scheduler.py** 支持：
- 自动检测 checkpoint 文件
- 识别各种命名格式：
  - `epoch_20.pth`
  - `20_net_G.pth`
  - `checkpoint-1000`
  - `latest_net_*.pth`
- 从最新 epoch 继续训练
- 跳过已完成的实验（≥20 epochs）

### 中断恢复
所有脚本支持：
1. Ctrl+C 安全退出
2. 保存当前状态
3. 重新运行时自动继续
4. 不重复已完成的实验

### 自动化流程
1. 检查数据集（自动准备）
2. 检查预处理（ContourDiff）
3. 检查实验状态
4. 并行调度训练
5. 训练完成后自动测试
6. 记录日志和状态

## 实验配置

### 实验列表（7 个）
1. AI-FFPE
2. CUT
3. CycleGAN
4. DDIB
5. UNSB
6. ContourDiff（自动预处理）
7. F2F-LDM

### 统一参数
- 数据集: 1000 张（800 训练 + 200 测试）
- 训练轮数: 20 epochs
- 批次大小: 1
- 图像大小: 256x256
- GPU: 0, 2, 3

## 文件结构

```
Comparison/
├── smart_scheduler.py          # 智能调度器（推荐）
├── run_all_experiments.sh      # 简化 Bash 版本
├── run_all_experiments.py      # 完整 Python 版本
├── start_experiments.sh        # 快速启动脚本
├── AUTO_RUN_GUIDE.md          # 详细使用说明
├── experiment_state.json       # 状态文件（Python）
├── experiment_state.txt        # 状态文件（Bash）
└── experiment_logs/            # 日志目录
    ├── AI-FFPE_train.log
    ├── AI-FFPE_test.log
    ├── CUT_train.log
    └── ...
```

## 快速开始

### 方式 1: 交互式启动（最简单）
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
bash start_experiments.sh
```

### 方式 2: 直接运行（推荐）
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python smart_scheduler.py
```

### 方式 3: 后台运行
```bash
# 使用 tmux
tmux new -s experiments
python smart_scheduler.py
# Ctrl+B, D 分离会话

# 或使用 nohup
nohup python smart_scheduler.py > scheduler.log 2>&1 &
```

## 监控和控制

### 查看进度
```bash
# 实时日志
tail -f experiment_logs/AI-FFPE_train.log

# GPU 使用
watch -n 1 nvidia-smi

# 实验状态
cat experiment_state.json | python -m json.tool
```

### 停止实验
```bash
# 安全停止（推荐）
Ctrl+C

# 强制停止
pkill -f "train.sh"
```

### 重新运行
```bash
# 会自动跳过已完成的实验
python smart_scheduler.py
```

## 断点续训示例

### 场景 1: 中断后继续
```bash
# 运行中按 Ctrl+C
^C
收到中断信号，正在清理...

# 重新运行
python smart_scheduler.py

# 输出:
✓ AI-FFPE: 已完成 (20 epochs)
⏸ CUT: 进度 8/20
○ CycleGAN: 未开始
...
启动: CUT (GPU 0)
从 epoch 8 继续
```

### 场景 2: 系统重启后
```bash
# 系统重启后
python smart_scheduler.py

# 自动检测状态:
✓ AI-FFPE: 已完成 (20 epochs)
✓ CUT: 已完成 (20 epochs)
⏸ CycleGAN: 进度 15/20
○ DDIB: 未开始
...
```

## 特殊处理

### ContourDiff
- 首次运行自动执行预处理
- 提取图像轮廓（约 10-30 分钟）
- 预处理完成后开始训练

### F2F-LDM
- 需要 SDXL 预训练模型
- 显存要求高（24GB+）
- 如果失败，可单独运行

## 预计时间

- 单个实验: 2-6 小时
- 总计（串行）: 14-42 小时
- 并行（3 GPU）: 5-14 小时

## 故障排查

### 实验失败
1. 查看日志: `experiment_logs/{实验名}_train.log`
2. 检查 GPU 显存
3. 检查数据集

### 断点续训不工作
使用 `smart_scheduler.py`（最智能）

### 脚本卡住
1. 检查进程: `ps aux | grep train.sh`
2. 查看日志最后几行
3. 检查 GPU 状态

## 完成后

- Checkpoint: `{方法}/checkpoints/luad-{方法}-1000/`
- 测试结果: `{方法}/results/luad-{方法}-1000/`
- 日志: `experiment_logs/`
- 状态: `experiment_state.json`

## 推荐配置

### 首次运行
```bash
# 1. 准备数据集
python prepare_unified_dataset.py

# 2. 使用 tmux 后台运行
tmux new -s experiments
python smart_scheduler.py
# Ctrl+B, D 分离

# 3. 定期检查
tmux attach -t experiments
```

### 长期运行
```bash
# 使用 screen 或 tmux
# 设置自动重启（如果需要）
while true; do
    python smart_scheduler.py
    if [ $? -eq 0 ]; then
        break
    fi
    echo "重启中..."
    sleep 10
done
```

## 文档

- `AUTO_RUN_GUIDE.md` - 详细使用指南
- `ENVIRONMENT_STATUS.md` - 环境状态
- `unified_scripts/README.md` - 脚本说明

---

**创建时间**: 2026-03-29
**支持的实验**: 7 个
**支持的 GPU**: 0, 2, 3
**断点续训**: ✓
**自动化测试**: ✓
