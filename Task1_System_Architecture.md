# Task 1 – System Architecture Planning

## Project
Adaptive Multi-Junction Traffic Grid Controller (AMTGC).

## Objective
Coordinate two four-way junction controllers (A and B), provide a shared fair pedestrian arbiter, coordinate the initial North-South green start using a bounded green-wave delay, and provide a system emergency input.

## Clock and reset
The architecture uses one rising-edge clock domain. Reset is synchronous and active-high. All state registers and timer state are reset on the same clock edge, avoiding asynchronous release and simplifying simulation and timing analysis.

## Modules
- `amtgc_top`: top-level integration and shared wiring.
- `junction_controller`: reusable Moore-style phase controller for one junction.
- `generic_timer`: reusable phase-duration timer.
- `ped_arbiter`: round-robin request/grant arbiter.
- Green-wave delay logic: top-level counter that delays Junction B's initial NS start after Junction A's NS-start pulse.
- Emergency override: top-level input distributed to both controllers.

## Safety policy
Emergency override has priority over normal state transitions. Both controllers select an all-red state on the next active clock edge. With synchronous override sampling, the documented response bound is one clock edge after the input is sampled. Emergency remains active until the input is deasserted; after release, controllers restart from a safe state.

## Pedestrian fairness
The arbiter holds one grant until the granted pedestrian phase completes. When both requests are pending, it chooses the requester that was not most recently served. This prevents permanent fixed priority. A pending request is held by the junction controller until granted.

## Green-wave policy
The top-level delay counter starts on Junction A's NS-start pulse and issues Junction B's synchronization pulse after `GREEN_WAVE_DELAY` clock cycles. This implementation establishes the initial offset. A repeated-cycle phase-locking extension is required if the chosen junction phase periods differ or if long-term offset maintenance is required.

## Interfaces
See RTL module declarations for exact port names and widths. All modules share `clk` and synchronous active-high `reset`.

## Verification plan
1. Reset initializes all outputs safely.
2. Junction A starts in NS green.
3. Junction B waits for synchronization.
4. Junction B NS green follows A by configured delay.
5. NS green ends in NS yellow.
6. NS yellow is followed by all-red.
7. EW green follows a non-zero all-red interval.
8. EW green ends in EW yellow.
9. EW yellow is followed by all-red.
10. Pedestrian request is latched while another phase is active.
11. A pedestrian request is served only when a grant is present.
12. Simultaneous requests are granted one at a time.
13. Repeated simultaneous requests alternate service.
14. Emergency during NS green forces all-red.
15. Emergency during EW green forces all-red.
16. Emergency during pedestrian service forces all-red.
17. Reset during active timing clears timer and FSM.
18. Timer target zero produces a defined immediate done pulse.
19. Timer reset while busy clears busy and count.
20. Traffic density low/high changes sampled green duration within configured limits.

## Important implementation limitation
This repository is a working RTL starting point, not a substitute for running and reviewing the required verification. The integration testbench is a smoke test and does not yet prove every item above. Full self-checking coverage and repeated-cycle green-wave verification must be completed before final submission.
