"""Put a whole WRECKSAT constellation into a KSP save, already in orbit. No launching, no cheats.

Copies one probe that is already in the save (the smoke-test probe) once per satellite, gives each
copy new IDs and the name WRECKSAT-<plane><slot>, and writes its Walker orbit (same layout as
make_set_orbits.py). Every orbit uses the save's current time as its epoch, so the phases line up.

KSP must be closed. The first run keeps the untouched save as persistent.sfs.before_wrecksat;
every later run starts again from that copy, so you can rerun with a different design.

Run:   python make_save.py                    (C08_800_53 into the WRECKSAT save)
       python make_save.py C08_600_53         (any flown design)
"""
import json
import math
import random
import re
import shutil
import subprocess
import sys
import uuid
from pathlib import Path

from make_set_orbits import CASES, RE_STUDY

SAVE = Path(r"C:\Games\KSP_RO\saves\WRECKSAT\persistent.sfs")
TEMPLATE = "Untitled Space Craft"   # the probe to copy


def vessels(lines):
    """(start, end) line numbers of every VESSEL block inside FLIGHTSTATE."""
    out = []
    for i, line in enumerate(lines):
        if line == "\t\tVESSEL":
            end = lines.index("\t\t}", i)
            out.append((i, end + 1))
    return out


def satellite(block, name, sma, inc, lan, mna_deg, ut):
    """One copy of the template probe: new IDs, new name, new orbit, launched 'now'."""
    text = "\n".join(block)
    text = re.sub(r"(\n\t\t\tpid = )\w+", lambda m: m.group(1) + uuid.uuid4().hex, text)
    text = re.sub(r"(\n\t+persistentId = )\d+", lambda m: m.group(1) + str(random.randint(10**8, 4 * 10**9)), text)
    new_uid = {}   # each part gets a new uid; the vessel's ref points at the root part's uid
    for old in re.findall(r"\n\t\t\t\tuid = (\d+)", text):
        new_uid[old] = str(random.randint(10**8, 4 * 10**9))
    text = re.sub(r"(\n\t\t\t\tuid = )(\d+)", lambda m: m.group(1) + new_uid[m.group(2)], text)
    text = re.sub(r"(\n\t\t\tref = )(\d+)", lambda m: m.group(1) + new_uid.get(m.group(2), m.group(2)), text)
    text = re.sub(r"\n\t\t\tname = .*", "\n\t\t\tname = " + name, text, count=1)
    for key, value in (("met", 0), ("lct", ut), ("lastUT", ut)):
        text = re.sub(rf"\n\t\t\t{key} = .*", f"\n\t\t\t{key} = {value}", text, count=1)
    orbit = (f"\t\t\tORBIT\n\t\t\t{{\n\t\t\t\tSMA = {sma}\n\t\t\t\tECC = 0\n\t\t\t\tINC = {inc}\n\t\t\t\tLPE = 0\n"
             f"\t\t\t\tLAN = {lan}\n\t\t\t\tMNA = {math.radians(mna_deg)}\n\t\t\t\tEPH = {ut}\n"
             f"\t\t\t\tREF = 1\n\t\t\t\tIDENT = Kerbin\n\t\t\t}}")   # REF 1 / Kerbin is RSS's Earth
    text = re.sub(r"\t\t\tORBIT\n\t\t\t\{.*?\n\t\t\t\}", lambda m: orbit, text, count=1, flags=re.S)
    return text.split("\n")


def main():
    if "KSP_x64.exe" in subprocess.run(["tasklist"], capture_output=True, text=True).stdout:
        sys.exit("KSP is running. Close it first, or it will write over the save when it quits.")
    name = sys.argv[1] if len(sys.argv) > 1 else "C08_800_53"
    cases = json.loads(CASES.read_text())
    groups = cases["constellations"]["list"]
    c = {d["name"]: d for g in ("main_grid", "other_plane_layouts", "larger_sizes") for d in groups[g]}[name]
    phasing = cases["constellations"]["phasing"]["value"]

    clean = SAVE.with_name("persistent.sfs.before_wrecksat")
    if not clean.exists():
        shutil.copy(SAVE, clean)
    lines = clean.read_text(encoding="utf-8").split("\n")
    ut = float(next(l for l in lines if l.startswith("\t\tUT = ")).split("=")[1])
    start, end = next((s, e) for s, e in vessels(lines) if lines[s + 4] == f"\t\t\tname = {TEMPLATE}")
    block = lines[start:end]

    new = []
    per_plane = c["satellites"] // c["planes"]
    sma = RE_STUDY + c["altitude_km"] * 1e3
    for j in range(c["planes"]):
        for k in range(per_plane):
            mna = (360 * k / per_plane + 360 * phasing * j / c["satellites"]) % 360
            new += satellite(block, f"WRECKSAT-{j + 1}{k + 1}", sma, c["inclination_deg"],
                             360 * j / c["planes"], mna, ut)

    after_last = vessels(lines)[-1][1]   # right after the last VESSEL, still inside FLIGHTSTATE
    lines[after_last:after_last] = new
    SAVE.write_text("\n".join(lines), encoding="utf-8")
    print(f"{name}: wrote {c['satellites']} satellites into {SAVE} (epoch UT {ut:.0f} s)")


if __name__ == "__main__":
    main()
