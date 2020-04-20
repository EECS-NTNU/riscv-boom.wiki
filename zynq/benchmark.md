
scp zc706_MIG_rocketchip_With1GbRam_MediumBoomZynqConfig/deliver_output/rocketchip_wrapper.bit  root@192.168.1.5:~/MediumBoomZynqConfig.bit

./init-sd-ssh.sh
nohup /sdcard/riscv-spec-test/flash-and-benchmark.sh small.bit &
tail -f nohup.out

# only pk
/sdcard/riscv-spec-test/flash-bitstream.sh DnbBoomZynqConfig.bit
/sdcard/riscv-spec-test/run-fesvr.sh DnbBoomZynqConfig.bit