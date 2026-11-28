# Task 2 – Parameterized RTL Module Design

## Reusable timer
`generic_timer.v` counts clock cycles from a start pulse to `count_target`. `done` is a one-cycle pulse. A target of zero generates an immediate done pulse. Reset clears count, busy, and done.

## Junction controller
`junction_controller.v` implements a Moore-style FSM with NS green, NS yellow, all-red, EW green, EW yellow, pedestrian, and wait-for-sync states. The same module is parameterized for both junctions.

## Parameters
`GREEN_TIME`, `YELLOW_TIME`, `RED_TIME`, `PED_TIME`, `MIN_GREEN_TIME`, `MAX_GREEN_TIME`, and `GREEN_EXTENSION` configure phase durations. The example traffic-density port is one bit in this initial implementation (low/high), not the requested 3-bit density sweep. Expand it to `[2:0]` and implement all eight levels before claiming full Task 4 compliance.

## Testbenches
- `tb_generic_timer.v`: timer smoke test for target values 3, 5, and 0.
- `tb_junction_controller.v`: basic controller sequence exercise.

## Compile examples
Icarus Verilog:
```sh
iverilog -g2012 -o timer_test rtl/generic_timer.v tb/tb_generic_timer.v
vvp timer_test
iverilog -g2012 -o junction_test rtl/generic_timer.v rtl/junction_controller.v tb/tb_junction_controller.v
vvp junction_test
```
