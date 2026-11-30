# Paste this into Claude Code on the Windows PC

Copy everything below the `---` and paste it as your first message to Claude Code in the directory where you keep your KSP installation (or anywhere — Claude will navigate from there).

---

I'm setting up Kerbal Space Program 1 on this Windows machine with a specific mod stack to recreate problems from my astrodynamics coursework (SPCE 5025 and 5045). Help me get from "KSP is installed" to "I can run kOS scripts on a flyable Real Solar System Earth-orbit mission."

**Context you need:**

- KSP1 is already installed somewhere on this machine. Find the install path first (`C:\Program Files (x86)\Steam\steamapps\common\Kerbal Space Program` is the typical Steam location; non-Steam installs vary).
- I want the **Real Solar System + Realism Overhaul + Principia + kOS + MechJeb + Ferram Aerospace** stack. That combination lets the in-game numbers match real-Earth orbital mechanics so my homework answers transfer 1:1.
- The recommended install method is **CKAN** (the Comprehensive Kerbal Archive Network mod manager). RO alone has ~50 dependency mods; installing by hand is misery. CKAN resolves the dependency graph automatically.
- KSP1 is at version 1.12.x and Principia is version-sensitive — confirm CKAN selects a Principia release that matches the installed KSP version. If there's a mismatch, downgrade KSP via Steam's beta branches rather than try to force a mismatched Principia.

**Tasks, in order:**

1. **Find the KSP install path** and report it back. Use `Get-ChildItem` or just look at the Steam library location. Don't assume.
2. **Check the KSP version** — it's in `<install>\readme.txt` or `<install>\buildID.txt`. Report the version.
3. **Install CKAN** if it's not already there. Latest release: https://github.com/KSP-CKAN/CKAN/releases. Download the `ckan.exe` and put it in the KSP install folder.
4. **Launch CKAN once** to register the KSP instance, then close it.
5. **Install the mod stack via CKAN**, in this dependency order (CKAN will pull dependencies automatically — these are the *headline* mods to select):
   - `RealSolarSystem`
   - `RealismOverhaul`
   - `Principia` (n-body + J2; confirm KSP-version compatibility before clicking install)
   - `kOS`
   - `MechJeb2`
   - `FerramAerospaceResearch`
6. **Create a project folder** at `<KSP install>\..\kerbal_sims\` (sibling of the KSP install, not inside it — keep scripts separate from game files).
7. **Drop the two scripts** I'll transfer to this machine (`plane_change.ks` and `hohmann_to_venus.ks`) into `<KSP install>\Ships\Script\` (that's the directory kOS reads from inside KSP).
8. **Smoke test:**
   - Launch KSP from the KSP launcher
   - Pick "Realism Overhaul Career" or "Sandbox"
   - Confirm the in-game solar system shows Earth (not Kerbin) and the Sun is labeled Sol
   - Confirm Principia's main-menu icon is present
   - Confirm kOS and MechJeb both appear in the parts list
9. **Report back** with: KSP install path, KSP version, Principia version installed, and whether all six mods loaded cleanly without conflicts.

**Things to flag to me, not auto-resolve:**
- Any mod version mismatch or dependency conflict CKAN can't auto-resolve
- Whether the KSP install needs to be downgraded to match Principia (don't downgrade without asking)
- Disk space concerns (RSS textures are ~3 GB on top of base KSP)
- Whether to install via the *stock* version or the *Making History / Breaking Ground* DLC version (let me know which DLCs are present)

Once we're at "all six mods green, smoke test passes," we'll move on to flying the plane-change script.
