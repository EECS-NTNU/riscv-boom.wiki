* firesim manager vs simulation
* midas
* bridge drivers
* wolverine communication
* wolverine memmory
* vivado version

* how to make changes maintainable

nice to have:
* multiple instances per FPGA
* simulated network between instances on different FPGAs
* traceing

problematic:
* ILA

* wolverine demo
* midas ZynqShim
* use mig directly instead of using convey mc?
* fpga-tidbits
* midas on zc706
    * push and pull (DMA) not implemented
        * Dromajo, TraverV, Printf and NIC require DMA
        * https://forums.xilinx.com/t5/Xcell-Daily-Blog-Archived/The-Zynq-PS-PL-Part-Eight-Zynq-DMA-Adam-Taylor-s-MicroZed/ba-p/441092
        * https://forums.xilinx.com/t5/Xcell-Daily-Blog-Archived/Zynq-DMA-Part-Two-Adam-Taylor-s-MicroZed-Chronicles-Part-29/ba-p/443324
* DefaultZC706Config
* sim/midas/src/main/cc/simif_f1.cc
* linux
* spec on x86 - branch miss rate


issues:
* vivado license not working
* 4 AEs per card?
    * multiple instances of one design?
* what does disp_inst fo and where does it come from
    * always 0 for wolverine
* NUM_MC_PORTS
* how is finished insn noticed?
    * idle?
    disp_idle - CAE is idle – all memory operations must be complete
* permission denied:
    cd /opt/convey/utils/
    ./wxcsr wxpfwa0 rd ae0 0


export XILINXD_LICENSE_FILE=2100@lisens.idi.ntnu.no
source /opt/convey/pdk2/latest/settings.sh
source /opt/Xilinx/Vivado/2014.4/settings64.sh
export CNY_PERSONALITY_PATH=~/cae_vadd64/personalities/
source scl_source enable devtoolset-8
cd ~/cae_vadd64/phys/
make clean
make pers
ls -latr ../personalities/
cat ../personalities/customdb
# echo "65008.1.1.4.0,wolverine_chip_dram2" >>  ../personalities/customdb
cd ~/cae_vadd64/app/
make fesvr-wolverine
./fesvr-wolverine ibda.elf
# change name in ~/cae_vadd64/personalities/customdb to vadd
cd ~/cae_vadd64/app/
./app

/opt/convey/bin/wxinfo 
Logical    Physical       State       Arch     Mem Size    Owner    Signature
  wxcp1     wxpfwa0     Enabled    WX_2000      32G/32G             0.0.0.0.0
  wxcp2     wxpfwb0     Enabled    WX_2000      32G/32G             0.0.0.0.0
  wxcp0     wxpfwc0     Enabled    WX_2000      32G/32G          65000.0.0.4.0
  wxcp3     wxpfwd0     Enabled    WX_2000      32G/32G             0.0.0.0.0

#try to connect to license server
cd /opt/Xilinx/Vivado/2014.4/bin/unwrapped/lnx64.o/
./lmutil lmstat -a -c 27000@xilinx.lisens.ntnu.no

git clone https://github.com/firesim/firesim firesim-zynq
cd firesim-zynq
git checkout zynq-support-redux
sudo apt install automake
./build-setup.sh
cd sim/
source ../env.sh
make replace-rtl
make PLATFORM=zynq TARGET_CONFIG=FireSimSmallSystemConfig PLATFORM_CONFIG=ZC706Config fpga


cd ~/git/firesim/sim/
source ../env.sh


# vivado bitstream gen:
~/git/riscv-boom.wiki/scripts/vpn-shell.sh
source ~/Xilinx/Vivado/2018.2/settings64.sh
cd git/convey/cae_vadd64/phys
nice -n10 vivado -verbose -mode batch -source synth.tcl -log synth.log
nice -n10 vivado -verbose -mode batch -source place.tcl -log place.log
nice -n10 vivado -verbose -mode batch -source route.tcl -log route.log
nice -n10 vivado -verbose -mode batch -source bitgen.tcl -log bitgen.log

