# Open-source component assembly

NEXUS Renovation Simulator is assembled from reusable open-source components where they fit the game. We do not copy whole unrelated games or blindly merge incompatible projects.

## Integrated and pinned

| Component | Upstream | Pinned revision | License | Purpose |
|---|---|---|---|---|
| Home Builder | https://github.com/wikicode96/home-builder | `6ae4804008803ab51d3adff2591b489b1a7be394` | MIT | Godot editor tools for floors, walls, doors, windows, stairs, roofs, fences, resize gizmos and baked geometry |

The integration script is `tools/sync_open_source.sh`. It checks out the exact upstream commit, verifies the expected plugin and license, then installs only `addons/home_builder` into this project. The upstream MIT license is retained at `third_party/licenses/home-builder-MIT-LICENSE.txt`.

Run locally:

```bash
bash tools/sync_open_source.sh
```

The Android and validation workflows run the same script before importing the project. The plugin is an editor authoring tool; it does not add editor-only code to the exported Android runtime.

## Evaluated for later integration

| Component | Upstream | Evaluation |
|---|---|---|
| Roommate | https://github.com/hoork/roommate | Indoor procedural mesh/layout generation and material rules. MPL-2.0; evaluate compatibility and avoid duplicating Home Builder's authoring role. |
| Atrium | https://github.com/thirteenthseat/Atrium | Strong room blueprints, dimensions, openings, multi-floor layouts and collision export. Current upstream pins Godot 4.7.2, so it is not mixed into this Godot 4.4.1 project without an engine upgrade and migration tests. MIT. |
| COGITO | https://github.com/Witoldinio/godot-Cogito | Immersive-sim interaction, carryables, inventory and object interactions. Candidate for selective adoption after checking its full project dependencies and mobile suitability. MIT. |
| Godot Pickup System | https://github.com/xxdbali/godot-pickup-system | Raycast pickup, item metadata and persistence. Candidate reference; not copied wholesale because it contains demo-specific item IDs and singleton assumptions. MIT. |

## Integration rules

- Pin exact upstream commits; never build from a floating branch.
- Keep upstream license and attribution notices.
- Copy only the required addon/module, not demo projects, unrelated weapons or sample game content.
- Verify engine compatibility in CI before relying on a component.
- Keep NEXUS gameplay systems (renovation stages, material consumption, quality, costs, progression and save data) as the integration layer.
