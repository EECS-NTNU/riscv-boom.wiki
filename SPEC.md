# own everything in spec folder - lock symbols before
export SPEC_DIR=~/git/spec2006v1.2
source ~/git/chipyard/env.sh

# fesvr update?
# in ~/git/chipyard/toolchains/riscv-tools/riscv-isa-sim/build
../configure --host=arm-linux-gnueabihf
make clean
make