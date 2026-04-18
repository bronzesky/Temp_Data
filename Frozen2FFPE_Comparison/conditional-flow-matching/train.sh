#!/usr/bin/env bash

cd /media/share/HDD_16T_1/Baseline/conditional-flow-matching
if [[ "$CONDA_DEFAULT_ENV" != "torchcfm" ]]; then
    conda activate torchcfm
fi

python src/train.py experiment=image_otcfm model=sf2m datamodule=image_pair \
    datamodule.source_dir=/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset/trainA \
    datamodule.target_dir=/media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset/trainB \
    --checkpoint_dir /media/share/HDD_16T_1/Baseline/conditional-flow-matching/checkpoints