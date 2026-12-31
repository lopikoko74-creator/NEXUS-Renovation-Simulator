# Development roadmap

## Milestone 0.1 — playable foundation
- [x] Godot project and first-person scene bootstrap
- [x] Procedural apartment room shell
- [x] Layered demolition surface model
- [x] Three starter tools with different effectiveness
- [x] Local save/load foundation for money, inventory, tasks and apartment data
- [x] Material catalog with coverage, cost and waste estimation
- [x] First full wall workflow: wallpaper removal → plaster/brick demolition → primer → plaster → putty → sanding → paint
- [x] Tool-specific finishing stages and material consumption
- [x] Desktop controls and touch HUD foundation
- [x] Android CI export pipeline
- [x] Run Godot headless validation in CI
- [x] Verify Android export on a successful Actions run and inspect APK artifact
- [x] Minecraft-inspired mobile hotbar HUD with selected-slot feedback
- [x] Procedural surface textures for walls, floor and ceiling
- [x] First-person procedural models and use animations for all eight tools
- [x] Hold-to-work interaction with visible surface marks and rotary-hammer impact marks
- [x] Window opening with a simple exterior city view

## Milestone 0.2 — renovation loop
- [x] Integrate MIT Home Builder editor addon for measured walls, floors, openings, stairs, roofs and resize gizmos
- [ ] Connect generated construction geometry to NEXUS demolition/material systems and player-facing apartment editing with undo/redo
- [ ] Separate demolition objects: wallpaper, skirting, doors, tile and flooring
- [ ] Tool wear, durability, consumables and inventory
- [ ] Physically continuous tool strokes, material displacement depth and dust/debris/sound feedback
- [ ] Save/load apartment state

## Milestone 0.3 — construction
- [ ] Electrical routes, sockets, switches and lighting
- [ ] Plumbing routes and fixtures
- [ ] Partitions, drywall and insulation
- [ ] Primer, plaster, putty and sanding with material thickness states
- [ ] Tile placement, grout, paint, wallpaper and laminate

## Milestone 0.4 — finishing and realism
- [ ] Windows, doors, trim, furniture and fixtures
- [ ] Material pricing, quantity estimation and waste
- [ ] Quality scoring and consequences for incorrect work order
- [ ] Performance profiles for low-end Android devices
- [ ] Localization, accessibility and tutorial

## Definition of done
A milestone is complete only after the project opens in the target Godot version, automated checks pass, Android artifacts are generated, and the APK is tested on a physical device. A successful upload alone is not proof of a working game.
