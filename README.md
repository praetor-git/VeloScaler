# VeloScaler (`v0.1.0-alpha`)

A clean, modern fork of [OptiScaler](https://github.com/optiscaler/OptiScaler) built for smooth organization, accurate presets, and tight [Kestrel Launcher](https://github.com/aminfallah801-a11y) integration.

## Highlights (`v0.1.0-alpha`)
- **Cleanly organized sidebar:**
  - `SCALING`: **Upscalers** (DLSS SR + Ray Reconstruction + FSR / FSR 4 + XeSS + Live Render Resolution & DRS locks), **DLSS 5** (Neural Rendering), **Frame Gen**, **Latency**
  - `CONFIG`: **Menu** (moved out of Advanced — 7 synced Kestrel themes, font/scale, keybinds, overlay), **Textures**, **Compatibility**
  - `TOOLS`: **Custom**, **Quirks**, **Status**
- **Grouped preset dropdowns (no more mixed presets):**
  - **DLSS Super Resolution (`[DLSS]`):** Divided cleanly into **Transformer (DLSS 4 / 4.5)** (`M`, `L`, `K`, `J`) and **Legacy CNN (DLSS 2 / 3)** (`F`, `E`, `D`, `C`, `B`, `A`).
  - **Ray Reconstruction (`[DLSSD]`):** Strictly separated **Transformer RR** (`F`, `E`, `D`) and **Legacy RR** (`C`, `B`, `A`) — fixes the upstream UI disable-guard bug and never overwrites SR presets.
- **FSR 4 (incl. INT8 for NVIDIA RTX / RDNA 3) & Intel XeSS** controls directly inside **Upscalers**.
- **Resizable overlay** (width & height persisted in `OptiScaler.ini`).
- **Clean, opt-in DLSS 5 Neural Rendering** (ratio-composition design ported from `Dagherbou/OptiScaler_DLSSNR`; `Enabled=false` by default; no edit-cache flash/tone shift; proprietary `nvngx_dlssnr.dll` is **not** bundled).
- **Guided GPU-aware Windows installer** (`VeloScaler-Installer.bat` / `.ps1`): auto-detects NVIDIA/AMD/Intel GPUs and guides you on `dxgi.dll`, FakeNVAPI, DXGI spoofing, FSR 4 INT8, and clean uninstall.

## Installation
1. Download `VeloScaler-v0.1.0-alpha.zip` from the Releases tab and extract it.
2. Double-click `VeloScaler-Installer.bat` (or install directly from **Kestrel Launcher → OptiScaler → VeloScaler**).
3. Select the folder containing your game's `.exe` (e.g. `...\Binaries\Win64`).
4. Press `Insert` in-game to open VeloScaler.

## Credits & License
- **Upstream:** [optiscaler/OptiScaler](https://github.com/optiscaler/OptiScaler) (GPL-3.0).
- **DLSS 5 Neural Rendering composition:** Ported from `Dagherbou/OptiScaler_DLSSNR` and [RenoDX](https://github.com/clshortfuse/renodx) by clshortfuse (see `Licenses/RenoDX_ATTRIBUTION.txt`).
- Licensed under **GPL-3.0** (`LICENSE`). No proprietary NVIDIA model binaries are distributed.
