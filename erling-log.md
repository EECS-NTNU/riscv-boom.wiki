## Feb 10
- Working on Verifying tool
- Move-rdt passes all tests
- Should look at pipeviewer to verify that what we expect really is happening
- Working on RDT->IST FIFO

## Feb 11
- Running Spectre mitigation on LSC-move-rdt. And we  are not vulnerable. So,
  something is not working
- Waveforms reveal that the whole IST/RDT was optimized away. WHy? I have moved
  IST+RDT and introduced the tags
- Moving back to LSC-hotfix it works. At least with tag=full_pc. Now testing
  uag=inst+lob. Might be a bug in three
- The bug is related to tag calculation I think. Added i

I observe that the tag is created
by doing printfs and etc.

Add a single printf into RDT and see what happens.
.

Add a single printf into RDT and see what happens.

Update:
IST and RDT are no longer optimized away. But we dont pass the spectre-attacks
anymore.
FULL_PC does pass it.


Status: Tag is fixed. Added Issue to GH because IST doesnt use all entries with
other tags. 
Move-rdt also works now. But we have the same Tag issue
Rust verifier: Copy string from path to results proves difficult. 

So: 
- Fix the RDT->IST FIFO implementation
- Fix IST tag hashing. Should be unified function
I have compiled move-rdt-debug with full_pc so test it for spectre_vulner.
Then PR and merge. But with warning against using other tags than FULL_PC

## Feb 12
I am still working on RDT move. Something is not working as it is not
Spectre Vulnerable anymore

- MAde sure that we didnt update the rdt_pc when there was a stall
- use dec_fire instead of dis_fire because thats more right
i

So the problem is:
1236 is load
1232 is addi goes in IST
122e is aupic doesnt go there. Why find out!!

Poblem: 122E and 1232 is accessing RDT together. We must do a forward of the
results from 122E to 1232. 
What is strang
1232 does update and rdt marks 1232 for IST? That doesnt make any sense?

OK. It works now

## Feb 14
- Tag: Everything works. Move RDT is merged into LSC-dev
- Trying to make INST_LOB SPectre Vulnerable. It may seem as if the normal
  encoding only uses a subset of IST indices and therefore doesnt work well.
Seems as if 0-1F, 3F-5F is never used. Look at entropy in the bits

Verifier:
Next step: Introduce concurrency! But How? Maybe move the results stuff till
the end of asm and bmark calc?

# 17 feb
- Start with making RDT Tag Spectre Vulnerable. Change the 2 upper bits to
  something else since they always were 1.
- Then check the in_ist stuff

OK: We are happy with RDT TAG. Problem is: we get collisions. And with only
6 bits we dont have alot to go on. Basically 4 bits also since we have RVC

Move on to RDT in_ist bit:
- Start by making an abstract RDT and IST
- Verifier: Use AtomicBool and Mutex for the ridiculous Multithreading

## Freeway:
- Add a single bit to RDT to track if the instruction is a dependent one.
- Slice == Dependent if it depends on the load instruction of an older slice.
  - First instr in dSlice: Receives at least 1 of its operands from a loa
 

## DnB
- Don't place instructions in the IQ unless they benefit from expensive wake-up
  and select logic
- Recent work use smaller/narrower IQs w/o hurting performance.
- Filtering instructions that can be executed earlier [18]
- Parking instructions that will not be ready for a while.[3]
- Bypassing instructions that doesnt benefit from OOO scheduling [19]
- Classify instructions based on criticality and readiness

### Ready Instructions
- Put R@D into its own FIFO

### Critical instructions
- LTP: Delay IQ allocation of non-critical instructions by "parking" them in
  a cheaper in-order FIFO.
- NCI => Put in FIFO. When they are close to HoROB. Check map-table if ready.
  If read => ready-q? or schedule right away. 
  if !ready => put in IQ
  -> First iteration. Just put in IQ.
- How to quantify "approaching head of rob?" All instr store its ROB_IDX so
  just compare with rob_head then?

- Critical and Read CaR => Goes right to ready FIFO and schedule
- CaNR => Only they are actually admitted to the IQ

#### First thoughts. 
- DLQ is the odd one out. With execute OR enqueue to IQ. 
- We should prob. rewrite Issue Unit stage. 


## Feb 19
- Reg->SyncReadMem: RDT mark is optimized away.
- IST:
For each decode:
- Read BOTH ways for the index.

STATUS: Rdt-in-ist compiled with DontTouch around the new wires.
Run Spectre and check for 1262. It has 2 dependencies but only marks the second
125e and not the first 1258. Check that full and idx behaves as expected.

## Feb 24:
- Try to remove WireInit false on used and full. Maybe that was a mistake from
  me.
- Without the WireInit I get FIRRTL errors on uninitialized wires. 
- Start branch for Perf Counters for A/B-Q

## Feb 25
- RDT with SyncReadMem is working. Be very careful how you deal with the
  memories. You should assign some wires to READ EVERY CYCLE and then MUX out
the result with bypass stuff.
- Currently working on the IST. Problems so far. Really long compile times are
  inhibiting this alot.
- 

OK What do we have:
IST:
Takes output of decoder and updates the in_ist part of the instruction
- The same output is passed into the rename io
- dis_uops is the output of the rename 1 CC later.
- dis_uops is also passed into RDT-


## Feb 26 
- Finally got the SyncReadMem to work. Thank God for that.
- Moving on to Perf Counters example. Just wanna demonstrate that it works.
- We have some differences
A-Q=86992
B-Q=49289
Microseconds for one run through Dhrystone: 676
Dhrystones per Second:                      1477
mcycle = 338580
minstret = 19600

I mean, there are things happening between I setup mine and read mine so I am
not surprised that there are differences. But they are quite major?
AQ+BQ = ~136k
minstret = ~196k
4:31
60k instructions hmm


## Feb 27
- Yesterday SyncReadMem was working.
- Continue on that?
- Fix the Performance counter proble


## March 1
- Start DnB research

