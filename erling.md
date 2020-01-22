## Todo
[x] Slice Queue \
[x] Store-splitting \
[x] Hazards? \
[x] Git strategy \
[ ] AMO research \
    [x] RISC-V ISA \
    [ ] BOOM AMO exeuction \
[ ] Branch Prediction
[ ] LSU re-design \
[ ] Spectre research \


## Benchmarking the LSC with various parameters:

### Params
- The various sizes of the GShare and the Tage will affect the performance
- A/B-Q

### What should we compare it with?
- LargeBoomConfig?
    - Maybe talk more about 2-wide or 4-wide
    




## Branch Prediction
- SmallBoomConfig has really poor branch prediction
- NLP-predictor is basically a BTB with 2-bit counter for conditional branches. 
- jmps and returns are treated separately
- Could using the Rocket front end be worth it?

Test:
SmallBoomConfig
MediumBoomConfig
LargeBoomConfig

on loop.x and Dhrystone
Also try removing Backing predictor. I.e. only simple NLP

Note:
SmallBoomConfig and SliceBoomConfig perform equally bad on ibda.riscv,
LargeBoomConfig seems to avoid most of the branch misses

Differences betwwen Large and Small in terms of BP:
large:
btb = BoomBTBParameters(btbsa=true, densebtb=false, nSets=512, nWays=4, nRAS=16, tagSz=20),
gshare = Some(GShareParameters(historyLength=23, numSets=4096)),

Small:
btb = BoomBTBParameters(btbsa=true, densebtb=false, nSets=64, nWays=2,
                              nRAS=8, tagSz=20, bypassCalls=false, rasCheckForEmpty=false),
gshare = Some(GShareParameters(historyLength=11, numSets=2048)),

When it comes to running your example. ibda.S
SmallBoomConfig Branch Predictor really sucks, as you know
SmallBoomConfig WITH BP from LargeBoomConfig predicts correctly
SmallBoomConfig with ONLY NLP predicts correctly
However when it comes to dhrystone.riscv
LargeBoomConfig= 4781 Dhrystone/sec
SmallBoomConfig= 1922
SmallBoomConfig WITH Large BP = 2288
SmallBoomConfig NLP = 1428

## Load Store Unit

### Out-of-order LSU:
- Stores and Loads are allocated to the LSU in-order
- Load addresses arrive random out-of-order
- Store address + Store Data arrive not necessarily at the same time
- Loads MUST search the LAQ to check if there are other older loads and in that case cancel.
- Stores are ONLY fired in-order, wait for signal from the ROB
- fences and so on has implications that loads only fire in-order

### LSC LSU
- Stores and Loads could be allocated at rename (in-order)
- LDA and STA always arrive IN-ORDER wrt each other 
- STD possibly arrives out-of-order wrt to LDA and STA.
    - STD in-order wrt itself
    - = No need of allocation at rename stage?
    
### BOOM LSU
- LAQ
    - addr
    - addr_is_virtual
    - addr_is_uncacheable (wait until head of ROB, hm?)
    - executed (sent to mem)
    - executed_ignore (ignore next resp from mem, why?)
    - succeeded (load sent data back to core)
    - order_fail
    - observed
    - st_dep_mask (store dependency mask. Older stores than us)
    - youngest_stq_idx (the store we received store-load forward from)
- STQ
    - addr
    - addr_is_virtual
    - data
    - committed
    - succeeded

