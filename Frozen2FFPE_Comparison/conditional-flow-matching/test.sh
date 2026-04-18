#!/usr/bin/env bash

cd /media/share/HDD_16T_1/Baseline/conditional-flow-matching
conda activate torchcfm

python src/eval.py experiment=image_otcfm model=sf2m datamodule=image_pair \
    datamodule.source_dir=/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset/valA \
    datamodule.target_dir=/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset/valB \
    ckpt_path="/media/share/HDD_16T_1/Baseline/conditional-flow-matching/checkpoints/checkpoint.ckpt" \
    model.plot=True \
    --results_dir /media/share/HDD_16T_1/Baseline/conditional-flow-matching/results