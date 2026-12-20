# kerbal_sims build log

Dated notes on what changed or was decided for running the KSP coursework sims. Newest at top. The project plan is in `README.md`, and the Windows install steps are in `windows_setup_prompt.md`.

---

## 2026-12-17 to 2026-12-20: can the Macs run KSP?

Claude Code session on the Mac mini. No game files, mods or scripts were installed or changed. The only file written is this log.

### Questions asked

1. Can the Mac mini run "Kerbal Space Industry"?
2. Can the MacBook Air M1 run it?

### What was done

- **Took the game to be Kerbal Space Program 1 (KSP 1).** A web search for "Kerbal Space Industry" found no game by that name. Every result was for Kerbal Space Program.
- **Read the Mac mini's specs** with `sysctl`, `sw_vers`, `system_profiler` and `df`:
  - Model: Mac mini, `Mac16,10`
  - Chip: Apple M4, 10 cores (4 performance, 6 efficiency), Metal 4
  - Memory: 16 GB
  - macOS 26.2 (build 25C56)
  - Free disk: 52 GB on the internal drive, 650 GB of 931 GB on `/Volumes/Marvin SSD`
- **Compared the Mini against KSP 1's listed requirements.** Recommended: Intel Core i5, 8 GB of RAM, 1 GB of video memory, 3 to 4 GB of disk. Sources: the Steam page (store.steampowered.com/app/220200), kerbalspaceprogram.com/store, sysrqmts.com and macgamestore.com. MacGameStore lists Apple Silicon as supported.
- **Answer for the Mini:** yes. The stock game runs well through Rosetta 2. Big visual mods can push memory use past 10 GB, which 16 GB covers. Ships with hundreds of parts slow the physics on any machine. The game can be installed in a Steam library on Marvin SSD.
- **Answer for the MacBook Air M1:** yes for the stock game. It depends on RAM: the M1 Air shipped with 8 GB or 16 GB. 8 GB handles the stock game or light mods. 16 GB matches the Mini. The Air has no fan, so it slows itself down in long sessions.
- **KSP 2:** it has no Mac version, so the advice was to use KSP 1.

### Where we left off

- **Open item: those answers were for the stock game or "moderate" mods, not this project's mod list.** `windows_setup_prompt.md` installs Real Solar System, Realism Overhaul, Principia, kOS, MechJeb2 and Ferram Aerospace Research. Realism Overhaul alone brings about 50 dependency mods, and the Real Solar System textures add about 3 GB. That is much heavier than what the Mac answers assumed. Still to check:
  - Whether Principia and the Realism Overhaul stack have macOS builds that run on Apple Silicon through Rosetta 2.
  - Whether 16 GB is enough for Real Solar System plus Realism Overhaul on the Mini.
  - The 8 GB MacBook Air M1 is unlikely to run that stack well. Its RAM was not checked.
- **Plan as written:** the coursework sims run on the Windows PC through `windows_setup_prompt.md`. The Macs would only matter if the sims moved off Windows. Nobody has decided that.
- **Git:** on 2026-12-20 this folder turned out to be an older copy with no link to `github.com/majikthise911/kerbal_sims` (public). It lacked `_setup/`, `constellation/`, `.gitignore` and the README's constellation section. It was linked to `origin/main`, those files were pulled from GitHub, and this log was committed on top. No other local file differed from GitHub.
- **Not set up:** the folder has no `CLAUDE.md` or `memory/` folder. `brain/new-project.sh` would create them if wanted.
