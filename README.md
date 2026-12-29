# VeloScaler (`v0.1.0-alpha`)

A clean fork of [OptiScaler](https://github.com/optiscaler/OptiScaler) built for organized scaling controls, separated Transformer vs Legacy presets, and tight **Kestrel Launcher** integration.

## What's Included (`v0.1.0-alpha`)
- **Reorganized sidebar:**
  - `SCALING`: **Upscalers** (DLSS SR + Ray Reconstruction + FSR / FSR 4 + XeSS + Live Render Resolution & DRS locks), **DLSS 5** (Neural Rendering), **Frame Gen**, **Latency**
  - `CONFIG`: **Menu** (moved out of Advanced — 7 synced Kestrel themes, scale, keybinds, overlay), **Textures**, **Compatibility**
  - `TOOLS`: **Custom**, **Quirks**, **Status**
- **Grouped preset dropdowns (no more mixed presets):**
  - **DLSS Super Resolution (`[DLSS]`):** Divided into **Transformer (DLSS 4 / 4.5)** (`M`, `L`, `K`, `J`) and **Legacy CNN (DLSS 2 / 3)** (`F`, `E`, `D`, `C`, `B`, `A`).
  - **Ray Reconstruction (`[DLSSD]`):** Strictly separated **Transformer RR** (`F`, `E`, `D`) and **Legacy RR** (`C`, `B`, `A`) — fixes the upstream UI override-guard bug.
- **FSR 4 (incl. INT8 for NVIDIA RTX / RDNA 3) & Intel XeSS** controls directly inside **Upscalers**.
- **Resizable overlay** (width & height saved in `OptiScaler.ini`).
- **Clean, opt-in DLSS 5 Neural Rendering** (ratio-composition design ported from `Dagherbou/OptiScaler_DLSSNR` / RenoDX; `Enabled=false` by default; no edit-cache flash/tone shift; **no proprietary `nvngx_dlssnr.dll` bundled**).

## Simple Installation (Standard OptiScaler Style)
1. Extract **all files** from `VeloScaler-v0.1.0-alpha.zip` into your game's executable folder (where the main `.exe` lives, e.g. `...\Binaries\Win64`).
2. Either:
   - Run `setup_windows.bat` (recommended — lets you pick `dxgi.dll`, `winmm.dll`, `version.dll`, etc. cleanly), **or**
   - Manually rename `OptiScaler.dll` to `dxgi.dll` (fallback: `winmm.dll` or `version.dll`).
   - Or install directly via **Kestrel Launcher → OptiScaler → VeloScaler**.
3. Launch the game and press `Insert` to open VeloScaler.

### Optional: DLSS 5 Neural Rendering
Place `nvngx_dlssnr.dll` next to the game `.exe` (next to `nvngx.dll_dlssnr.dll`) and enable **DLSS 5** in-game. It stays **off** by default.

## Credits & License
- **Upstream:** [optiscaler/OptiScaler](https://github.com/optiscaler/OptiScaler) (GPL-3.0).
- **DLSS 5 Neural Rendering composition:** Ported from `Dagherbou/OptiScaler_DLSSNR` and [RenoDX](https://github.com/clshortfuse/renodx) by clshortfuse (`Licenses/RenoDX_ATTRIBUTION.txt`).
- Repository: [praetor-git/VeloScaler](https://github.com/praetor-git/VeloScaler)
- Licensed under **GPL-3.0** (`LICENSE`).
