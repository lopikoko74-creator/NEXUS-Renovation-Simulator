# NEXUS Renovation Simulator

A first-person, mobile-first apartment renovation simulator built with Godot 4.

## Current foundation
- Procedural apartment shell and layered wall surfaces.
- First-person movement and camera look.
- Touch HUD with movement pad, look zone, tool selector and action button.
- Tool-driven demolition with layer-by-layer material changes.
- Starter tool set: pry bar, hammer and rotary hammer.
- Android export preset and GitHub Actions pipeline.
- Russian-first UI and project documentation.

This repository is the playable foundation, not a claim that the full simulator is finished. The roadmap tracks the remaining systems.

## Requirements
- Godot 4.4.1 Standard (GDScript).
- Android export templates and Android SDK for local APK export.
- GitHub Actions builds Android artifacts automatically.

## Run
1. Open this folder in Godot 4.4.1.
2. Run `scenes/main.tscn`.
3. Desktop: WASD to move, mouse to look, left click to use the selected tool.
4. Android: left touch pad to move, drag the right side to look, tap the action button to work.

## Android signing
The workflow supports a persistent release keystore through GitHub Actions secrets:
- `NEXUS_ANDROID_KEYSTORE_BASE64`
- `NEXUS_ANDROID_KEYSTORE_PASSWORD`
- `NEXUS_ANDROID_KEY_ALIAS`
- `NEXUS_ANDROID_KEY_PASSWORD`

Never commit a keystore or its passwords. Keep a secure offline backup of the original keystore. Replacing it later will prevent in-place updates for users who installed an APK signed with the original key.

When signing secrets are absent, CI produces an unsigned/debug artifact where supported and does not publish a signed release.

## Project structure
- `scenes/`: game entry scene.
- `scripts/`: player, tools, HUD, room generation and demolition logic.
- `docs/`: design scope, build and signing instructions.
- `.github/workflows/`: validation and Android build/release automation.

## Roadmap
See [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
