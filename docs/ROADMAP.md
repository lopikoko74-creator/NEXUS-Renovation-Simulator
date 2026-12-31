# Development roadmap

## Milestone 0.1 — playable foundation
- [x] Godot project and first-person scene bootstrap
- [x] Procedural apartment room shell
- [x] Layered demolition surface model
- [x] Three starter tools with different effectiveness\n- [x] Local save/load foundation for money, inventory, tasks and apartment data\n- [x] Material catalog with coverage, cost and waste estimation\n- [x] First full wall workflow: wallpaper removal → plaster/brick demolition → primer → plaster → putty → sanding → paint\n- [x] Tool-specific finishing stages and material consumption
- [x] Desktop controls and touch HUD foundation
- [x] Android CI export pipeline
- [ ] Run Godot headless validation in CI
- [ ] Verify Android export on a successful Actions run and inspect APK on device

## Milestone 0.2 — renovation loop
- [x] Integrate MIT Home Builder editor addon for measured walls, floors, openings, stairs, roofs and resize gizmos\n- [ ] Connect generated construction geometry to NEXUS demolition/material systems and player-facing apartment editing with undo/redo
- [ ] Separate demolition objects: wallpaper, skirting, doors, tile and flooring
- [ ] Tool wear, durability, consumables and inventory
- [ ] Dust, debris, sound and impact feedback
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
