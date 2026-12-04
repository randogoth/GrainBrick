# GrainBrick for muOS

GrainBrick Beta 2.0 ([v2.0.0-beta.2](https://github.com/ETRNLIAM/GrainBrick/releases/tag/v2.0.0-beta.2)), originally released as a KNULLI port, repackaged as a muOS application (`.muxapp`). Built and checked against MustardOS 2606.0 Andromeda on the TrimUI Brick.

## Install

1. Copy `dist/GrainBrick.muxapp` to the `ARCHIVE` folder on the SD card.
2. On the device, open **Archive Manager**, select `GrainBrick.muxapp` and install.
3. Start **GrainBrick** from **Applications**.

Samples, projects, recordings and settings are stored in `MUOS/application/GrainBrick/grainbrick/` (`samples/`, `projects/`, `recordings/`, `*.json`). Reinstalling the package doesn't touch them. The log is `gb_launch.log` in the same folder.

Installing over Beta 1.0.1 keeps your samples, projects and recordings in the same folder. 1.0.1 projects use the same file format, but back them up first: upstream hasn't confirmed they load unchanged. Leftover 1.0.1 files (`gb_launch.py`, `main.cpython-312-aarch64-linux-gnu.so`, `demo-samples/`, `demo-projects/`) are no longer used and can be deleted.

## What changed compared to the KNULLI port

- **Launcher:** `mux_launch.sh` replaces the KNULLI ports script. It uses muOS paths and sets up the display and controls the way other muOS applications do. It starts the app with muOS's `keep_cursor` option, which skips the `libmucursor.so` preload. That library wraps `SDL_Init`/`SDL_InitSubSystem` and can't find the real functions when Python loads SDL, so the display and controller wouldn't start.
- **Demo content and defaults:** upstream ships its demo samples, demo projects, `settings.json` and `tempo_settings.json` inside the app folder. Installing a newer package extracts over the existing folder and would overwrite user edits, so the package moves them to `defaults/` and the launcher copies each one into the app folder only if it's missing. `sample_meta.json` and `harmony_samples.json` are left out: they only hold entries keyed by KNULLI paths, and GrainBrick creates them when needed. Otherwise the app folder is unmodified.
- **pygame:** KNULLI ships pygame as a system package; muOS doesn't. The package includes pygame 2.6.1 (CPython 3.12, aarch64, from PyPI) in `pylib/`, kept separate from the app folder so it can be replaced on its own.
- **SDL:** pygame's bundled SDL2, SDL2_image, SDL2_mixer and SDL2_ttf are relinked to the muOS system libraries with `patchelf --replace-needed`, because muOS draws through its own patched SDL2. Bundled libraries that nothing references after that are left out.

muOS provides Python 3.12, which GrainBrick's compiled modules require.

## Build

```sh
./build.sh
```

Needs `uv`, which provides Python and a pinned `patchelf`. The script verifies the inputs against `SOURCES.sha256` (the upstream zip's hash matches the digest GitHub publishes for the release), then writes `dist/GrainBrick.muxapp` and its checksum. Before writing, it checks the archive against the limits muOS's Archive Manager enforces (no links or special files, safe paths, size, entry count and compression ratio). The output is reproducible: rebuilding from the same inputs gives the same checksum.

| Path | Contents |
|---|---|
| `upstream/` | Original GrainBrick release zip |
| `vendor-dl/` | pygame wheel from PyPI |
| `src/` | muOS launcher, name/help text, icon |
| `tools/pack.py` | Archive writer and muOS safety check |
| `work/` | Build output before packing (regenerated each build) |
| `dist/` | Finished `.muxapp` |

## Licences

GrainBrick's notices and licences are in `grainbrick/THIRD_PARTY_NOTICES.md`, `grainbrick/THIRD_PARTY_LICENSES/` and, for the Mutable Instruments Rings code in ORBIX, `grainbrick/docs/orbix_resonator/THIRD_PARTY_NOTICES.md`. pygame is LGPL-2.1; its licence and metadata are in `pylib/pygame-2.6.1.dist-info/`. pygame stays a separate, replaceable library: swap the `pylib/` folder to use a different build.
