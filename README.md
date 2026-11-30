# kerbal_sims -- Coursework Simulation Project

KSP + Real Solar System + Principia recreations of select problems from
SPCE 5025 (Astrodynamics) and SPCE 5045 (Space Mission Analysis).

## Contents

- `windows_setup_prompt.md` -- Paste this into Claude Code on the Windows PC
  to get the KSP + mod stack installed and the scripts placed correctly.
- `plane_change/` -- SPCE 5025 HW15 Q1+Q2: 5° plane change at GPS altitude
  - `plane_change.ks` -- kOS script
  - `notes.md` -- problem reference, expected ΔV, watch-outs
- `hohmann_to_venus/` -- SPCE 5045 HW5 bonus: Earth → Venus Hohmann transfer
  - `hohmann_to_venus.ks` -- kOS script (3-phase: alignment, TVI, VOI)
  - `notes.md` -- ΔV budget, watch-outs
- `constellation/` -- SPCE 5595 WRECKSAT Walker 8/4/1 constellation (for playing, not the report)
  - `make_save.py` -- writes the whole constellation into the WRECKSAT save, already in orbit
  - `make_set_orbits.py` -- Set Orbit values for any flown design, read from the study's cases.json
  - `walker_check.ks` -- kOS script: each satellite's LAN and phase error against Walker
  - `notes.md` -- steps and watch-outs

## Workflow

1. Transfer this entire `kerbal_sims/` folder to the Windows PC (USB stick,
   network share, or just sync the SSD).
2. Open Claude Code on Windows, paste the contents of
   `windows_setup_prompt.md` into the chat.
3. Once Claude reports "all six mods green, smoke test passes," copy
   `plane_change.ks` and `hohmann_to_venus.ks` into:
   `<KSP install>\Ships\Script\`
4. In-game, launch a craft with kOS + MechJeb, get to the right starting
   orbit, then in the kOS terminal:
   - `RUN plane_change.` for the HW15 maneuver
   - `RUN hohmann_to_venus.` for the interplanetary transfer
5. The scripts print pre/post-burn elements and verify against the
   textbook expected values.

## Source of truth for answers

- SPCE 5025 HW15 submission: `/Volumes/Marvin SSD/Projects/spce_5025/wk15/`
- SPCE 5045 master pseudocode: `/Volumes/Marvin SSD/Projects/spce_5045/master_pseudocode.md`
- Notion project page: https://www.notion.so/35c64fd7a53181018861db68f4abdba0
