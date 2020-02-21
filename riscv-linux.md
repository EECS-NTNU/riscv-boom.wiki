conda install --file python-requirements.txt
cd ~/git/FireMarshal
source ~/git/chipyard/env.sh
./marshal -v  build br-base.json
# with no disk for spike
./marshal -v -d build br-base.json
./marshal -d launch -s workloads/br-base.json
# user: root password: firesim
# shutdown: poweroff
scp images/br-base-bin-nodisk  root@192.168.1.5:~/

cd /riscv-spec-test
./run.sh

./marshal -v  build spec2006.json
# spike dts: spike --dump-dts /home/david/git/FireMarshal/images/br-base-bin-nodisk
```
/dts-v1/;

/ {
  #address-cells = <2>;
  #size-cells = <2>;
  compatible = "ucbbar,spike-bare-dev";
  model = "ucbbar,spike-bare";
  cpus {
    #address-cells = <1>;
    #size-cells = <0>;
    timebase-frequency = <10000000>;
    CPU0: cpu@0 {
      device_type = "cpu";
      reg = <0>;
      status = "okay";
      compatible = "riscv";
      riscv,isa = "rv64imafdc";
      mmu-type = "riscv,sv48";
      clock-frequency = <1000000000>;
      CPU0_intc: interrupt-controller {
        #interrupt-cells = <1>;
        interrupt-controller;
        compatible = "riscv,cpu-intc";
      };
    };
  };
  memory@80000000 {
    device_type = "memory";
    reg = <0x0 0x80000000 0x0 0x80000000>;
  };
  soc {
    #address-cells = <2>;
    #size-cells = <2>;
    compatible = "ucbbar,spike-bare-soc", "simple-bus";
    ranges;
    clint@2000000 {
      compatible = "riscv,clint0";
      interrupts-extended = <&CPU0_intc 3 &CPU0_intc 7 >;
      reg = <0x0 0x2000000 0x0 0xc0000>;
    };
  };
  htif {
    compatible = "ucb,htif0";
  };
};
```

boom dts

```
 {
  #address-cells = <0x00000001>;
  #size-cells = <0x00000001>;
  compatible = "freechips,rocketchip-unknown-dev";
  model = "freechips,rocketchip-unknown";
  cpus {
    #address-cells = <0x00000001>;
    #size-cells = <0x00000000>;
    cpu@0 {
      clock-frequency = <0x00000000>;
      compatible = "ucb-bar,boom0", "riscv";
      d-cache-block-size = <0x00000040>;
      d-cache-sets = <0x00000040>;
      d-cache-size = <0x00004000>;
      d-tlb-sets = <0x00000001>;
      d-tlb-size = <0x00000008>;
      device_type = "cpu";
      hardware-exec-breakpoint-count = <0x00000000>;
      i-cache-block-size = <0x00000040>;
      i-cache-sets = <0x00000040>;
      i-cache-size = <0x00004000>;
      i-tlb-sets = <0x00000001>;
      i-tlb-size = <0x00000020>;
      mmu-type = "riscv,sv39";
      next-level-cache = <0x00000001>;
      reg = <0x00000000>;
      riscv,isa = "rv64imafdc";
      riscv,pmpregions = <0x00000008>;
      status = "okay";
      timebase-frequency = <0x000f4240>;
      tlb-split;
      interrupt-controller {
        #interrupt-cells = <0x00000001>;
        compatible = "riscv,cpu-intc";
        interrupt-controller;
        phandle = <0x00000003>;
      }
    }
  }
  memory@80000000 {
    device_type = "memory";
    reg = <0x80000000 0x30000000>;
    phandle = <0x00000001>;
  }
  soc {
    #address-cells = <0x00000001>;
    #size-cells = <0x00000001>;
    compatible = "freechips,rocketchip-unknown-soc", "simple-bus";
    ranges;
    blkdev-controller@10015000 {
      compatible = "ucbbar,blkdev";
      interrupt-parent = <0x00000002>;
      interrupts = <0x00000003>;
      reg = <0x10015000 0x00001000>;
      reg-names = "control";
    }
    error-device@3000 {
      compatible = "sifive,error0";
      reg = <0x00003000 0x00001000>;
    }
    external-interrupts {
      interrupt-parent = <0x00000002>;
      interrupts = <0x00000001 0x00000002>;
    }
    interrupt-controller@c000000 {
      #interrupt-cells = <0x00000001>;
      compatible = "riscv,plic0";
      interrupt-controller;
      interrupts-extended = <0x00000003 0xffffffff 0x00000003 0x00000009>;
      reg = <0x0c000000 0x04000000>;
      reg-names = "control";
      riscv,max-priority = <0x00000003>;
      riscv,ndev = <0x00000003>;
      phandle = <0x00000002>;
    }
    rom@10000 {
      compatible = "sifive,rom0";
      reg = <0x00010000 0x00010000>;
      reg-names = "mem";
    }
  }
}

```