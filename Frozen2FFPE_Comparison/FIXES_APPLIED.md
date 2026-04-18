# 实验修复报告

**修复时间**: 2026-03-30
**修复的实验**: DDIB, ContourDiff, F2F-LDM

## 问题总结

之前有3个实验显示为"running"状态，但实际上都已失败：

### 1. DDIB
- **错误**: `ModuleNotFoundError: No module named 'guided_diffusion'`
- **原因**: guided_diffusion模块未添加到Python路径
- **修复**: 在训练和测试脚本中添加 `export PYTHONPATH="${PYTHONPATH}:/media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/ddib"`

### 2. ContourDiff
- **错误1**: diffusers导入失败（PyTorch 2.7.1与diffusers 0.37.1的flash attention兼容性问题）
- **错误2**: 参数错误 `--batch_size 1`（应该是`--train_batch_size`）
- **修复**:
  - 添加环境变量 `export DIFFUSERS_ATTENTION_BACKEND=xformers` 禁用flash attention
  - 将参数从 `--batch_size` 改为 `--train_batch_size`

### 3. F2F-LDM
- **错误**: conda环境激活失败（`source activate`命令不可用）
- **原因**: 脚本中使用了`source activate`，但需要先初始化conda
- **修复**: 将 `source activate` 改为 `eval "$(conda shell.bash hook)" && conda activate`

## 修复的文件

### 训练脚本
- `unified_scripts/DDIB_train.sh` - 添加PYTHONPATH，修复conda激活
- `unified_scripts/ContourDiff_train.sh` - 添加DIFFUSERS_ATTENTION_BACKEND，修复参数和conda激活
- `unified_scripts/F2F-LDM_train.sh` - 修复conda激活

### 测试脚本
- `unified_scripts/DDIB_test.sh` - 添加PYTHONPATH，修复conda激活
- `unified_scripts/ContourDiff_test.sh` - 添加DIFFUSERS_ATTENTION_BACKEND，修复conda激活
- `unified_scripts/F2F-LDM_test.sh` - 修复conda激活
- 所有其他测试脚本 - 修复conda激活

### 状态文件
- `experiment_state.json` - 将DDIB、ContourDiff、F2F-LDM状态从"running"改为"pending"

## 验证结果

所有修复已通过测试：
- ✓ F2F-LDM: datasets模块导入成功
- ✓ ContourDiff: diffusers模块导入成功（使用xformers backend）
- ✓ DDIB: guided_diffusion模块导入成功

## 当前实验状态

- ✓ AI-FFPE: 已完成 (20 epochs)
- ✓ CUT: 已完成 (20 epochs)
- ✓ CycleGAN: 已完成 (20 epochs)
- ✓ UNSB: 已完成 (20 epochs)
- ○ DDIB: 待运行
- ○ ContourDiff: 待运行
- ○ F2F-LDM: 待运行

## 下一步操作

现在可以重新运行实验调度器：

```bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison
python smart_scheduler.py
```

或者单独运行失败的实验：

```bash
# DDIB
bash unified_scripts/DDIB_train.sh

# ContourDiff
bash unified_scripts/ContourDiff_train.sh

# F2F-LDM
bash unified_scripts/F2F-LDM_train.sh
```

## 注意事项

### ContourDiff
- 需要先运行预处理脚本提取轮廓（如果还没有）
- 使用xformers作为attention backend以避免兼容性问题

### F2F-LDM
- 需要SDXL预训练模型（会自动下载）
- ✓ metadata.csv文件已创建（1600条记录：800张A域+800张B域）
- 显存要求高（建议24GB+）

### DDIB
- 确保guided_diffusion模块在Python路径中
- 训练数据只使用A域（frozen）图像
