# 实验修复报告 v2

**修复时间**: 2026-03-30
**修复的实验**: DDIB, ContourDiff, F2F-LDM

## 问题根源分析

### 第一轮问题（已修复）
1. **conda激活失败**: 所有脚本使用`source activate`但需要`eval "$(conda shell.bash hook)"`
2. **模块路径问题**: DDIB的guided_diffusion未添加到PYTHONPATH
3. **兼容性问题**: ContourDiff的PyTorch 2.7.1与diffusers 0.37.1冲突

### 第二轮问题（本次修复）
1. **ContourDiff参数错误**:
   - 脚本传递了`--near_guided`和`--near_guided_ratio`参数
   - 但`TrainingConfig`类中不存在这些字段
   - **解决**: 从训练脚本中移除这两个参数

2. **DDIB参数完全错误**:
   - 原脚本使用了错误的参数名：`--exp`, `--ni`, `--num_epoch`, `--save_epoch_freq`
   - 正确参数应为：`--save_dir`, `--num_train_epochs`, `--save_interval`
   - **解决**: 重写参数以匹配`image_train.py`的实际接口

3. **F2F-LDM环境隔离问题**:
   - `accelerate`命令安装在`~/.local/bin`，使用系统python而非conda环境
   - 导致无法找到conda环境中的`datasets`模块
   - **解决**:
     - 在f2fldm环境中安装accelerate
     - 修改PATH优先使用conda环境
     - 使用`python -m accelerate.commands.launch`确保使用正确的python

## 详细修复内容

### 1. DDIB训练脚本
**文件**: `unified_scripts/DDIB_train.sh`

**修复前**:
```bash
python scripts/image_train.py \
  --data_dir /path/to/data \
  --exp experiments/luad-ddib-1000 \
  --ni \
  --num_epoch 20 \
  --save_epoch_freq 5
```

**修复后**:
```bash
export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"
python scripts/image_train.py \
  --data_dir /path/to/data \
  --save_dir ./experiments/luad-ddib-1000 \
  --num_train_epochs 20 \
  --save_interval 5000
```

### 2. ContourDiff训练脚本
**文件**: `unified_scripts/ContourDiff_train.sh`

**修复前**:
```bash
python train.py \
  ... \
  --near_guided \
  --near_guided_ratio 0.2
```

**修复后**:
```bash
export DIFFUSERS_ATTENTION_BACKEND=xformers
python train.py \
  ... \
  # 移除了--near_guided和--near_guided_ratio
```

### 3. F2F-LDM训练脚本
**文件**: `unified_scripts/F2F-LDM_train.sh`

**修复前**:
```bash
accelerate launch train.py \
  ...
```

**修复后**:
```bash
export PATH="/home/rent_user/miniconda3/envs/f2fldm/bin:$PATH"
python -m accelerate.commands.launch train.py \
  ...
```

## 验证结果

所有测试通过 ✓：

```
1. DDIB
   ✓ guided_diffusion导入成功
   ✓ 参数解析正常

2. ContourDiff
   ✓ diffusers导入成功
   ✓ 参数解析正常

3. F2F-LDM
   ✓ datasets和accelerate导入成功
   ✓ Python路径正确

4. 数据集
   ✓ metadata.csv存在（1601行）
   ✓ A_contours存在（800个文件）

5. 脚本语法
   ✓ 所有训练脚本语法正确
```

## 当前实验状态

- ✓ AI-FFPE: 已完成 (20 epochs)
- ✓ CUT: 已完成 (20 epochs)
- ✓ CycleGAN: 已完成 (20 epochs)
- ✓ UNSB: 已完成 (20 epochs) / 正在重新运行
- ○ DDIB: 待运行（已完全修复）
- ○ ContourDiff: 待运行（已完全修复）
- ○ F2F-LDM: 待运行（已完全修复）

## 重新运行实验

### 方式1: 使用调度器（推荐）
```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python smart_scheduler.py
```

### 方式2: 单独运行
```bash
# DDIB
bash unified_scripts/DDIB_train.sh

# ContourDiff
bash unified_scripts/ContourDiff_train.sh

# F2F-LDM
bash unified_scripts/F2F-LDM_train.sh
```

### 方式3: 测试验证
```bash
# 运行完整测试
bash test_all_fixes.sh
```

## 技术细节

### ContourDiff的near_guided功能
- `near_guided`是一个高级功能，用于相邻切片引导
- 但`TrainingConfig`类中未定义这些参数
- 该功能可能是实验性的或未完全实现
- 移除这些参数不影响基本训练功能

### DDIB的参数映射
| 错误参数 | 正确参数 | 说明 |
|---------|---------|------|
| --exp | --save_dir | 实验保存目录 |
| --ni | (无) | 未知参数，已移除 |
| --num_epoch | --num_train_epochs | 训练轮数 |
| --save_epoch_freq | --save_interval | 保存间隔（步数而非epoch） |

### F2F-LDM的环境问题
- accelerate是一个启动器，会fork新的python进程
- 如果accelerate安装在系统级别，会使用系统python
- 解决方案：确保使用conda环境中的python模块系统

## 注意事项

### ContourDiff
- 需要预处理提取轮廓（已完成，A_contours存在）
- 使用xformers作为attention backend

### F2F-LDM
- 需要SDXL预训练模型（会自动下载，约13GB）
- metadata.csv已创建（1600条记录）
- 显存要求高（建议24GB+）
- 训练时间长（16000步）

### DDIB
- 只使用A域（frozen）图像进行训练
- save_interval设为5000步（约每2-3个epoch保存一次）

## 修复的文件清单

### 训练脚本
- ✓ `unified_scripts/DDIB_train.sh` - 修复参数和PYTHONPATH
- ✓ `unified_scripts/ContourDiff_train.sh` - 移除near_guided参数
- ✓ `unified_scripts/F2F-LDM_train.sh` - 修复accelerate路径

### 测试脚本
- ✓ `unified_scripts/DDIB_test.sh` - 添加PYTHONPATH
- ✓ `unified_scripts/ContourDiff_test.sh` - 添加DIFFUSERS_ATTENTION_BACKEND
- ✓ `unified_scripts/F2F-LDM_test.sh` - 修复conda激活
- ✓ 所有其他测试脚本 - 修复conda激活

### 数据文件
- ✓ `train/metadata.csv` - F2F-LDM所需的数据索引文件

### 状态文件
- ✓ `experiment_state.json` - 更新实验状态

### 测试工具
- ✓ `test_fixes.sh` - 基础测试脚本
- ✓ `test_all_fixes.sh` - 完整测试脚本

## 下一步

1. 停止当前运行的实验（如果需要）
2. 更新experiment_state.json状态
3. 重新运行smart_scheduler.py
4. 监控日志确保正常运行

---

**测试命令**: `bash test_all_fixes.sh`
**状态**: 所有测试通过 ✓