export CNY_PERSONALITY_PATH=~/personalities/
mkdir -p ~/personalities
echo "65000.1.1.4.0,65000" >> ~/personalities/customdb
mkdir -p ~/personalities/65000.1.1.4.0
ln -s ~/cae_vadd64.released/20_06_17_11/ae_fpga.tgz ~/personalities/65000.1.1.4.0/
cd ~/cae_vadd64/app/
./app

#zynq bitstream:
~/git/riscv-boom.wiki/scripts/vpn-shell.sh
source ~/Xilinx/Vivado/2019.2/settings64.sh
# seems to not exist for 2019 - vitis?
source ~/Xilinx/SDK/2018.2/settings64.sh
cd ~/firesim-zynq/sim/
source ../env.sh
# need vivado 2019.2
# make bitstream PLATFORM=zynq TARGET_CONFIG=FireSimZynqRocketConfig PLATFORM_CONFIG=BaseZC706Config
make PLATFORM=zynq TARGET_CONFIG=FireSimSmallSystemConfig PLATFORM_CONFIG=ZC706Config fpga


~/git/riscv-boom.wiki/scripts/vpn-shell.sh

cd ~/firesim-zynq/sim/
source ../env.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
make PLATFORM=zynq TARGET_CONFIG=FireSimSmallSystemConfig PLATFORM_CONFIG=ZC706Config CXX=arm-linux-gnueabihf-g++ zynq-driver


sudo strace /opt/convey/utils/wxcsr /dev/wxpfwc0 rd ae0 0x2 2> trace4.out
sudo gdb --args /opt/convey/utils/wxcsr /dev/wxpfwc0 wr ae0 0x2 0xDEADBEEF
>catch syscall ioctl
>r
>c
>c
>x/100xg $sp-400 # print stack - turned out to be useless
>info registers
># ioctl request
>i r rsi 
># ioctl arg? ptr to wx_fw_dev_access_ctl_t?
>i r rdx 
>x/100xw $rdx

# change device permissions to not require sudo
sudo chmod 777 /dev/wxpfwc0
sudo chmod 777 /dev/wxpfwa0
sudo chmod 777 /dev/wxpfwb0
sudo chmod 777 /dev/wxpfwd0

cd ~/git/chipyard-dev/sims/verilator/
source ../../env.sh
make verilog SUB_PROJECT=wolverine CONFIG=RocketWolverineConfig

sudo ifconfig enx00e04c534458 192.168.1.1 netmask 255.255.255.0 up
ssh root@192.168.1.5

export XILINXD_LICENSE_FILE=2100@lisens.idi.ntnu.no
source /opt/convey/pdk2/latest/settings.sh
source /opt/Xilinx/Vivado/2014.4/settings64.sh
export CNY_PERSONALITY_PATH=~/cae_vadd64/personalities/
cd ~/cae_vadd64/app/
./fesvr-wolverine +blkdev=./spec2006.img spec2006-bin

cd ~/git/firesim/sim/
source ../env.sh
make run-verilator-debug SIM_BINARY=~/Downloads/ibda.elf TARGET_CONFIG=FireSimNoDmaSystemConfig


make TARGET_CONFIG=FireSimNoDmaSystemConfig PLATFORM_CONFIG=WolverineConfig verilog

# TODO: deal with AbstractClockGate

# firesim on lobo
ssh davidcme@lobo.idi.ntnu.no

export XILINXD_LICENSE_FILE=2100@lisens.idi.ntnu.no
source /opt/convey/pdk2/latest/settings.sh
source /opt/Xilinx/Vivado/2014.4/settings64.sh
source scl_source enable devtoolset-8
source scl_source enable sclo-git25
source scl_source enable rh-python36
cd ~/git/firesim/sim/
source ../env.sh
make run-verilator-debug  SIM_BINARY=~/cae_vadd64/app/ibda.elf



make TARGET_CONFIG=FireSimNoDmaSystemConfig PLATFORM_CONFIG=WolverineConfig PLATFORM=convey replace-rtl

make TARGET_CONFIG=FireSimNoDmaSystemConfig PLATFORM_CONFIG=WolverineConfig PLATFORM=convey SIM_BINARY=~/Downloads/ibda.elf run-verilator-debug

