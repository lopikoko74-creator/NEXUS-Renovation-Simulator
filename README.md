# NEXUS Renovation Simulator

A first-person, mobile-first apartment renovation simulator built with Godot 4.

## Current foundation
- Procedural apartment shell and layered wall surfaces.
- First-person movement and camera look.
- Minecraft-inspired touch hotbar, movement pad, look zone and hold-to-work button.
- Procedural surface textures, visible work marks, eight first-person tool models and use animations.
- Window opening with a generated exterior city view.
- Tool-driven demolition with layer-by-layer material changes.
- Starter tool set: pry bar, hammer and rotary hammer.
- Android export preset and GitHub Actions pipeline.
- Russian-first UI and project documentation.

This repository is the playable foundation, not a claim that the full simulator is finished. The roadmap tracks the remaining systems.

## Open-source assembly

The project now integrates the MIT-licensed [Home Builder](https://github.com/wikicode96/home-builder) Godot 4 editor addon for authoring floors, walls, doors, windows, stairs, roofs and baked room geometry. Its upstream revision is pinned and assembled by `bash tools/sync_open_source.sh` before CI validation and Android export. See [third-party component manifest](third_party/OPEN_SOURCE_COMPONENTS.md) for the exact revision, license and other evaluated modules.

For local editor use, run `bash tools/sync_open_source.sh` once before opening the project in Godot. The addon is an editor construction tool; the mobile game runtime remains separate.

## Requirements
- Godot 4.4.1 Standard (GDScript).
- Android export templates and Android SDK for local APK export.
- GitHub Actions builds Android artifacts automatically.

## Run
1. Open this folder in Godot 4.4.1.
2. Run `scenes/main.tscn`.
3. Desktop: WASD to move, mouse to look, left click to use the selected tool.
4. Android: left touch pad to move, drag the right side to look, hold the work button to apply a tool stroke.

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
