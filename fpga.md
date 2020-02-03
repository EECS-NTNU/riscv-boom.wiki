git clone https://github.com/riscv-boom/fpga-zynq boom-fpga
cd boom-fpga/zc706
make fetch-images
make fetch-riscv-linux
source ~/Xilinx/Vivado/2018.2/settings64.sh
make init-submodules
# init failed becasue boom-template was not empty
rm -r ../boom-template/*
make init-submodules
# boom url is wrong
# changed boom repo url to https://github.com/riscv-boom/riscv-boom in boom-template/.gitmodules
cd ../boom-template/
git submodule sync
cd ../zc706
make init-submodules
# done with init??
make rocket
# fails to compile

# in updated chipyard:
make verilog SUB_PROJECT=zynq

# in changed boom-fpga:
cd zc706
source ~/Xilinx/Vivado/2018.2/settings64.sh
make vivado CONFIG=SliceBoomZynqConfig