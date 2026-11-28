# Task 3 – System Integration

`amtgc_top.v` instantiates two copies of `junction_controller`, one shared `ped_arbiter`, and a top-level green-wave delay counter. Junction A and B use named port connections.

The arbiter only receives pending request bits and returns grants. It does not inspect internal FSM state. The emergency input is distributed to both controllers.

The current green-wave logic synchronizes Junction B's initial NS-green start to Junction A. The current implementation does not re-arm on every A cycle; therefore repeated-cycle offset maintenance is not yet verified. Add repeated-cycle synchronization and a self-checking timestamp scoreboard before declaring Task 3 complete.

Compile:
```sh
iverilog -g2012 -o integration rtl/*.v tb/tb_amtgc_top.v
vvp integration
```
