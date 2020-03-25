# instalation notes:
```
conda install --file python-requirements.txt
```
# build images
we need the version WITH disk (NOT -d) for the fpga
```
cd ~/git/FireMarshal
source ~/git/chipyard/env.sh
./marshal -v  build br-base.json
# with no disk for spike
./marshal -v -d build br-base.json
# run on spike
./marshal -d launch -s br-base.json
# user: root password: firesim
# shutdown: poweroff
```
## spec image:
```
./marshal -v  build spec2006.json

# in booted image:
cd /riscv-spec-test
./run.sh
```
### fast trial run using qemu - much faster than spike/fpga
```
./marshal -v launch spec2006.json
```
./fesvr-zynq +blkdev=/sdcard/spec2006.img /sdcard/spec2006-bin

# mount image in ARM so data can be transferred
root@zynq:~# mkdir /spec2006
root@zynq:~# mount -o loop /sdcard/spec2006.img /spec2006    
root@zynq:~# umount /spec2006/
root@zynq:~# rm -r /spec2006/


# (seqential) io performance

## from sd card:
```
dd if=/dev/zero of=test1.dd bs=1M count=100 oflag=dsync
100+0 records in
100+0 records out
104857600 bytes (105 MB, 100 MiB) copied, 69.8506 s, 1.5 MB/s

dd of=/dev/null if=test1.dd bs=1M count=100 oflag=dsync
100+0 records in
100+0 records out
104857600 bytes (105 MB, 100 MiB) copied, 43.0203 s, 2.4 MB/s
```
## from arm ram (in arm linux ramdisk:
```
dd if=/dev/zero of=test1.dd bs=1M count=100 oflag=dsync
100+0 records in
100+0 records out
104857600 bytes (105 MB, 100 MiB) copied, 71.4223 s, 1.5 MB/s

dd of=/dev/null if=test1.dd bs=1M count=100 oflag=dsync
100+0 records in
100+0 records out
104857600 bytes (105 MB, 100 MiB) copied, 41.6672 s, 2.5 MB/s
```