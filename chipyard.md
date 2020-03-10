git clone https://github.com/ucb-bar/chipyard.git
cd chipyard
./scripts/init-submodules-no-riscv-tools.sh
# got errors that directories were not empty
rm -r generators/rocket-chip/api-config-chipsalliance/*
rm -r tools/barstools/mdf/*
./scripts/init-submodules-no-riscv-tools.sh
./scripts/build-toolchains.sh
cd sims/verilator
make debug
# pycharm import (use sbt for build and import and don't override)
# change origins