# hohmann_to_venus.ks -- HW5 bonus reference notes

## What it does

Executes a Hohmann transfer from a 200 km Earth parking orbit to a 200 km
circular orbit around Venus. Three phases:

1. **Wait for alignment** -- the script monitors the heliocentric phase
   angle (Venus longitude − Earth longitude) and waits until it's within
   ±1° of the required -54.04° (Venus 54° behind Earth at departure).
2. **Trans-Venus Injection (TVI)** -- ~3500 m/s prograde burn at the orbit
   point where the ship velocity is anti-parallel to Earth's heliocentric
   velocity. (Burning prograde *here* is equivalent to burning retrograde
   *heliocentrically*, which lowers perihelion to Venus' orbit.)
3. **Venus Orbit Insertion (VOI)** -- ~3345 m/s retrograde burn at the
   hyperbolic periapsis around Venus to circularize at 200 km altitude.

## Expected results

| Phase | ΔV (m/s) | Notes |
|---|---|---|
| TVI departure | ~3500 | At LEO 200 km, V_circ ≈ 7788 m/s |
| VOI capture | ~3345 | At Venus 200 km, V_circ ≈ 7208 m/s |
| **Total** | **~6845** | Hohmann minimum from Earth LEO to Venus LEO |

## Setup before running

- Start in a circular Earth orbit at ~200 km altitude (RSS).
- SHIP must be a heliocentric-capable craft -- at least 7 km/s usable ΔV.
  The total to Venus + capture is ~6.85 km/s; add ~10% margin for
  trajectory corrections.
- Principia must be active (the script relies on body positions being
  consistent between Sun/Earth/Venus).
- For testing, use a high-TWR upper stage so the impulsive-burn
  approximation is accurate. Long, low-TWR burns leak energy and miss
  the target.

## Watch-outs

- **Phase-angle convergence.** The script steps in 1-day intervals while
  waiting for alignment. Venus and Earth synodic period is ~584 days, so
  worst case you wait that long. If the script reports "φ jumps from
  +179 to -179" that's just the wrap-around at the seam; the convergence
  test handles it.
- **TVI burn direction sanity.** If the post-burn apoapsis comes out
  *above* Earth instead of *below* (toward the Sun), the retrograde
  alignment was wrong. The script aligns the SHIP prograde with the
  Sun-Earth retrograde direction, so a prograde ship burn lowers
  heliocentric perihelion. Double-check the maneuver-node tangent
  direction in the in-game display before triggering.
- **SOI transition.** Patched-conics in KSP can mis-predict the Venus
  encounter by a few hundred km if the Earth departure isn't perfectly
  aligned. A small mid-course correction (~50 m/s prograde or retrograde)
  at the orbit's heliocentric apoapsis cleans it up. The script does NOT
  include the MCC -- add it manually if needed.
- **Principia vs. patched conics.** With Principia, the orbit is n-body
  integrated, so the SOI model isn't strict. The script reads
  `SHIP:BODY:NAME` which Principia updates appropriately when the ship
  is dominated by Venus' gravity -- that should still work.

## To extend

- Add a mid-course correction maneuver about halfway through the transfer
  to tighten Venus periapsis.
- Generalize the destination from Venus to any planet by parameterizing
  `a_target`, `μ_target`, `R_target` and the required phase angle.
- Add a return-to-Earth phase (free-return trajectory or capture + wait
  for return alignment).
