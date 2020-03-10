//set O3PIPEVIEW_PRINTF=true

make -j6 run-binary-debug BINARY=test.elf CONFIG=SliceBoomConfig
python2 pipeview-helper.py -f test.example.TestHarness.SliceBoomConfig.out > clean_trace.out
python2 o3-pipeview.py --color -o pipeview.out clean_trace.out
less -r pipeview.out

python2 pipeview-helper.py -f rv64uf-p-move.example.TestHarness.SliceBoomConfig.out > clean_trace.out && python2 o3-pipeview.py --color -o pipeview.out clean_trace.out && less -r pipeview.out
// use less to get colored output 
//search in less by using / followed by pattern
//G is end g is start

* stores are currently shown only in the a queue