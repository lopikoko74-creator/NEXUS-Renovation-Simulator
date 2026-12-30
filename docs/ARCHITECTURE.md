# Architecture

## Runtime
Godot 4.4.1, GDScript, Compatibility renderer. The Compatibility renderer is selected to broaden support across Android devices, including lower-end GPUs.

## Main systems
- `main.gd`: scene composition, lighting and world setup.
- `room_builder.gd`: procedural starter apartment geometry.
- `player_controller.gd`: first-person movement, camera and interaction ray.
- `mobile_hud.gd`: touch movement, look input, tool selection and work action.
- `tool_system.gd`: tool definitions and baseline power.
- `demolition_surface.gd`: layered material state and tool effectiveness.

## Demolition model
Each demolition surface contains an ordered list of layers. A tool applies power to the active layer. Correct tools are more efficient; incorrect tools still work slowly, representing poor tool choice. Removing a layer reveals the next layer. Once all layers are removed, the surface collision is disabled.

The current prototype uses coarse layer health values. After wallpaper, plaster and brick demolition, the wall advances through primer, plaster, putty, sanding and paint. Each finish stage requires its matching tool and consumes one inventory item on first contact. This is a whole-surface prototype model; later versions must model area-based damage, material thickness, moisture, curing, drying, debris, dust and finish quality.

## Performance
- Prefer static geometry and shared materials for repeated room elements.
- Keep physics shapes simple.
- Avoid expensive real-time effects on mobile.
- Add scalable shadow, texture and render settings before adding high-cost visual effects.

## Android identity
Application ID: `com.nexus.renovationsimulator`. Do not change it after public releases unless a migration is planned. All update APKs must use the same release keystore.
