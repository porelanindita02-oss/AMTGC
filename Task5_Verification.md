# Task 5 – Full Verification Plan

The included top-level testbench is a smoke test only. A final verification environment must be self-checking and include:
- Assertions for conflicting greens and all-red intervals.
- Timestamp-based green-wave offset checks.
- Round-robin fairness scoreboard for more than 100 completed pedestrian grants.
- Emergency assertions during every traffic phase.
- Reset during active timing.
- Repeated emergency assertion/deassertion.
- Full three-bit density sweep and maximum/minimum clamp checks.
- At least five traffic-density combinations for green-wave verification.
- A reproducible randomized run with a documented seed and cycle count.

Do not report PASS for any scenario until the testbench has checked the expected behavior automatically and the simulator log has been inspected. Archive actual logs and screenshots under `sim/`.
