# setting up on a new ubuntu/mint pc
```
sudo apt install net-tools
sudo apt install htop
sudo apt install snapd
sudo snap install intellij-idea-ultimate --classic
# increase inotify limit for intellij:
# https://confluence.jetbrains.com/display/IDEADEV/Inotify+Watches+Limit
sudo apt install openconnect
sudo apt install gtkwave
#multi terminal history into one: in ~/.bashrc
export PROMPT_COMMAND='history -a'
```

## install vivado
```
# https://blog.lazy-evaluation.net/posts/linux/vivado-2018-3-buster.html
sudo apt install libtinfo5
./Xilinx_Vivado_SDK_Web_2018.2_0614_1954_Lin64.bin
# add to ~/.bashrc
export XILINXD_LICENSE_FILE=27000@xilinx.lisens.ntnu.no
# fix license stuff
sudo ln -s /lib64/ld-linux-x86-64.so.2 /lib64/ld-lsb-x86-64.so.3
```

## chipyard
```
# run inside git dir
./scripts/chipyard-deps.sh
git clone https://github.com/EECS-NTNU/chipyard.git
cd chipyard
git checkout LSC-dev
./scripts/init-submodules-no-riscv-tools.sh
./scripts/build-toolchains.sh

cd generators/boom/
git checkout DNB-dev
cd ../..
cd sims/verilator/
source ~/git/chipyard/env.sh
make -j20 CONFIG=SmallBoomConfig
make -j20 run-fast CONFIG=SmallBoomConfi
```
## fpga
```
git clone https://github.com/davidmetz/fpga-zynq.git
cd fpga-zynq/
git submodule init
git submodule update

# launch vpn namespace in other terminal
~/git/riscv-boom.wiki/scripts/launch-vpn.sh

# create vpn namespace terminal:
~/git/riscv-boom.wiki/scripts/vpn-shell.sh
# in that terminal:
cd ~/git/fpga-zynq/zc706_MIG/
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
source ~/git/chipyard/env.sh
# make uboot once to get the tools needed to close the ramdisk
# needs libssl-dev
make arm-uboot
make boot-bin CONFIG=WithL2TLB_WithL2Cache_With1GbRam_SmallBoomZynqConfig
```
## firemarshal
```
cd ~/git
git clone https://github.com/firesim/FireMarshal.git
cd FireMarshal
sudo apt-get install python3-setuptools
pip3 install wheel
pip3 install -r python-requirements.txt
./init-submodules.sh
source ~/git/chipyard/env.sh
./marshal -v build workloads/br-base.json
```
## add ssh key for passwordless zynq
```
# create ssh keypair:
ssh-keygen -t rsa
# use default options
cd ~/git/fpga-zynq/zc706
make ramdisk-open
# append ssh key to authorized keys
cat ~/.ssh/id_rsa.pub >> ramdisk/home/root/.ssh/authorized_keys
make ramdisk-close
# remove ramdisk mount folder
sudo rm -rf ramdisk
# start zynq (ssh root@192.168.1.5 pw:root) and run ./init-sd-ssh.sh on it
# copy image over
scp fpga-images-zc706/uramdisk.image.gz root@192.168.1.5:/sdcard/
# reboot zynq
```