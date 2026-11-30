"""Set Orbit table for a WRECKSAT constellation in KSP (RSS + Principia).

Reads the design straight from the spce5595 study (layer 1 cases.json) and lays it out the same
way Orekit's WalkerConstellation does: planes spread evenly in LAN, satellites spread evenly in
each plane, each plane pushed along by phasing x 360 / satellites. Circular, so ECC = 0 and
argument of periapsis = 0, which makes mean anomaly = the satellite's angle from its node.

Run:   python make_set_orbits.py                  (the two locked designs, C08_600_53 and C08_800_53)
       python make_set_orbits.py C12_600_53_P6    (any flown design)
Output: set_orbits.md next to this script.
"""
import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CASES = Path(r"C:\Users\jclay\Desktop\main\code\spce5595\stk_orekit\orekit_jc\layer1_fly_satellites\cases.json")
RE_STUDY = 6378137.0   # Orekit's Earth radius (WGS84 equator), so the orbit period matches the study
MU = 3.986004418e14


def table(c, phasing):
    a = RE_STUDY + c["altitude_km"] * 1e3
    per_plane = c["satellites"] // c["planes"]
    period = 2 * math.pi * math.sqrt(a ** 3 / MU) / 60
    lines = [f"## {c['name']}: {c['satellites']} satellites, {c['planes']} planes, {c['altitude_km']} km, "
             f"{c['inclination_deg']} deg (Walker {c['inclination_deg']}:{c['satellites']}/{c['planes']}/{phasing})", "",
             f"SMA {a:.0f} m, period {period:.1f} min. Every row: ECC 0, INC {c['inclination_deg']}, "
             f"argument of periapsis 0, body Earth. Check script: `RUN walker_check({c['satellites']}, {c['planes']}, {phasing}).`", "",
             "| Vessel name | LAN (deg) | Mean anomaly (deg) | Mean anomaly (rad) |", "|---|---|---|---|"]
    for j in range(c["planes"]):
        for k in range(per_plane):
            lan = 360 * j / c["planes"]
            mna = (360 * k / per_plane + 360 * phasing * j / c["satellites"]) % 360
            lines.append(f"| WRECKSAT-{j + 1}{k + 1} | {lan:.1f} | {mna:.1f} | {math.radians(mna):.4f} |")
    return "\n".join(lines) + "\n"


def main():
    cases = json.loads(CASES.read_text())
    groups = cases["constellations"]["list"]
    designs = {c["name"]: c for g in ("main_grid", "other_plane_layouts", "larger_sizes") for c in groups[g]}
    phasing = cases["constellations"]["phasing"]["value"]
    names = sys.argv[1:] or ["C08_600_53", "C08_800_53"]
    text = "# Set Orbit values (from spce5595 layer 1 cases.json)\n\n" + "\n".join(table(designs[n], phasing) for n in names)
    (HERE / "set_orbits.md").write_text(text, encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
