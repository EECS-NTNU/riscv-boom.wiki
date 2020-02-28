# https://github.com/ssvb/tinymembench
mem_test to verify all memory is actually addressable and writable
mem_sys to measure random access latency

# 1GB RAM MIG
```
tinymembench v0.4.9 (simple benchmark for memory throughput and latency)

==========================================================================
== Memory bandwidth tests                                               ==
==                                                                      ==
== Note 1: 1MB = 1000000 bytes                                          ==
== Note 2: Results for 'copy' tests show how many bytes can be          ==
==         copied per second (adding together read and writen           ==
==         bytes would have provided twice higher numbers)              ==
== Note 3: 2-pass copy means that we are using a small temporary buffer ==
==         to first fetch data into it, and only then write it to the   ==
==         destination (source -> L1 cache, L1 cache -> destination)    ==
== Note 4: If sample standard deviation exceeds 0.1%, it is shown in    ==
==         brackets                                                     ==
==========================================================================

 C copy backwards                                     :     44.9 MB/s
 C copy backwards (32 byte blocks)                    :     44.1 MB/s
 C copy backwards (64 byte blocks)                    :     44.1 MB/s
 C copy                                               :     44.9 MB/s
 C copy prefetched (32 bytes step)                    :     44.0 MB/s
 C copy prefetched (64 bytes step)                    :     44.0 MB/s
 C 2-pass copy                                        :     29.5 MB/s
 C 2-pass copy prefetched (32 bytes step)             :     29.6 MB/s
 C 2-pass copy prefetched (64 bytes step)             :     29.6 MB/s
 C fill                                               :     90.7 MB/s
 C fill (shuffle within 16 byte blocks)               :     90.7 MB/s
 C fill (shuffle within 32 byte blocks)               :     90.7 MB/s
 C fill (shuffle within 64 byte blocks)               :     89.8 MB/s (0.1%)
 ---
 standard memcpy                                      :     41.6 MB/s
 standard memset                                      :     90.1 MB/s

==========================================================================
== Memory latency test                                                  ==
==                                                                      ==
== Average time is measured for random memory accesses in the buffers   ==
== of different sizes. The larger is the buffer, the more significant   ==
== are relative contributions of TLB, L1/L2 cache misses and SDRAM      ==
== accesses. For extremely large buffer sizes we are expecting to see   ==
== page table walk with several requests to SDRAM for almost every      ==
== memory access (though 64MiB is not nearly large enough to experience ==
== this effect to its fullest).                                         ==
==                                                                      ==
== Note 1: All the numbers are representing extra time, which needs to  ==
==         be added to L1 cache latency. The cycle timings for L1 cache ==
==         latency can be usually found in the processor documentation. ==
== Note 2: Dual random read means that we are simultaneously performing ==
==         two independent memory accesses at a time. In the case if    ==
==         the memory subsystem can't handle multiple outstanding       ==
==         requests, dual random read has the same timings as two       ==
==         single reads performed one after another.                    ==
==========================================================================

block size : single random read / dual random read
      1024 :    0.0 ns          /     0.0 ns 
      2048 :    0.0 ns          /     0.0 ns 
      4096 :    0.0 ns          /     0.0 ns 
      8192 :    0.0 ns          /     0.0 ns 
     16384 :    0.0 ns          /     0.0 ns 
     32768 :  375.1 ns          /   578.3 ns 
     65536 :  565.7 ns          /   781.4 ns 
    131072 :  654.6 ns          /   855.8 ns 
    262144 :  697.2 ns          /   885.2 ns 
    524288 :  718.0 ns          /   898.4 ns 
   1048576 :  728.2 ns          /   905.0 ns 
   2097152 :  733.2 ns          /   908.5 ns 
   4194304 :  955.5 ns          /  1432.9 ns 
   8388608 : 1119.5 ns          /  1816.1 ns 
  16777216 : 1306.0 ns          /  2202.2 ns 
  33554432 : 1418.9 ns          /  2439.7 ns 
  67108864 : 1493.8 ns          /  2592.4 ns 
```
mem_sys:
```
csr_time 14
size: 64, time: 22
size: 64, time: 8 adj
size: 128, time: 21
size: 128, time: 7 adj
size: 256, time: 21
size: 256, time: 7 adj
size: 512, time: 21
size: 512, time: 7 adj
size: 1024, time: 22
size: 1024, time: 8 adj
size: 2048, time: 23
size: 2048, time: 9 adj
size: 4096, time: 43
size: 4096, time: 29 adj
size: 8192, time: 54
size: 8192, time: 40 adj
size: 16384, time: 60
size: 16384, time: 46 adj
size: 32768, time: 63
size: 32768, time: 49 adj
size: 65536, time: 64
size: 65536, time: 50 adj
size: 131072, time: 65
size: 131072, time: 51 adj
size: 262144, time: 65
size: 262144, time: 51 adj
size: 524288, time: 66
size: 524288, time: 52 adj
size: 1048576, time: 66
size: 1048576, time: 52 adj
size: 2097152, time: 66
size: 2097152, time: 52 adj
size: 4194304, time: 66
size: 4194304, time: 52 adj
```
# 768MB RAM ARM 

