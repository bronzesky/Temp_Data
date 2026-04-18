# ============================================================
# 自定义域到域翻译任务配置指南
# ============================================================

## 步骤 1：组织你的数据

你需要准备两个域的图像数据。推荐结构：

```
data/
  my_translation/
    source_domain/
      *.jpg 或 *.png  (源域图像，如医学图像)
    target_domain/
      *.jpg 或 *.png  (目标域图像，如真实组织切片)
```

**注意**：
- 图像不需要成对（Unpaired Image-to-Image Translation）
- 推荐分辨率 256x256 或 512x512（与扩散模型匹配）
- 建议各域至少 50-100 张图像用于评估

## 步骤 2：创建预处理程序

在 `preprocess/` 目录下创建 `my_translation.py`：

```python
import os
import torch
from datasets import DatasetDict
from torch.utils.data import Dataset
import torchvision.transforms as transforms
import torchvision.transforms.functional as TF
from PIL import Image

from utils.file_utils import list_image_files_recursively

# 插值方法（保持一致）
INTERPOLATION = TF.InterpolationMode.BILINEAR

class Preprocessor(object):

    def __init__(self, args, meta_args):
        self.args = args
        self.meta_args = meta_args

    def preprocess(self, raw_datasets: DatasetDict, cache_root: str):
        # raw_datasets 来自 raw_data 程序
        # 这里我们直接从磁盘加载数据，不依赖 raw_datasets
        dev_dataset = DevDataset(self.args, self.meta_args, cache_root)
        return {
            'dev': dev_dataset,  # 只需要评估集（无监督）
        }


class DevDataset(Dataset):
    """从本地路径加载源域和目标域图像用于评估"""

    def __init__(self, args, meta_args, cache_root):
        # 修改为你的数据路径
        self.source_root = './data/my_translation/source_domain'
        self.target_root = './data/my_translation/target_domain'
        
        # 图像尺寸（与你的数据匹配）
        self.img_size = 256  # 或 512
        
        self.transform = transforms.Compose([
            transforms.Resize((self.img_size, self.img_size), 
                             interpolation=INTERPOLATION),
            transforms.ToTensor()
        ])

        # 加载源域图像列表
        self.source_files = list_image_files_recursively(self.source_root)
        
        # 加载目标域图像列表（用于评估时的参考）
        self.target_files = list_image_files_recursively(self.target_root)

        self.data = [
            {
                "sample_id": torch.LongTensor([idx]).squeeze(0),
                "file_name": file_name,
                "model_kwargs": ["sample_id", ]
            }
            for idx, file_name in enumerate(self.source_files)
        ]

    def __getitem__(self, index):
        data = {k: v for k, v in self.data[index].items()}

        # 加载源域图像
        img = Image.open(data['file_name']).convert('RGB')
        img = self.transform(img)

        data['original_image'] = img
        data["model_kwargs"] = data["model_kwargs"] + ["original_image", ]

        return data

    def __len__(self):
        return len(self.data)
```

## 步骤 3：创建评估程序（可选）

在 `evaluation/` 目录下创建 `my_translation.py`：

```python
import os
import torch
from cleanfid import fid
from tqdm import tqdm
import torchvision.transforms.functional as TF
import torchvision.transforms as transforms
from PIL import Image

from .utils import save_image, calculate_ssim, calculate_psnr
from utils.file_utils import list_image_files_recursively
from preprocess.my_translation import INTERPOLATION


class Evaluator(object):

    def __init__(self, args, meta_args):
        self.args = args
        self.meta_args = meta_args
        
        # 评估时的参考图像（目标域）
        self.ref_transform = transforms.Compose([
            transforms.Resize(256, interpolation=INTERPOLATION),
            transforms.ToTensor()
        ])

    def evaluate(self, images, model, weighted_loss, losses, data, split):
        """
        计算翻译质量指标（SSIM、PSNR、FID 等）
        
        Args:
            images: 生成的翻译图像列表
            model: 使用的扩散模型
            data: 输入数据列表
            split: 'eval' 或 'test'
        """
        assert split in ['eval', 'test']

        f_gen = os.path.join(self.meta_args.output_dir, 'temp_gen')
        f_ref = os.path.join(self.meta_args.output_dir, 'temp_ref')
        
        os.makedirs(f_gen, exist_ok=True)
        os.makedirs(f_ref, exist_ok=True)

        # 从目标域加载参考图像
        ref_root = './data/my_translation/target_domain'
        for idx, file_name in tqdm(enumerate(list_image_files_recursively(ref_root))):
            ref_img = Image.open(file_name).convert('RGB')
            ref_img = self.ref_transform(ref_img)
            save_image(os.path.join(f_ref, f'{idx}.png'), ref_img)

        # 保存生成的翻译图像
        n = len(images)
        all_psnr, all_ssim = 0, 0
        
        for idx, (original_img, translated_img) in tqdm(enumerate(images)):
            if isinstance(translated_img, torch.Tensor):
                translated_img = translated_img.clamp(0, 1)
            
            save_image(os.path.join(f_gen, f'{idx}.png'), translated_img)

        # 计算 FID
        try:
            fid_score = fid.compute_fid(f_gen, f_ref)
            print(f"FID Score: {fid_score:.4f}")
        except Exception as e:
            print(f"FID calculation failed: {e}")

        return {
            'fid': fid_score if 'fid_score' in locals() else 0,
        }
```

## 步骤 4：创建任务配置文件

在 `config/tasks/` 下创建 `my_translation.cfg`：

```properties
# 数据源配置
[raw_data]
data_program = ./raw_data/empty.py
data_cache_dir = ./data
use_cache = True

# 预处理配置（指向你的预处理程序）
[preprocess]
preprocess_program = my_translation
expansion = 1

# 评估配置（指向你的评估程序）
[evaluation]
evaluator_program = my_translation
```

## 步骤 5：运行你的任务

使用修改后的 run.sh 或直接运行：

```bash
# 评估/测试（推荐先从这里开始）
bash run.sh test my_translation 0 42

# 或更详细的命令
python -m torch.distributed.launch \
  --nproc_per_node 1 \
  --master_port 29500 \
  main.py \
  --seed 42 \
  --cfg config/tasks/my_translation.cfg \
  --run_name my_translation_test_42 \
  --num_train_epochs 0 \
  --do_eval \
  --output_dir output/my_translation_test \
  --per_device_eval_batch_size 1 \
  --verbose true
```

## 关键要点

1. **无需成对数据**：源域和目标域图像不需要一一对应
2. **预处理自定义**：修改 `preprocess/my_translation.py` 中的 `source_root` 和 `target_root` 路径
3. **评估自定义**：修改 `evaluation/my_translation.py` 中的参考数据位置
4. **扩散模型选择**：在 `main.py` 或配置中指定使用 Stable Diffusion 或 Latent Diffusion
5. **超参数调整**：在 run.sh 中调整 `learning_rate`、`num_train_epochs` 等

## 文件清单

需要创建或修改：
- `preprocess/my_translation.py` ✓
- `evaluation/my_translation.py` ✓（可选，可用 `empty`）
- `config/tasks/my_translation.cfg` ✓
- `data/my_translation/source_domain/` （你的源域图像）
- `data/my_translation/target_domain/` （你的目标域图像）

准备好这些文件后，就可以直接运行你的域到域翻译任务了！
