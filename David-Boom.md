test program:
$RISCV/bin/riscv64-unknown-elf-gcc -nostdlib -nostartfiles -static -T link.ld test.S -o test.elf
$RISCV/bin/riscv64-unknown-elf-objdump -d test.elf > test.od
make -j6 run-binary-debug BINARY=test.elf CONFIG=SliceBoomConfig

make -j6 CONFIG=SliceBoomConfig run-fast debug

trace:
make -j6 run-binary-debug BINARY=test.elf CONFIG=SliceBoomConfig
python2 pipeview-helper.py -f test.example.TestHarness.SliceBoomConfig.out > clean_trace.out
python2 o3-pipeview.py --color --store_completions -o pipeview.out clean_trace.out
less -r pipeview.out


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

TODO: 
*[x] find out what busy table bypass does
    * allows phyiscal registers to be set busy and correctly looked up in the same cycle -disabled by default and unnecessary for LSC
*[x] branch masking details - i.e. is it necessary to track in A/B-queue
*[ ] email boom mailing list about broken visualisation
*[ ] investigate scoreboard commit mentioned by LSC instead of ROB
*[ ] dual issue?
*[ ] extract busytable from rename to separate stage
*[ ] dispatch:
    *[ ] busy at head
    *[ ] select issue queue
    *[ ] select correct dispatcher for load
    *[ ] A/B mem bit
