# Design Assumptions

1. The design uses one rising-edge clock domain.
2. Reset is synchronous and active-high.
3. Timing parameters are measured in clock cycles.
4. Emergency override is synchronous to `clk`; the controller responds on the next active clock edge after sampling it.
5. The starter density input is one bit (low/high); full assignment compliance requires expanding it to three bits.
6. The green-wave implementation currently guarantees the initial A-to-B start offset only; repeated-cycle phase locking is a remaining implementation item.
7. The included testbenches are smoke tests and do not establish complete Task 5 coverage.
8. This is an educational RTL model, not a certified road-traffic safety controller.
