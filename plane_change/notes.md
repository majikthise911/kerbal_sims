# plane_change.ks -- HW15 Q1+Q2 reference notes

## What it does

Computes and executes a 5° plane-change maneuver at the ascending node of the
current orbit, using Rodrigues' rotation formula to construct the post-burn
velocity vector. Reports pre-burn / post-burn orbital elements and verifies
that the inclination changed by the target amount with no SMA leak.

## Setup before running

- Launch into Earth orbit (RSS) at roughly GPS altitude (~20,200 km MSL,
  semi-major axis ~26,578 km).
- Aim for low eccentricity (e < 0.01) -- circular makes the analytic check clean.
- Inclination doesn't have to be 0; if it's non-zero, the script finds the
  ascending node by scanning forward in 30-s steps.
- Stage so that `SHIP:AVAILABLETHRUST > 0` before running.

## Expected results

At GPS altitude (V_orbit ≈ 3870 m/s):
- |ΔV| ≈ 337.6 m/s
- Δi = +5.000°
- ΔSMA ≈ 0 (within ~tens of meters, depending on burn-time numerics)
- Δe ≈ 0

The textbook value from HW15 Q1 is 336 m/s. Small discrepancy is from the
exact orbit altitude / V_orbit at which you happen to be flying.

## What to watch for

1. **SMA leak.** If post-burn SMA differs from pre-burn by more than ~5 km,
   the burn-vector projection is wrong. The script uses the velocity-rotation
   method (slide 45-47 of HW15) precisely to avoid the naive-normal trap
   (slide 48).
2. **LAN drift.** Pure plane change at the AN should NOT change LAN (the
   line of nodes is preserved). A LAN shift means the burn happened away
   from the true node.
3. **Throttle cutoff.** The script cuts throttle when `burn_node:DELTAV:MAG <
   0.5`. Long, low-TWR burns can overshoot; reduce that tolerance if your
   craft has high TWR and undershoot if it has very low TWR.

## Mapping to HW15 problem parts

- **Q1** -- the printed `|ΔV| ≈ 337.6 m/s` line answers the magnitude question.
- **Q2** -- the post-burn report (Δi = +5°, ΔSMA ≈ 0) is the verification step.
- **Q3** can be done with a small follow-up script: change the burn from
  pure plane-change to a tiny along-track burn (1.87 m/s) and observe the
  SMA shift by ~26 km.

## To extend

- Wrap the rotation logic into a callable function and you can do
  arbitrary plane changes at any node in a single tool.
- The same script structure (read pre-burn, build ΔV, project to node frame,
  execute, report post-burn) is reused for Q3, Q5, Q6, Q7. Each just swaps
  the ΔV-vector construction step.