- IO
    - ptw page-table-walker
    - LSUCoreIO
        - exe (req from MemAddrCalc, memWidth=
        - dis_uops (from dispatch stage, in-order)
        - fp_stdata which is ExeUnitResp


## Spectre
Q: Is LSC suceptible to Spectre-like attacks?
1. Speculatively load secret into RF
    - Branch Prediction priming
        - We need to prime the Branch Predictor to miss a bounds check
        - Then we need load executed out-of-order
        - Then we need side-channel forming to also be out-of-order

## AMOs
- Comes with the "A" standard extension for RISC-V ISA
- Atomic read-modify-write memory for sync between RISC-V harts running in same mem space
- Load-Reserve, Store/Conditional, atomic fetch-and-op memory insts.
- RISC-V ISA has a relaxed memory model. FENCE impose ordering constraints
- each AMO has 2 bits aq and rl to specify additional mem ordering constraints as viewed by other harts. 
- aq: aquire access. no following mem op on this hart can be observed to take place BEFORE the aq
- rl: release access. the rl cant be observed to take place BEFORE any earlier ops on this hart.
- aq + rl = sequentially consistent op

### LR/SC
LR rs1(addr) rd(dest)
SC rs1(addr) rs2(src) rd(dest)
LR: 
- loads word from rs1 and puts sign-extended value in rd.
- registers a _reservation-set_ i.e. a set of bytes that contains the bytes in the addressed words- 

SC:
- Writes rs2 to rs1.
- Succeeds only if reservation is still valid and reservation set contains the bytes being written. I.e. its unchanged?
- Writes non-zero value to rd in case of failure

LR/SC can implement compare-and-swap. 
An harts reservation is invalidated when LR or SC is executed, meaning it can only hold one reservation at the time.

### AMOs
- Encoded m R format
- Atomically load a data from addr=rs1, place value in rs, apply binary operator to loaded value + rs2 then store result back in rs1.


## Hazards
core.scala:553
For each decode-width (usually 2):
    - ren2_validoutput AND
        - !rob_ready
        - rename_stalls(w)
        - LDQ_full(w) og dis_uses_ldq
        - STQ_full(w) og dis_uses_stq
        - !dispathcer ready
        - wait for empty pipeline
        - wait for rocc
        - dis_prior_slot_unique (csr, amo etc)
        - dis_rocc_alloc_stall(w)
        - flush_ifu
        
ren2_valid. ren_stalls. dispatch.ready. flush: Unavoidable \
rob_ready + ldq_full + stq_full = Should affect the dequeue of A/B Q. NOT accepting from rename
empty, rocc, prior_unique. rocc_alloc = Think they need to stay here because they need to be in the in-order part
of the pipeline

Actually, no. ROB, LDQ, STQ etc should be added in-order, right? That should be in parallell with queueing in the Dispatcher


## Store splitting
- uopSTD goes on the A-q. Basically is just waiting for rs2
- uopSTA goes on the B-q. This is waiting for rs1 and then do rs1+imm
- MEM unit does uopSTA and uopSTD in same cycle together. Could make sense to still keep it like that.
- Basically: uopSTA and uopSTD must have some sort of dependency on each other, and when they are both ready
fire them off to the MEM unit
- So A-Q and B-Q are both connected to the MEM. But A-Q is

This breaks the design which is based off having each IQ to its own EU.

### Alt 1 Shared MEM
- Rewrite Issue logic such that 2 IQ can issue to same FU (namely the MEM)

### Alt 2 LSU-Req-Module
- Send Addr Calc to MEM
- Send Data to Req-Module (for a CC delay (if the addr calc always takes 1 CC))
- Combine the 2 and send to LSU

We make a LsuReqUnit that combines store addresses and load addresses to a mem request.
It stores the STD for 1 CC while the address is calculated in the MEM

1. Make the dependency between the 2 Qs
    - Add a signal store_ready for both queues 
    - Both Queues only let a uopSTA or uopSTD issue when the other also has it?
    - Need to mess with the Issue Unit so that it routes out the store_ready signal from the first issue slot or something
    - This is a bit to hardcoded. Can it be made more general? 
    
2. Make sure that uopSTA only uses rs1 and uopSTD uses rs2    
3. Make a Dummy FU for the StoreDataBypass
4. Make a LsuReqUnit
    * in: STD, STA, LDA
    * out: lsu request
    * delays STD one CC




## Update of Issue and Execute
Currently: require IQ_INT = 1 and IQ_MEM = 1
Proposal: Removing IQ_MEM altogether and just have IQ_INTs as many as you wish
Do we want our own Issue Unit? With our own Issue Queues? 

POssible solution: 
- Remove IQ_MEM 


## Slice Queue
- Uses DecoupledIO and ValidIO
- Does not store valid bit for each element. This saves a bit but adds some overhead in complexity
- Some complexity from arbitrary enqueue width
- Comlpexity from branch resolve and etc

## Notes copied from Drive
issue-units.scala
- A wrapper around INT and MEM issue units. Issue-unit.mem_iq and issue-unit.int_iq are member functions to get the individual queues. FP IQ seems to be a different sort
- The issue queues are instantiated inside here. Default is IssueUnitCollapsing (age-ordered). Only difference between INT and MEM is IssueParams.iq_type which is passed to the constructor.

issue-unit-scala
Defines: IssueParams, 
IssueUnitConstants: s_valid_1 = valid uop. S_valid_2 = store-like uop that can be broken into 2 uops.
- IqWakeup is signalled when an uops is issued. It contains the pdst so that other instructions can be issued that depend on it. The pdst is poisoned if the uop was speculatively issued (from e.g. a load that hasnt hit in L1 yet)
Defines the abstract class IssueUnit with IssueUnitIO
Interface: 
- dis_uops: dispatched uops, readyValid iface to rename/decode stage
- iss_valids iss_uops the port to the functional units. Issue port
- wakeup_ports wakeup ports ValidIO with IqWakeup from FU
- spec_ld_wakeup: speculative wakeup from LSU when a load is fired to L1.
- fu_types: input telling issue unit what functional unit each execution pipline has (1 execution pipline per issue-width of each issue unit.
- brinfo: branch resolution port
- flush_pipeline: from ROB
- ld_miss: from L1, use together with spec_ld_wakeup to deduct when we have mis-speculation of wakeup and issue.

AMO
Atomic Memory Operations
Read-modify-write
Fence is AMO. Fence_i is not AMO
SC_W and SC_D are also AMO
Dispatch
- At decode we assign a IQ_type to each instr
- Dispatcher uses this to choose it IQ-
Take dispatched uops from Decode
P1_poisoned = p2_poisoned = false
Iw_state = s_valid_1
If INT or MEM and we have uopSTA && RT_FIX (INT?) OR uopAMO_AG (what is AMO address generation?) 
Then iw_state = s_valid_2. Address generation state. 
Note from Decode: Store = uopSTA, uopSTD comes later. Prob in the Issue Unit.

- Loads, Stores, SFENCE_VMA, AMO, and LR, SC all go in the MEM queue.
- stores (and AMOs) are "broken down" into 2 uops, but stored within a single issue-slot.
Issue-slot.scala these are the individual issue-slots that together compose the Issue Queue. Here you will find the details of how stores and AMOs (s_valid_2) change. It seems as if:
Prs1 = to-do-with StoreAddress
Prs2 = todo with store Data

Stores
Addr = rs1 + imm
Data = rs2

Execution units
- All uops from IQ_MEM are passed to the MemAddrCalc FU.
- The IQ_INT has, a configurable, number of ALU, DIV, MUL FP_TO_INT etc.
- The arbitrer uses the IQ_type for the selection. It is likely that we need to implement our own IQ_types (A and B)
- all mem_units are directly interfaced to the LSU

LSU
LSU su

Forwarding
- We have wakup for IQ and REN? Why wakeup to Rename Stage?
- Wakeup from ll_wbarb (writeback arbitrr
- Wakeup from D$ (mem_resp)
- Loop through ALL EU check wether writesIrf is true. 
- Fast wakeup: just_issued uops with known latencies. I.e. before they are executed
- Slow wakeup: just executed uops. I.e. from write port of RF.
- Then checks wether EU is bypassale and alwaysBypassable (what does this even mean?)
- Then load-hit speculative wakeup through a special port. (poison wakeup)
- Stop wakeup for bypassable children of spec-loads trying to issue during a ldMiss

Issue to EXE core.scala 724
- Loop through all EU( 1 EU can contain several FUs)
- Fix some cornercase of divides issuing back-to-back
- Then it maps all mem_units to a IQ_MEM
- Else maps IQ_INT to th non hasMem EU.

I.e. Each Issue Queue is mapped to a single Execution Unit.
A EX with Mem can only be mapped to a IQ_MEM (and nothing else)
A EX without Mem can only be mapped to a IQ_INT (and not to a mem)

Our challenge: Remove concept of IQ_MEM and IQ_INT
We need 2 (or more) IQs with an arbitrary combination of FUs across MEM and INT. Is there any reason why we don’t combine the 2 FUs?


Line 759
- require # IQT_MEM == 1
- require IQ_MEM.issue_width <= 2
Apparantly this is for load-hit speculation. Why so?
We migth have to disable load-hit speculation

The entire pipeline is stalled for CSR instructions so that they are not speculated.

Each IQ is statically attached to RF ports and the EX is statically attached to the output.

Q: It seems as if each EX only has a single req port, but each IQ seems to have potentially multiple issue ports. How can that be?

CLARIFICATION:
Each EU has 1 req port
Each issue port is connected to 1 Eu
1 IQ can map to several EUs


