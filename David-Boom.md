test program:
$RISCV/bin/riscv64-unknown-elf-gcc -nostdlib -nostartfiles -static -T link.ld test.S -o test.elf
$RISCV/bin/riscv64-unknown-elf-objdump -d test.elf > test.od
make -j6 run-binary-debug BINARY=test.elf CONFIG=SliceBoomConfig


$RISCV/bin/riscv64-unknown-elf-gcc -nostdlib -nostartfiles -static -T link.ld ibda.S -o ibda.elf
$RISCV/bin/riscv64-unknown-elf-objdump -d ibda.elf > ibda.od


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

test: // needs folder intact?
make -j6 run-fast CONFIG=SliceBoomConfig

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
* [x] float
* [x] pipeview script rewrite
    * cycle time now matches waveform
    * improved preprocessor performance
    * fixed: wrap around seems to break a/b coloring (white instead of gray)
* [x] float store fix:
    * [x] test
* [x] a/b in pipeview - why is wrap around white?
* [x] look into branch prediction

Improvements:
* [x] IBDA
    * flush/branch misspredict handling
        * track only commits?
            * makes buildup a bit slower but no need for flush/branch
    * instruction slice table(IST) 
        * associative tag array? m entry n way
    * register dependency table(RDT).
        * 32*48 bit table?
    * [ ] tradeoff: smaller IST (could be wrong)?
    * [ ] figure out good way to get pc - don't use debug_pc
* [ ] a/b queue bypass?
* [ ] allow queue to add fewer than core_width insns
    * check if it is possible to use only some of the ren_uops - answer seems to be yes
* [ ] dual issue for a/b queue?
    * should be possible by changing the issue unit+dispatch
* [ ] reduce fetch queue? Use rocket frontend?
* [ ] investigate scoreboard commit mentioned by LSC instead of ROB
* [ ] ask magnus to add to chipyard
* [ ] LSC spectre 
    * demo vuln?
    
* [ ] FPGA
    * get Z706
    * build suitable config using chipyard
    * generate image 
    * profit
* [ ] pc based on ftq - Erling
* [ ] use lob+insn in ist - Erling    

* [ ] studentweb master course
* [ ] semester fee