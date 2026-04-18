# 各模型训练数据划分需求总结

## 当前数据集结构
```
LUAD_1000_unified/
├── train/
│   ├── A/          # Frozen训练集
│   ├── B/          # FFPE训练集
│   ├── A_contours/ # Frozen轮廓
│   ├── B_contours/ # FFPE轮廓
│   └── metadata.csv
└── test/
    ├── A/          # Frozen测试集
    ├── testA/      # 同A
    └── testB/      # FFPE测试集（如果有）
```

## 各模型需求

### 1. **DDIB** ❌ 不需要val
- **训练**: 只需要 `train/A` 和 `train/B`
- **验证**: 无（训练过程中不需要验证集）
- **测试**: `test/A` 用于最终翻译
- **结论**: ✓ 当前数据集满足要求

### 2. **F2F-LDM** ❌ 不需要val
- **训练**: 只需要 `train/` 目录（metadata.csv指定）
- **验证**: 有validation_prompt参数，但不需要单独val目录
- **测试**: `test/A` 用于推理
- **结论**: ✓ 当前数据集满足要求

### 3. **ContourDiff** ✓ 需要val（但用法特殊）
- **训练**: `train/B` (output_domain，目标域FFPE)
- **验证**: `train/A` (input_domain，源域Frozen) - 用于训练中评估
- **测试**: `test/A` 用于最终翻译
- **特殊**: 它把input_domain当作验证集，在训练时评估翻译效果
- **结论**: ✓ 当前数据集满足要求（train/A作为val使用）

### 4. **CycleGAN** ❌ 不需要val
- **训练**: `train/trainA` 和 `train/trainB`
- **验证**: 无
- **测试**: `test/testA` 和 `test/testB`
- **结论**: ✓ 当前数据集满足要求

### 5. **CUT (Contrastive Unpaired Translation)** ❌ 不需要val
- **训练**: `train/trainA` 和 `train/trainB`
- **验证**: 无
- **测试**: `test/testA`
- **结论**: ✓ 当前数据集满足要求

## 总结

**✓ 当前数据集结构完全满足所有模型需求**

- **不需要创建单独的val目录**
- 只有ContourDiff在训练时使用input_domain作为验证，但这已经是train/A
- 所有模型都只需要 `train/` 和 `test/` 两个目录

## 数据使用模式

| 模型 | 训练数据 | 验证数据 | 测试数据 |
|------|---------|---------|---------|
| DDIB | train/A + train/B | 无 | test/A |
| F2F-LDM | train/ (metadata.csv) | 无 | test/A |
| ContourDiff | train/B | train/A (作为val) | test/A |
| CycleGAN | train/trainA + train/trainB | 无 | test/testA |
| CUT | train/trainA + train/trainB | 无 | test/testA |

**结论：当前数据集划分正确，无需修改。**
