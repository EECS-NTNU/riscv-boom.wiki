#CASINO
* in order is dual issue stall on use
* out of order uses non-compacting IQ with age matrix
* https://www.ando.nuee.nagoya-u.ac.jp/~ando/pub/micro2018-ando.pdf - branch dnb
* Wakeup in IQ faster than busytable for boom?
* waiting for FUs at S-IQ head faster
* small scb result buffer is CAM?
* change lsc casino and ino to stall on use?
#scoreboarding in computer architecture - a quantitaive approach C-65

#branch_slice
* very similar to ibda
* branch priority ooo using ibda
* different iq types
* unified vs distributed IQ

#ibda
* rdt on commit
    * cheaper rdt, more expensive ist
* wrong ist after context switches
    * register restoration after context switch?
* wrong ist due to speculation

#general:
* Ino still benefits from register renaming for waw?
* DNB long latency float disadvantage

# DNB
* split iq
* OoO unified

#vivado
* flatten hierarchy = none

* retiming?
set_property STEPS.SYNTH_DESIGN.ARGS.RETIMING true [get_runs synth_1]

* ist store only tag
* lsc stall on use
* write memory stuff

* 

Standardise:
* adapting figures
* citation placement
* standardise capitalization/abreviations
* emphasis
* usage of we vs passive voice  

#LSC issue 2 or 4

