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


cd ~/git/chipyard
source env.sh
cd sims/verilator

cd ~/git/FireMarshal/boards/firechip/base-workloads/spec2006/overlay/riscv-spec-test/400.perlbench
~/git/chipyard/sims/verilator/simulator-example-DnbBoomConfig-debug -V ~/git/chipyard/sims/verilator/pk -s perlbench -I. -I./lib gv.pl > /home/david/git/FireMarshal/boards/firechip/base-workloads/spec2006/overlay/riscv-spec-test/output/perlbench.1.out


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

branch prediction:
* messy due to compressed (0x0080000016.0 lb a4, 0(a3) across 2 fetch packets)
* boom seems to complete fetch packets even if prediction is different?
* even if a taken branch is correctly predicted there is one cycle where the wrong pc is fetched
* why is an address with C=12 valid? Should be steps of 8!
* update.taken not used?
* btb replacement policy is really stupid...

values erling:
    LargeBoomConfig= 4781 Dhrystone/sec
    SmallBoomConfig= 1922
    SmallBoomConfig WITH Large BP = 2288
    SmallBoomConfig NLP = 1428
david:
    collision keep first = 1384
    flush and tell = 1412
    keep first + random next = 1412
    default lsc = 1562
    default changed tag/idx = 1384
    keep first + random next default tag/idx = 1539
    keep first + default tag/idx = 1509
    flush and tell + default tag/idx = 1564
    default - 8 wide fetch = 1547
    default read during write = 1539 ??
    targeted write + read during write = 1530
    targeted write + no read during write =  1535
small boom btb+gshare:
    pseudo in order = 1327
    lsc 1 alu: 1559 // decode+dispatch width is 2
    small boom 1 alu: 1747

large boom btb+gshare:
    pseudo in-order: 1515
    lsc 1 alu: 1760 // decode+dispatch width is 2
    lsc 2 alu: 1858
    small boom 1 alu: 1896
    small boom 2 alu: 2400

Done: 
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
* [x] ask magnus to add to chipyard
* [x] IBDA
    * flush/branch misspredict handling
        * track only commits?
            * makes buildup a bit slower but no need for flush/branch
    * instruction slice table(IST) 
        * associative tag array? m entry n way
    * register dependency table(RDT).
        * 32*48 bit table?
    * [ ] tradeoff: smaller IST (could be wrong)?
    * [x] figure out good way to get pc - don't use debug_pc
* [x] LSC spectre - erling
    * demo vuln?
* [x] FPGA
    * [x] get Z706
    * [x] get vivado license
    * [x] build suitable config using chipyard
    * [x] generate image 
    * works and runs linux!
* [x] pc based on ftq - Erling
* [x] rdt with physical registers - Erling
* [x] fpga memory latency - l2?
    * did some benchmarking
* [x] download more ram
* [x] put fpga stuff into git
* [x] check address stuff for non-mig image
* [x] remove unneccessary peripherals (block device etc)
    * turns out to be important after all
* [x] find out what WithoutTLMonitors does
    * deactivates tilelink monitoring - apparently faster synthesis/compilation
* [x] use ARM core RAM as ramdisk - copy image from sd before running
    * based on dd this seems to not affect performance
* [x] figure out uboot
    * turns out there was some config stored in spi flash
* [x] check why tinymembench is broken
    * seems to originate from clock update?
    * nope - slice vs small?
    * solved - wrong ram size....
* [x] make critical insns got to iq instead of dlq
* [x] make queue statistics automatic + dependent on core width
* [x] rdt ignore store data
* [x] # syscalls in proxykernel
* [x] measure linux time
* [x] casino
* [x] overhead comparison
* [x] timer interrupt based timeout for PK
    * modified fesvr instead
* [x] perlbench 0 fails for dnb
    * solved
* [x] L2 Cache
    * https://github.com/sifive/block-inclusivecache-sifive
* [x] see if large boom fits in fpga
* [x] try new chipyard.config.WithL2TLBs(1024) ++ on fpga
* [x] allow queue to add fewer than core_width insns
    * check if it is possible to use only some of the ren_uops - answer seems to be yes
* [x] Get the benchmarks in our own repo
* [x] Modify such that we print our perf-counters as well
* [x] sync ram bug report
* [x] figure out in order float store
* [x] CRQ DLQ width - erling
* [x] DLQ urgency
* [x] ibda for branches?
    * [x] created Dnb config
* [x] dual issue for a/b queue?
    * should be possible by changing the issue unit+dispatch
    * [x] make float work
    * [x] enable dual issue
    * [ ] allow float in b?
    * [ ] shifting iq
* [x] Pseudo in order
    * store handeling
    * [x] port from cas

TODO:
* [ ] a/b queue bypass?
* [ ] investigate scoreboard commit mentioned by LSC instead of ROB
* [ ] A queue (with the lowest index dispatch port) gets prioritized when passing out grants
    * figure out better mechanism
* [ ] https://github.com/ccelio/coremarkpro-util-make-riscv
* [ ] Flush ist on flush.i?
* [ ] fix branch mispredict in pk
* [ ] bram based rdt
* [ ] mark stuff when adding to ist
* [ ] investigate DnB IQ issue width
* [ ] misprediction at retire - erling
* [ ] stats at retire - erling
* [ ] how do trace based simulators handle branch resolution/prediction?
* [ ] use striped version (print, assert, dontTouch) for size statistics
* [ ] unified small
* [ ] performance with different queues
* [ ] slice issue priority
* [ ] cas queue sizes
* [ ] todo: benchmark dual core memory access time
* [ ] check frontend cycles stuff
* [ ] ibda for branches
* [ ] investigate freelist size
* [ ] linux perf
* vacants for slice?
* rob priority slice 
* test ino boom in block mode?
* stall on use in order
* rdt size
* free list size
* where is issue for slice
* f7 vs f8 mux
* sram queue

* binary matrix spike

* number of read & write ports
* cost of using pc
* no valid for probabilistic
* stuff used for hash
* complications of synchronous ist/rdt


Nope:
* [ ] reduce fetch queue? Use rocket frontend?
* [ ] fence not shown to complete in pipeview
* [ ] filter fences and exceptions in iq?
* [ ] make "dual channel" 1.75GB option - hack into CanHaveMasterAXI4MemPort
    * probably 1.5GB due to interleaving
* [ ] handle stalls ist mem
* [ ] get things top work on pynq?
    * probably can wait until others want to benchmark
* [ ] segmentation fault on hmmer/h264ref - in qemu
    * seems to work on the fpga
* [ ] how to get a score for SPEC?
* [ ] do we want to keep the error device?
* [ ] run fio 
* [ ] RdtBasic store fix
* [ ] performance counter assertion
* [ ] support for local fpgas on firesim roadmap
* [ ] fased dram model: https://people.eecs.berkeley.edu/~biancolin/papers/fased-fpga19.pdf
* [ ] firesim for zc706?
* [ ] medium & large died during astar
* [ ] CSR marchid and mimpid?
* [ ] branch always taken
* [ ] BIM
* [ ] proxy kernel virtual memory