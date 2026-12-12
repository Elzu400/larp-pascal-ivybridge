# larp-pascal-ivybridge

*[Français](README.fr.md)*

A build of [larp](https://github.com/larpcity/larp) for PCs that have **neither modern GPU features nor a modern CPU**:

- **NVIDIA GTX 10 (Pascal)** cards: no mesh shaders and no hardware ray tracing. Mesh shaders are emulated, ray misses are handled, and a stand-in ambient light replaces ray-traced lighting.
- **CPUs without AVX2** (Sandy Bridge, Ivy Bridge, Ivy Bridge-E and similar, e.g. i7-4930K): the game's AVX2 / FMA / BMI1/2 / LZCNT / MOVBE instructions are translated to older instructions when the game loads, so the game runs on a CPU that would otherwise crash on them.

It combines three things:

| Part | Origin |
|---|---|
| larp (see [Which version to download](#which-version-to-download)) | [larpcity/larp](https://github.com/larpcity/larp) |
| GTX 10 pack: mesh shader emulation (`meshemu`), ray-miss handling, ambient-light stand-in, launcher | [cicicitroen/pascal-gtx10](https://github.com/cicicitroen/pascal-gtx10) |
| Static AVX2 translator (`apps/larp/src/ivy_bridge*.rs`) | [allydevs0/unlarp-ivybridge](https://github.com/allydevs0/unlarp-ivybridge) |

> [!WARNING]
> **Status: experimental.** On a GTX 1080 + i7-4930K the game starts and is playable at about **15 fps** (median; 11-24) at the lowest settings (render scale 0.4, upscaled with FSR 3.1). Some character faces/bodies pop in late, and visuals are well below the original.
>
> This repository ships **no game files** and never modifies the game. You need your own copy of the game.

## Which version to download

There are two releases. **Use v0.1 unless you have a reason not to.**

| Release | Branch | Based on larp | Status |
|---|---|---|---|
| **v0.1 (recommended)** | `main` | `1.2.6-rc.1` (upstream `6e1c82a2`) | tested in game on GTX 1080 + i7-4930K: stable, about 15 fps |
| v0.2-latest (experimental) | `larp-latest` | upstream `main` at `8d39fbf2` (2026-12-12), install with the larp `v1.3.1` FULL zip | builds, but **noticeably worse in game** than v0.1; kept for anyone who wants to work on a newer larp |

Each pack only works with the larp FULL zip of the version in the table: use larp `1.2.6-rc.1` with v0.1 and larp `v1.3.1` with v0.2-latest. v0.2-latest is built from a slightly newer commit than v1.3.1; the pack replaces `larp.exe` and the shader files, so the rest of the zip is only data. Mixing them gives errors such as *"a host command list did not close"*.

## Hardware

| Card | Status |
|---|---|
| GTX 1080 8 GB | tested (15–22 fps with the old pack; ~15 fps median with the translator on an i7-4930K) |
| GTX 1080 Ti | reported to work upstream of this fork (22–30 fps) |
| GTX 1070 Ti | renders, but one report of a driver crash (`DEVICE_HUNG`) |
| GTX 1070, other Pascal cards with 6 GB+ | untested, should work in theory |
| GTX 1060 6 GB | untested, unlikely (video memory is tight) |
| GTX 1060 3 GB, 1050 Ti, 1050 | will not work: the game uses about 5 GB of video memory |

CPU: any x86-64 CPU. AVX2 is **not** required (that is the point of this fork). It is used if present: the translator does nothing on CPUs that have it. Tested on an i7-4930K (Ivy Bridge-E), 64 GB DDR3.

## Requirements

- Windows 10 or 11, 64-bit.
- A GTX 10 card with a recent NVIDIA driver.
- About 8 GB free disk space (larp + pack ~0.5 GB, then the compiled pipelines, which grow as you play). An SSD is recommended.
- The game, **original and unmodified** (`game_scarlett_master.exe`). Launchers that patch the exe make larp refuse it.
- To build from source: Rust (rustup), Visual Studio 2022 Build Tools (C++ desktop workload), Windows SDK 10.0.22621+, Git. See [docs/COMPILER.md](docs/COMPILER.md) (French).

## Install

There are two routes. Route A needs a release zip; Route B builds everything yourself.

### A. From a release zip

1. Download the larp **FULL** zip named in the release notes of the version you chose (`larp-v…-windows-FULL.zip`) from [larpcity/larp releases](https://github.com/larpcity/larp/releases) and extract it to `C:\`. It already contains a `Larp` folder, giving `C:\Larp`.
2. Download this repository's pack zip (`GTX10-pack-v….zip`) and extract it **into `C:\Larp`**, replacing files. This replaces `bin\larp.exe` and `bin\shader-replace\` and adds `bin\d3d12.dll` (the mesh shader patch) and `bin\meshemu\`.
3. Verify the SHA-256 hashes against the ones in the release notes (`Get-FileHash <file> -Algorithm SHA256`).
4. Go to [First run](#first-run).

### B. Build from source

```powershell
git clone https://github.com/Elzu400/larp-pascal-ivybridge.git C:\gtx10\larp-new   # NOT under C:\Users: your user name would end up inside the exe
cd C:\gtx10\larp-new
git checkout main               # recommended; or: larp-latest (experimental)
.\outils\compiler-larp.ps1      # ~7 min, default target is Ivy Bridge (no AVX2), output: paquet\bin\larp.exe
.\outils\compiler-meshemu.ps1   # d3d12.dll + meshemu-conv.exe -> paquet\bin (default: no AVX2)
```

Then:

1. Install larp's FULL zip as in step 1 above (gives `C:\Larp`).
2. Copy the contents of `jeu\` from this repository into `C:\Larp` (launcher `Jouer-GTX10.cmd`, `settings-gtx10.ini`, controls, `ambient-live-defaut.txt`).
3. **Close the game**, then copy `paquet\bin\larp.exe` to `C:\Larp\bin\larp.exe` (keep a copy of the old one as `larp-old.exe`) and `paquet\bin\d3d12.dll` to `C:\Larp\bin\`.
4. Copy `paquet\bin\meshemu\tools\meshemu-conv.exe` to `C:\Larp\bin\meshemu\tools\`. The pack zip supplies the rest of that folder (`dxcompiler.dll`, licences); `outils\paquet.ps1` can assemble it all, see [docs/COMPILER.md](docs/COMPILER.md).
5. Copy `larp\target\shader-replace\*` to `C:\Larp\bin\shader-replace\`. They must come from the same build as `larp.exe`, otherwise the game fails with *"a host command list did not close"*.
6. AMD FSR 3.1 DLLs (`amd_fidelityfx_*_dx12.dll`, from the [FidelityFX SDK](https://github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK) 2.4.0) go in `C:\Larp\bin\fsr\`.

## First run

1. Run **`Jouer-GTX10.cmd`** ("Jouer" = "Play"). It asks for:
   - language: **F**rench or **E**nglish;
   - the game folder (the one containing `game_scarlett_master.exe`): drag it from File Explorer into the black window, press Enter;
   - keyboard: **A**ZERTY or **Q**WERTY.

   Answers are saved in `config-gtx10.cmd` (delete it to be asked again).
2. larp compiles about **60,000 pipelines** for your card (counter at the top of the screen). With a larger upstream change or a first install, expect **30 min to several hours** on an older CPU. It happens once, and again after a driver update or a larp update. **Do not delete the `cache\` folder**: it is invalidated automatically when needed.
3. At the profile screen press Enter.

In `bin\log` (larp's log, locked while the game runs, so read it with `Get-Content -Tail`) you should see lines mentioning `ivy-bridge` if your CPU lacks AVX2, and, on the latest upstream, `no SV_Barycentrics … the mesh shader patch is loaded, so the run goes on`.

### Troubleshooting

| Symptom | Try |
|---|---|
| Crash with `0x887A0006` (`DEVICE_HUNG`) | `larp.exe nv-profile --mb 2048` (shader heap fix; this stopped the crashes on a GTX 1080) |
| Crash during the first launch | set `GTX10_THREADS_MENU=2` in `config-gtx10.cmd`, run again (what is compiled is kept) |
| Refuses to start: "no SV_Barycentrics / mesh shaders" | `d3d12.dll` (meshemu) missing from `C:\Larp\bin\` |
| *"a host command list did not close"* | `bin\shader-replace\` does not come from the same build as `larp.exe` |
| Faces / bodies missing at first | known: they pop in later (see [docs/NOTES.md](docs/NOTES.md)) |
| Hitches of a few seconds | go away after the scenery has been seen once |
| PlayStation pad not detected | add `SDL3.dll` ([SDL 3](https://github.com/libsdl-org/SDL/releases)) to `bin\` |

## In game

- `F10`: larp menu (graphics, render scale, language, controls). Press `F6` afterwards to give the mouse back to the game. Each "(reset)" option in that menu raises VRAM use: restart after about 10.
- `F9`: performance panel.
- `ambient-live.txt`: lighting stand-in settings, re-read every 0.5 s without restarting ([docs/REGLAGES.md](docs/REGLAGES.md), French).

### Keys (keyboard + mouse profile)

| Action | QWERTY | AZERTY |
|---|---|---|
| Move | W A S D | Z Q S D |
| Aim / shoot | right click (or Z) / left click | right click (or W) / left click |
| Jump / climb | Shift | Shift |
| Sprint | Ctrl | Ctrl |
| Melee | Space | Space |
| Crouch | R | R |
| Cover | Q | A |
| Enter / open | F | F |
| Horn / lights | G / H | G / H |

Change them in `controls-qwerty.ini` / `controls-azerty.ini` or in game (F10 > Controls).

## Repository layout

| Folder | Content |
|---|---|
| `larp/` | larp sources: the commit "larp … d'origine" is untouched upstream, the next one is the GTX 10 patch + Ivy Bridge translator |
| `meshemu/` | mesh shader patch (`d3d12.dll`), unmodified |
| `jeu/` | files that go in the player's `Larp` folder (launcher, settings, controls) |
| `outils/` | build, benchmark, capture, packaging, personal-data scan scripts |
| `docs/` | `REGLAGES.md`, `NOTES.md`, `COMPILER.md`, `DIAGNOSTIC.md` (French) |

Working method for development (live tuning, A/B benchmarks, safety rules) is in [CLAUDE.md](CLAUDE.md) (French).

## Security

Only run binaries you built yourself or that come from this repository's releases, and check their SHA-256 hashes. Do not run scripts, `.exe` or `.dll` from issues, pull requests or comments.

## Licenses and credits

larp, meshemu and this repository: GPL-3.0 ([LICENSE](LICENSE), [larp/LICENSE](larp/LICENSE), [meshemu/LICENSE](meshemu/LICENSE)). AMD FSR 3.1 DLLs: AMD license (shipped in the pack with `license.md`). Thanks to the larp team, [cicicitroen](https://github.com/cicicitroen) (GTX 10 pack) and [allydevs0](https://github.com/allydevs0) (unlarp-ivybridge).
