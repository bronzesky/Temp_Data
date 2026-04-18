#!/bin/bash
#CUT testing instructions
cd /media/share/HDD_16T_1/Baseline/contrastive-unpaired-translation
if [[ "$CONDA_DEFAULT_ENV" != "CUT" ]]; then
    conda activate CUT
fi

python test.py --dataroot /media/share/HDD_16T_1/AIFFPE/datasets/LUAD_dataset --name Frozen2FFPE --CUT_mode CUT --phase test
