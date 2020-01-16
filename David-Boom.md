test program:
$RISCV/bin/riscv64-unknown-elf-gcc -nostdlib -nostartfiles -static -T link.ld test.S -o test.elf
$RISCV/bin/riscv64-unknown-elf-objdump -d test.elf > test.od
make -j6 run-binary-debug BINARY=test.elf CONFIG=SliceBoomConfig


$RISCV/bin/riscv64-unknown-elf-gcc -nostdlib -nostartfiles -static -T link.ld bootloader.S -o bootloader.elf
$RISCV/bin/riscv64-unknown-elf-objdump -d bootloader.elf > bootloader.od

make -j6 CONFIG=SliceBoomConfig run-fast debug

trace:
make -j6 run-binary-debug BINARY=test.elf CONFIG=SliceBoomConfig
python2 pipeview-helper.py -f test.example.TestHarness.SliceBoomConfig.out > clean_trace.out
python2 o3-pipeview.py --color --store_completions -o pipeview.out clean_trace.out
less -r pipeview.out
//search in less by using / followed by pattern
//G is end g is start


make -j6 run-binary-debug BINARY=test.elf CONFIG=SmallBoomConfig
python2 pipeview-helper.py -f test.example.TestHarness.SmallBoomConfig.out > clean_trace.out
python2 o3-pipeview.py --color --store_completions -o pipeview.out clean_trace.out
less -r pipeview.out


cd git/chipyard
source env.sh
cd sims/verilator

notes:
CtrlSigs.inst_unique/MicroOp.is_unique signals csr & amo etc. - only instruction in pipeline

busy table:
- bypass seems to enable marking newly allocated registers as busy

mem path:
mem issue queue => memExeUnit => MemAddrCalcUnit => LSU

potential problem: load/store info is provided by dispatch_uops
normally everything up to that point is in order - no longer the case!
Might lead to load/store ordering problems without store splitting bc they seems to be inserted into ldq/stq in that order - seems to be worked around - lsu line 29

lsu line 26 sounds like address without data is possible => splitting?

why only one IQT_INT/IQT_MEM? parameters:185
* memWidth calculation parameters:188
* int_width in execution-units:110
* no need for brunit in B queue? - 2 could be problematic...
* because existing dispatchers are stupid?
* issue -> iregister_read -> exe_units?
* we only want b queue to have a basic alu + maybe mul - no br/csr/div/Ifpu

dis_hazards core:553

TODO: 
* [x] find out what busy table bypass does
    * allows phyiscal registers to be set busy and correctly looked up in the same cycle -disabled by default and unnecessary for LSC
* [x] branch masking details - i.e. is it necessary to track in A/B-queue
* [x] extract busytable from rename to separate stage
* [x] dispatch:
    * [x] busy at head
    * [x] select issue queue
    * [x] select correct dispatcher for load
    * [x] A/B mem bit
* [x] email boom mailing list about broken visualisation
* [ ] float
* [ ] a/b in pipeview - why is wrap around white?
* [ ] IBDA
* [ ] check if it is possible to use only some of the ren_uops
* [ ] investigate scoreboard commit mentioned by LSC instead of ROB
* [ ] dual issue?
