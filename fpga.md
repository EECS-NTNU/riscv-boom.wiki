git clone https://github.com/riscv-boom/fpga-zynq fpga-zynq
cd ~/git/fpga-zynq/zc706
make fetch-images
make fetch-riscv-linux
source ~/Xilinx/Vivado/2018.2/settings64.sh
make init-submodule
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

# in changed fpga-zynq:
cd zc706
source ~/Xilinx/Vivado/2018.2/settings64.sh
make vivado CONFIG=SliceBoomZynqConfig

# added u-boot
git submodule add https://github.com/Xilinx/u-boot-xlnx.git common/u-boot-xlnx
cd common/u-boot-xlnx/
git checkout -b zynq_branch f634657
# fails to work...


# trying https://github.com/josecm/fpga-images-zybo/blob/master/uramdisk.image.gz
# after getting ERROR: No cores found when running ./fesvr-zynq pk hello

#seems to work now
./fesvr-zynq pk hello
./fesvr-zynq +disk=/sdcard/riscv/root.bin bbl /sdcard/riscv/vmlinux

mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
./fesvr-zynq +blkdev=/sdcard/br-base.img /sdcard/br-base-bin


ssh root@192.168.1.5
scp dhrystone.riscv root@192.168.1.5:~/

sudo usermod -a -G tty $USER
# logout
screen /dev/ttyUSB0 115200
# kill screen: ctrl-A \
# make vivado:
# delete zc706/zc706_rocketchip_SliceBoomZynqConfig
# delete chipyard/sims/verilator/generated-src/zynq.Top.SliceBoomZynqConfig
cd ~/git/fpga-zynq/zc706
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
make boot-bin CONFIG=With768MbRam_SmallBoomZynqConfig

cd ~/git/fpga-zynq/zc706_MIG
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
make boot-bin CONFIG=With1GbRam_SmallBoomZynqConfig

make vivado CONFIG=SliceBoomZynqConfig

# geting license:
# add to .bashrc
export XILINXD_LICENSE_FILE=27000@xilinx.lisens.ntnu.no
# in ~/Xilinx/Vivado/2018.2/bin/unwrapped/lnx64.o :
./lmutil lmstat -a -c 27000@xilinx.lisens.ntnu.no
./lmutil lmstat -a
# if lmutil in Vivado/2018.2/bin/unwrapped/lnx64.o doesn't work:
ln -s /lib64/ld-linux-x86-64.so.2 /lib64/ld-lsb-x86-64.so.3
# vivado has to be started from the command line

#rebuilding fesvr:
```
cd ~/git/fpga-zynq/zc706
# configure environment
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
source ~/git/chipyard/env.sh
# remove build dir
rm -rf ../common/build
make -j fesvr-zynq
scp ../common/build/fesvr-zynq root@192.168.1.5:~/
# copy fevr into arm image
make ramdisk-open
cp ../common/build/fesvr-zynq ramdisk/home/root/fesvr-zynq
make ramdisk-close
sudo rm -rf ramdisk
# update image on sd
scp fpga-images-zc706/uramdisk.image.gz  root@192.168.1.5:/sdcard/
```


# update boot.bin
scp zc706_MIG_rocketchip_With1GbRam_SmallBoomZynqConfig/deliver_output/BOOT.bin  root@192.168.1.5:/sdcard/

# copy bitstream to arm linux
scp zc706_MIG_rocketchip_With1GbRam_SliceBoomZynqConfig/deliver_output/rocketchip_wrapper.bit  root@192.168.1.5:~/
#program fpga from linux:
cat rocketchip_wrapper.bit >/dev/xdevcfg
# if programming was successful this should be 1
cat /sys/class/xdevcfg/xdevcfg/device/prog_done