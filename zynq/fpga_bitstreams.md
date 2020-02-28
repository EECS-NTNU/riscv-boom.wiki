# generating bitstreams/BOOT.bin
generates the bitstream (rocketchip_wrapper.bit) and integrates it into the bootloader (BOOT.bin)
e.g. in boom-fpga/zc706_MIG/zc706_MIG_rocketchip_SmallBoomZynqConfig/deliver_output
### delete old verilog:
```
rm -r ~/git/chipyard/sims/verilator/generated-src/zynq.Top.*
```
### for 1GB MIG 
```
cd ~/git/boom-fpga/zc706_MIG
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
make boot-bin CONFIG=With1GbRam_SmallBoomZynqConfig
```
### for 768MB ARM
this requires the arm linux to only use 256MB of RAM (configured in uboot)
```
cd ~/git/boom-fpga/zc706
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
make boot-bin CONFIG=With768MbRam_SmallBoomZynqConfig
```

# programming the bitstream
###option 1: update and reboot:
persistent
```
# in arm linux - mount sd:
mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
```
```
# update boot.bin on sd
scp zc706_MIG_rocketchip_With1GbRam_SmallBoomZynqConfig/deliver_output/BOOT.bin  root@192.168.1.5:/sdcard/
```
```
# in arm linux:
reboot
```
###option 2: live flash:
temporary
```
# copy bitstream to arm linux
scp zc706_MIG_rocketchip_With1GbRam_SliceBoomZynqConfig/deliver_output/rocketchip_wrapper.bit  root@192.168.1.5:~/
```
```
#program fpga from arm linux:
cat rocketchip_wrapper.bit >/dev/xdevcfg
# if programming was successful this should be 1
cat /sys/class/xdevcfg/xdevcfg/device/prog_done
```
