#in uboot master

sudo apt-get install libssl-dev
export CROSS_COMPILE=arm-linux-gnueabihf-
export ARCH=arm
source ~/Xilinx/Vivado/2018.2/settings64.sh
source ~/Xilinx/SDK/2018.2/settings64.sh
make distclean
make zynq_zc706_defconfig
make


# default bitstream seems to not be included - broken symlink...

# copied files using windows...

# do we need a crossover cable? - no

# boot fails because /dev/mmcblk0p2 (root partition) doesn't exist - probably second partition on sd
# in uboot terminal:
# limit kernel to first 256 mb
setenv bootargs "console=ttyPS0,115200 earlyprintk mem=256M"
setenv sdboot "echo Copying Linux from SD to RAM... && fatload mmc 0 ${kernel_load_address} uImage && fatload mmc 0 ${devicetree_load_address} devicetree.dtb && echo Copying ramdisk... && fatload mmc 0 ${ramdisk_load_address} ${ramdisk_image} && bootm ${kernel_load_address} ${ramdisk_load_address} ${devicetree_load_address}"

# root - root

mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
./fesvr-zynq +blkdev=/sdcard/br-base.img /sdcard/br-base-bin

# in arm linux
mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
./fesvr-zynq +blkdev=/sdcard/spec2006.img /sdcard/spec2006-bin

# update BOOT.bin:
## in linux
mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
## on pc:
scp BOOT.bin root@192.168.1.5:/sdcard/
## in linux
reboot
# ssh quit sequence: enter ~ .

# ramdisk arm version - not worth it:
# in uboot: save env config to spi
setenv bootargs "console=ttyPS0,115200 earlyprintk mem=1024M"
setenv sdboot "echo Copying Linux from SD to RAM... && fatload mmc 0 ${kernel_load_address} uImage && fatload mmc 0 ${devicetree_load_address} devicetree.dtb && echo Copying ramdisk... && fatload mmc 0 ${ramdisk_load_address} ${ramdisk_image} && bootm ${kernel_load_address} ${ramdisk_load_address} ${devicetree_load_address}"
saveenv

mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
cp /sdcard/br-base* .
./fesvr-zynq +blkdev=br-base.img br-base-bin