export CNY_PERSONALITY_PATH=/home/davidcme/git/firesim/sim/generated-src/convey/FireSim-FireSimNoDmaSystemConfig-WolverineConfig/convey/personalities/
/home/davidcme/git/firesim/sim/output/convey/FireSim-FireSimNoDmaSystemConfig-WolverineConfig/FireSim-convey ~/cae_vadd64/app/ibda.elf



/home/davidcme/git/firesim/sim/output/convey/FireSim-FireSimNoDmaSystemConfig-WolverineConfig/FireSim-convey +permissive  +waveform=ibda.vpd +fesvr-step-size=128 +mm_relaxFunctionalModel_0=0 +mm_writeMaxReqs_0=10 +mm_readMaxReqs_0=10 +mm_writeLatency_0=30 +mm_readLatency_0=30 +shmemportname0=0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000 +macaddr0=00:00:00:00:00:02 +niclog0=niclog0 +linklatency0=6405 +netbw0=100 +netburst0=8 +nic-loopback0 +tracefile=TRACEFILE +blkdev-in-mem0=128 +blkdev-log0=blkdev-log0 +autocounter-readrate=1000 +autocounter-filename=AUTOCOUNTERFILE +dramsim +max-cycles=100000000  +permissive-off ~/cae_vadd64/app/ibda.elf

/home/davidcme/git/firesim/sim/output/convey/FireSim-FireSimNoDmaSystemConfig-WolverineConfig/FireSim-convey +permissive +fesvr-step-size=128 +mm_relaxFunctionalModel_0=0 +mm_writeMaxReqs_0=10 +mm_readMaxReqs_0=10 +mm_writeLatency_0=30 +mm_readLatency_0=30  +permissive-off ~/cae_vadd64/app/ibda.elf

cd ~/git/firesim/sim
git pull origin zynq-support-redux
cd target-rtl/chipyard/
git pull origin convey-firesim
cd ~/git/firesim/sim

make TARGET_CONFIG=FireSimNoDmaSystemConfig PLATFORM_CONFIG=WithSynthAsserts_WolverineConfig PLATFORM=convey fpga convey-app
export CNY_PERSONALITY_PATH=/home/davidcme/git/firesim/sim/generated-src/convey/FireSim-FireSimNoDmaSystemConfig-WithSynthAsserts_WolverineConfig/convey/personalities/
/home/davidcme/git/firesim/sim/output/convey/FireSim-FireSimNoDmaSystemConfig-WithSynthAsserts_WolverineConfig/FireSim-convey +permissive +fesvr-step-size=128 +mm_relaxFunctionalModel_0=0 +mm_writeMaxReqs_0=10 +mm_readMaxReqs_0=10 +mm_writeLatency_0=30 +mm_readLatency_0=30  +permissive-off ~/cae_vadd64/app/ibda.elf

/home/davidcme/git/firesim/sim/output/convey/FireSim-FireSimNoDmaSystemConfig-WithSynthAsserts_WolverineConfig/FireSim-convey +permissive +fesvr-step-size=5000 +mm_relaxFunctionalModel_0=0 +mm_writeMaxReqs_0=10 +mm_readMaxReqs_0=10 +mm_writeLatency_0=30 +mm_readLatency_0=30 +blkdev0=~/cae_vadd64/app/spec2006.img +permissive-off ~/cae_vadd64/app/spec2006-bin


#mega boom
make TARGET_CONFIG=FireSimNoDmaMegaBoomConfig PLATFORM_CONFIG=WolverineConfig PLATFORM=convey fpga convey-app
export CNY_PERSONALITY_PATH=/home/davidcme/git/firesim/sim/generated-src/convey/FireSim-FireSimNoDmaMegaBoomConfig-WolverineConfig/convey/personalities/
/home/davidcme/git/firesim/sim/output/convey/FireSim-FireSimNoDmaMegaBoomConfig-WolverineConfig/FireSim-convey +permissive +fesvr-step-size=5000 +mm_relaxFunctionalModel_0=0 +mm_writeMaxReqs_0=10 +mm_readMaxReqs_0=10 +mm_writeLatency_0=30 +mm_readLatency_0=30 +blkdev0=~/cae_vadd64/app/spec2006.img +permissive-off ~/cae_vadd64/app/spec2006-bin
 