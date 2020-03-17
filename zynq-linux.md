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

# passwordless login:
# needs correct ownership to work
chown -R root:root /home/root
chmod 755 /home/root
chmod 700 ~/.ssh/
chmod 600 ~/.ssh/authorized_keys

# created script init-sd-ssh.sh (ramdisk/etc/init.d/init-sd-ssh.sh)
# create ssh keypair:
ssh-keygen -t rsa
# append ssh key to authorized keys
cat ~/.ssh/id_rsa.pub >> ramdisk/home/root/.ssh/authorized_keys
```
#!/bin/sh
chown -R root:root /home/root
chmod 755 /home/root
chmod 700 ~/.ssh/
chmod 600 ~/.ssh/authorized_keys
# mount sd
mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
```
ln -s ../init.d/init-sd-ssh.sh ../rc0.d/S99init-sd-ssh.sh
ln -s ../init.d/init-sd-ssh.sh ../rc1.d/S99init-sd-ssh.sh
ln -s ../init.d/init-sd-ssh.sh ../rc2.d/S99init-sd-ssh.sh
ln -s ../init.d/init-sd-ssh.sh ../rc3.d/S99init-sd-ssh.sh
ln -s ../init.d/init-sd-ssh.sh ../rc4.d/S99init-sd-ssh.sh
ln -s ../init.d/init-sd-ssh.sh ../rc5.d/S99init-sd-ssh.sh
ln -s ../init.d/init-sd-ssh.sh ../rc6.d/S99init-sd-ssh.sh
sudo chown --reference=rc0.d/K10dropbear rc*.d/S99init-sd-ssh.sh


mkdir /sdcard
mount /dev/mmcblk0p1 /sdcard
cp /sdcard/br-base* .
./fesvr-zynq +blkdev=br-base.img br-base-bin

