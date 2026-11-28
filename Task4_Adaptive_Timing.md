# Task 4 – Traffic-Adaptive Timing

The controller computes a sampled green target from traffic density and passes it to the unchanged generic timer. The density is sampled for a phase target; changes during an active green do not modify the current timer target.

The included starter implementation uses a one-bit low/high density input as a minimal example. The assignment requires a three-bit density input with all eight values tested. Before final submission:
1. Change `traffic_density` to `[2:0]`.
2. Define a parameterized extension mapping for levels 0–7.
3. Clamp the result between `MIN_GREEN_TIME` and `MAX_GREEN_TIME`.
4. Add a self-checking sweep over all eight levels.
5. Repeat green-wave checks under at least five density combinations.

`generic_timer.v` is not modified for adaptive timing.
