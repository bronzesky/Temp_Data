#!/usr/bin/env bash
cd /media/share/HDD_16T_1/repo/Frozen2FFPE/Comparison/AI-FFPE
if [[ "$CONDA_DEFAULT_ENV" != "AIFFPE" ]]; then
    conda activate AIFFPE
fi
python test.py \
  --dataroot "/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset" \
  --name "luad-aiffpe" \
  --CUT_mode CUT \
  --phase test \
  --epoch latest \
  --num_test 200 \
  --load_size 256 \
  --crop_size 256 \
  --eval
