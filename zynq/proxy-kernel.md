Changes:
* set CLOCK_FREQ to 50MHz in syscall.c to fix clock
* added more counters for -s output
    * the counter initialisation needs machine mode

# update proxy-kernel:
```
cd ~/git/boom-fpga/zc706
# configure environment
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
source ~/git/chipyard/env.sh
# remove build dir
rm -rf ../common/build
make proxy-kernel

# copy pk into arm image
make ramdisk-open
cp ../common/build/pk ramdisk/home/root/pk
make ramdisk-close
sudo rm -rf ramdisk
# update image on sd
scp fpga-images-zc706/uramdisk.image.gz  root@192.168.1.5:/sdcard/

# live update pk
scp ../common/build/pk root@192.168.1.5:~/pk
# dump pk
riscv64-unknown-elf-objdump -d ../common/build/pk > ../common/build/pk.dump
# copy to verilator folder
cp ../common/build/pk ~/git/chipyard/sims/verilator/pk
cp ../common/build/pk.dump ~/git/chipyard/sims/verilator/pk.dump
```
# performance events
performance events should be kept equal between rocket and boom
##Rocket performance events 
```
0x0100 exception
0x0200 load
0x0400 store
0x0800 amo
0x1000 system
0x2000 arith
0x4000 branch
0x8000 jal
0x10000 jalr
0x20000 mul
0x40000 div
0x80000 fp load
0x100000 fp store
0x200000 fp add
0x400000 fp mul
0x800000 fp mul-add
0x1000000 fp div/sqrt
0x2000000 fp other

0x0101 load-use interlock
0x0201 long-latency interlock
0x0401 csr interlock
0x0801 I$ blocked
0x1001 D$ blocked
0x2001 branch misprediction
0x4001 control-flow target misprediction
0x8001 flush
0x10001 replay
0x20001 mul/div interlock
0x40001 fp interlock

0x0102 I$ miss
0x0202 D$ miss
0x0402 D$ release
0x0802 ITLB miss
0x1002 DTLB miss
0x2002 L2 TLB miss
```
##Slice performance events
```
0x0100 exception
0x0200 nop
0x0400 nop
0x0800 nop
0x1000 nop
0x2000 nop
0x4000 branch resolved
0x8000 nop
0x10000 nop

0x0101 nop
0x0201 nop
0x0401 nop
0x0801 I$ blocked
0x1001 nop
0x2001 branch misprediction
0x4001 control-flow target misprediction
0x8001 flush

0x0102 I$ miss
0x0202 nop - D$ miss
0x0402 nop -'D$ release
0x0802 ITLB miss
0x1002 nop - DTLB miss
0x2002 L2 TLB miss

0x0103 DLQ0
0x0203 CRQ0
0x0403 IQ0

0x0104 DLQ1
0x0204 CRQ1
0x0404 IQ1
```