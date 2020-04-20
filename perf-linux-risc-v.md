source ~/git/chipyard/env.sh
cd ~/git/FireMarshal/riscv-linux/tools/perf
make ARCH=riscv CROSS_COMPILE=riscv64-unknown-linux-gnu- WERROR=0
