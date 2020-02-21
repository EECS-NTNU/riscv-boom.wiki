# https://github.com/ssvb/tinymembench
mem_test to verify all memory is actually addressable and writable
mem_sys to measure random access latency

# 1GB RAM SODIM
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

 C copy backwards                                     :    920.4 MB/s
 C copy backwards (32 byte blocks)                    :    905.7 MB/s
 C copy backwards (64 byte blocks)                    :    905.6 MB/s
 C copy                                               :    920.0 MB/s
 C copy prefetched (32 bytes step)                    :    905.0 MB/s
 C copy prefetched (64 bytes step)                    :    905.0 MB/s
 C 2-pass copy                                        :    608.8 MB/s
 C 2-pass copy prefetched (32 bytes step)             :    610.3 MB/s
 C 2-pass copy prefetched (64 bytes step)             :    610.3 MB/s
 C fill                                               :   1656.8 MB/s
 C fill (shuffle within 16 byte blocks)               :   1656.8 MB/s
 C fill (shuffle within 32 byte blocks)               :   1656.7 MB/s
 C fill (shuffle within 64 byte blocks)               :   1654.9 MB/s
 ---
 standard memcpy                                      :    852.1 MB/s
 standard memset                                      :   1657.5 MB/s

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
     32768 :   17.8 ns          /    27.3 ns 
     65536 :   26.8 ns          /    37.1 ns 
    131072 :   31.0 ns          /    40.6 ns 
    262144 :   33.0 ns          /    42.1 ns 
    524288 :   34.0 ns          /    42.7 ns 
   1048576 :   34.5 ns          /    43.0 ns 
   2097152 :   34.7 ns          /    43.2 ns 
   4194304 :   45.2 ns          /    68.4 ns 
   8388608 :   53.0 ns          /    86.6 ns 
  16777216 :   61.9 ns          /   105.0 ns 
  33554432 :   67.2 ns          /   116.3 ns 
  67108864 :   70.8 ns          /   123.6 ns 

csr_time 14
size: 64, time: 22
size: 64, time: 8 adj
size: 128, time: 21
size: 128, time: 7 adj
size: 256, time: 21
size: 256, time: 7 adj
size: 512, time: 21
size: 512, time: 7 adj
size: 1024, time: 21
size: 1024, time: 7 adj
size: 2048, time: 22
size: 2048, time: 8 adj
size: 4096, time: 42
size: 4096, time: 28 adj
size: 8192, time: 53
size: 8192, time: 39 adj
size: 16384, time: 58
size: 16384, time: 44 adj
size: 32768, time: 61
size: 32768, time: 47 adj
size: 65536, time: 62
size: 65536, time: 48 adj
size: 131072, time: 63
size: 131072, time: 49 adj
size: 262144, time: 63
size: 262144, time: 49 adj
size: 524288, time: 64
size: 524288, time: 50 adj
size: 1048576, time: 64
size: 1048576, time: 50 adj
size: 2097152, time: 64
size: 2097152, time: 50 adj
size: 4194304, time: 64
size: 4194304, time: 50 adj

# 768MB RAM ARM 

csr_time 14
size: 64, time: 22
size: 64, time: 8 adj
size: 128, time: 21
size: 128, time: 7 adj
size: 256, time: 21
size: 256, time: 7 adj
size: 512, time: 21
size: 512, time: 7 adj
size: 1024, time: 21
size: 1024, time: 7 adj
size: 2048, time: 22
size: 2048, time: 8 adj
size: 4096, time: 42
size: 4096, time: 28 adj
size: 8192, time: 52
size: 8192, time: 38 adj
size: 16384, time: 57
size: 16384, time: 43 adj
size: 32768, time: 60
size: 32768, time: 46 adj
size: 65536, time: 61
size: 65536, time: 47 adj
size: 131072, time: 62
size: 131072, time: 48 adj
size: 262144, time: 63
size: 262144, time: 49 adj
size: 524288, time: 63
size: 524288, time: 49 adj
size: 1048576, time: 63
size: 1048576, time: 49 adj
size: 2097152, time: 63
size: 2097152, time: 49 adj
size: 4194304, time: 63
size: 4194304, time: 49 adj
