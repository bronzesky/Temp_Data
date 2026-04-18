#running instructions

#cut

#train
python train.py --dataroot ./datasets/grumpifycat --name grumpycat_CUT --CUT_mode CUT


#test
python test.py --dataroot ./datasets/grumpifycat --name grumpycat_CUT --CUT_mode CUT --phase train


#fastcut

#train
#python train.py --dataroot ./datasets/grumpifycat --name grumpycat_FastCUT --CUT_mode FastCUT