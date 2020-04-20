~/git/riscv-boom.wiki/scripts/launch-vpn.sh

~/git/riscv-boom.wiki/scripts/vpn-shell.sh

cd ~/git/fpga-zynq/zc706_MIG/
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
source ~/git/chipyard/env.sh

make boot-bin CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumBoomZynqConfig
make boot-bin CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumSliceBoomZynqConfig
make boot-bin CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumDnbBoomZynqConfig
make boot-bin CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumCasBoomZynqConfig

make transfer CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumBoomZynqConfig
make transfer CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumSliceBoomZynqConfig
make transfer CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumDnbBoomZynqConfig
make transfer CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumCasBoomZynqConfig

scp -r root@192.168.1.5:/sdcard/results/output-WithL2TLB_WithL2Cache_With1GbRam_MediumBoomZynqConfig.bit-*/ ./
scp -r root@192.168.1.5:/sdcard/results/output-WithL2TLB_WithL2Cache_With1GbRam_MediumSliceBoomZynqConfig.bit-*/ ./
scp -r root@192.168.1.5:/sdcard/results/output-WithL2TLB_WithL2Cache_With1GbRam_MediumDnbBoomZynqConfig.bit-*/ ./
scp -r root@192.168.1.5:/sdcard/results/output-WithL2TLB_WithL2Cache_With1GbRam_MediumCasBoomZynqConfig.bit-*/ ./


make boot-bin CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumBranchDnbBoomZynqConfig
make transfer CONFIG=WithL2TLB_WithL2Cache_With1GbRam_MediumBranchDnbBoomZynqConfig