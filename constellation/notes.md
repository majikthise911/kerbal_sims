# WRECKSAT constellation in KSP (SPCE 5595)

For fun and for seeing it, not for the report. The study numbers come from Orekit
(spce5595 `stk_orekit/orekit_jc`).

## Quick start (no launching)

1. Close KSP. `python make_save.py` writes all 8 satellites of C08_800_53 into the
   `WRECKSAT` save, already in orbit (`python make_save.py C08_600_53` for 600 km, or any
   flown design). It starts from `persistent.sfs.before_wrecksat` every time, so reruns are safe.
2. Start KSP (`KSP_x64.exe`), load the `WRECKSAT` save, open the Tracking Station.
3. Fly any WRECKSAT and open its kOS terminal: `RUN walker_check.` (copied to
   `C:\Games\KSP_RO\Ships\Script\`). It prints each satellite's LAN and phase error in
   degrees against WRECKSAT-11.

Each satellite is a copy of the smoke-test probe (probe core, kOS core, tank, AJ10), so it
can burn. The two old smoke-test probes at GPS altitude are still in the save.

## By hand instead

`python make_set_orbits.py` writes `set_orbits.md` with the Set Orbit cheat values
(Alt+F12 or Ctrl+Alt+F12 > Cheats > Set Orbit). `WRECKSAT.craft` is in the save's VAB.

## Watch-outs

- Tested 30 Nov 2026: Principia picks the new satellites up from their saved orbits.
  `walker_check` on load: all 8 found, 806 to 808 km, 52.99 to 53.01 deg, LAN and phase
  errors 0.03 deg or less. To undo, restore `persistent.sfs.before_wrecksat` over `persistent.sfs`.
- In the kOS terminal every command ends with a period (`SWITCH TO 0.`), or kOS reports
  "Unexpected token 'EOF'".
- SMA uses Orekit's Earth radius (6378.137 km) so the period matches the study. RSS Earth is
  6371 km across the middle, so KSP will read about 7 km higher than 600 or 800.
- Principia flies full Earth gravity plus the Moon and Sun, not J2 only. Expect the planes
  to drift about 4 deg a day west (800 km) or 4.4 deg a day (600 km), close but not exact.
