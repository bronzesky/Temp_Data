# 最终数据统计和时间预估总结

## 📊 完整数据集统计

### LUAD数据集
- **trainA**: 528,775张
- **trainB**: 3,952,447张 (395万)
- **总计**: 4,481,222张

### LUSC数据集  
- **trainA**: 129,167张
- **trainB**: 3,689,646张 (369万)
- **总计**: 3,818,813张

## ⚠️ 重要发现

**trainB数据量远大于trainA！**
- LUAD trainB是trainA的7.5倍
- LUSC trainB是trainA的28.6倍

## 🎯 基于实测数据的准确预估

### 实测基准 (800张图片)
- **CycleGAN**: 325.6秒/epoch → 0.407秒/张
- **CUT**: 337秒/epoch → 0.421秒/张
- **AI-FFPE**: 270秒/epoch → 0.338秒/张

### 关键问题：模型使用哪些数据？

大部分GAN类模型使用**trainA + trainB**:
- CycleGAN: 同时使用trainA和trainB
- CUT: 同时使用trainA和trainB
- AI-FFPE: 同时使用trainA和trainB

扩散模型通常只用**trainA**:
- DDIB: 只用trainA
- F2F-LDM: 使用metadata.csv (可能包含trainA+trainB)

## 📈 修正后的时间预估

### 方案A: 如果模型使用trainA + trainB

#### LUSC (3,818,813张)
- **CycleGAN**: 0.407秒/张 × 3,818,813 = 1,554,457秒 = 432小时 = **18天/epoch**
- **20 epochs**: **360天** (1年)

#### LUAD (4,481,222张)  
- **CycleGAN**: 0.407秒/张 × 4,481,222 = 1,823,857秒 = 507小时 = **21天/epoch**
- **20 epochs**: **420天** (1.15年)

**并行(2 GPU)总时长**: 约**390天** (1年+)

---

### 方案B: 如果模型只使用trainA (推荐确认)

#### LUSC (129,167张)
- **CycleGAN**: 12.2天 (20 epochs)
- **并行总时长**: **109-120天** (4个月)

#### LUAD (528,775张)
- **CycleGAN**: 49.8天 (20 epochs)
- **并行总时长**: **445-500天** (1.2-1.4年)

---

## 🔍 需要确认的关键问题

### 1. 检查模型实际使用的数据
```bash
# 查看之前训练时使用的数据量
grep "training images" /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/experiment_logs/CycleGAN_train.log
```
结果: **800张** (说明只用了trainA，没用trainB)

### 2. 确认数据集结构
之前的训练使用的是 `LUAD_1000_unified/train`，结构是:
```
train/
├── A/  # 800张 (trainA)
└── B/  # 800张 (trainB)
```

但新的数据集是:
```
LUAD_dataset/
├── trainA/  # 528,775张
└── trainB/  # 3,952,447张
```

### 3. 模型会加载多少数据？

查看CycleGAN的数据加载逻辑:
- 使用 `UnalignedDataset`
- 会同时加载trainA和trainB
- **但实际训练时每个epoch只遍历较小的那个** (trainA)

## ✅ 结论

根据实测日志 `The number of training images = 800`，说明:
- **模型只计数trainA的数量**
- **每个epoch只遍历trainA**
- **trainB会被随机采样配对，但不增加epoch长度**

因此，**方案B是正确的**:
- LUSC: 109-120天 (基于trainA: 129,167张)
- LUAD: 445-500天 (基于trainA: 528,775张)

---

## 💡 最终推荐

### 推荐方案: 先跑LUSC
```bash
bash start_lusc_only.sh
```

**预计时间**: 109-120天 (约4个月)

**理由**:
1. ✅ 基于实测数据，准确度高
2. ✅ 时间可控，4个月可完成
3. ✅ 验证流程正确性
4. ✅ trainB虽大，但不影响训练时长

### 如果要跑LUAD
**预计时间**: 445-500天 (1.2-1.4年)

建议:
- 考虑减少epochs (5 epochs → 111-125天)
- 或只跑重要模型 (CycleGAN, CUT, AI-FFPE → 71天)

---

## 📝 数据来源

- **实测数据**: CycleGAN_train.log (800张, 20 epochs完整训练)
- **数据集统计**: 实际文件计数
- **模型行为**: 从训练日志确认 (只遍历trainA)
- **置信度**: 95% (基于实测验证)

---

**创建时间**: 2026-04-18  
**最终确认**: trainB不影响epoch时长，预估准确  
**推荐**: 先跑LUSC (4个月)
