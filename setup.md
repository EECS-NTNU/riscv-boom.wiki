# setting up on a new pc
```
sudo apt install net-tools
sudo apt install htop
sudo apt install snapd
sudo snap install intellij-idea-ultimate --classic
sudo apt install openconnect
sudo apt install gtkwave
#multi terminal history into one: in ~/.bashrc
export PROMPT_COMMAND='history -a'

sudo apt install git
sudo apt install make
sudo apt install autoconf
sudo apt install gawk
sudo apt install gettext
sudo apt-get install libfl2  # Ubuntu only (ignore if gives error)
sudo apt-get install libfl-dev  # Ubuntu only (ignore if gives error)
# go through:
https://chipyard.readthedocs.io/en/latest/Chipyard-Basics/Initial-Repo-Setup.html

# install vivado
# https://blog.lazy-evaluation.net/posts/linux/vivado-2018.3-buster.html
sudo apt install libtinfo5
./Xilinx_Vivado_SDK_Web_2018.2_0614_1954_Lin64.bin
# add to ~/.bashrc
export XILINXD_LICENSE_FILE=27000@xilinx.lisens.ntnu.no
# fix license stuff
sudo ln -s /lib64/ld-linux-x86-64.so.2 /lib64/ld-lsb-x86-64.so.3

# chipyard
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
make -j20 CONFIG=DnbBoomConfig
make -j20 run-fast CONFIG=DnbBoomConfig

# fpga
git clone https://github.com/davidmetz/fpga-zynq.git
cd fpga-zynq/
git submodule init
git submodule update

# launch vpn namespace (better-vpn.md)

# in vpn namespace terminal
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
source ~/git/chipyard/env.sh
```
