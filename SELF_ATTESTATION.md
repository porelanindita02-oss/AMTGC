# Self-Attestation Checklist

Mark each item only after personally confirming it.

- [ ] All RTL files compile without errors in the selected simulator.
- [ ] Timer target-zero behavior verified.
- [ ] Timer reset-during-count verified.
- [ ] Junction phase sequence verified.
- [ ] Non-zero all-red intervals verified.
- [ ] Pedestrian requests are latched and served once.
- [ ] Round-robin fairness verified over more than 100 completed grants.
- [ ] Emergency override verified during every traffic phase.
- [ ] Emergency release returns to a defined safe phase.
- [ ] Green-wave offset measured in simulation for repeated cycles.
- [ ] Three-bit traffic density values 0–7 swept.
- [ ] Minimum and maximum green limits verified.
- [ ] At least five density combinations used for green-wave regression.
- [ ] Randomized regression executed with documented seed and cycle count.
- [ ] Actual logs and waveform screenshots saved under `sim/`.
- [ ] README commands reproduced from a clean checkout.
- [ ] Final RTL matches the verified revision.
- [ ] Public GitHub link tested in a logged-out/private browser.
- [ ] Demonstration video completed.
