# Godot FPS Template

> [!IMPORTANT]
> **🤖 Heads up: AI tools were used in making this project.**
> The 3D assets are handmade by me, [bukkbeek](https://bukkbeek.github.io). If AI use isn't something you're comfortable with, this template may not be for you, and that's completely fine. I'd rather you know before you dive in.

A beginner-friendly, modular, free and open-source FPS (first-person shooter) template built by [bukkbeek](https://bukkbeek.github.io) for the Godot community.

Includes player movement, aim-down-sights (ADS), a hitscan weapon system with five working weapons, ammo, health, death and respawn, zombie enemies, a drivable jeep, a test level, and common FPS utilities you can strip or extend.

> **Work in progress:** This project is still under development. You may encounter bugs and incomplete code.
> The README currently includes a brief tutorial for understanding the project structure. A more comprehensive tutorial is planned for a future update.


---
**Feature video:**
[![Watch the feature video](https://img.youtube.com/vi/HDL8GqJAMLs/maxresdefault.jpg)](https://www.youtube.com/watch?v=HDL8GqJAMLs)

---

## Getting Started

1. Install [Godot 4.8](https://godotengine.org/download/) or newer. The standard version is enough, .NET is not needed.
2. Clone or download this repository.
3. In the Godot Project Manager, click **Import** and select `project.godot`. The first import takes a moment.
4. Press **F5** to play `main.tscn`.

---

## Project Links

- GitHub: https://github.com/bukkbeek/GodotFPS-Template
- itch.io: https://bukkbeek.itch.io/godot-fps-template

---

## Built With

- [Godot 4.8](https://godotengine.org/)
- 3D assets + FPS arms animations by [bukkbeek](https://bukkbeek.github.io)
- VFX from [EffectBlocks](https://bukkbeek.itch.io/effectblocks) by [bukkbeek](https://bukkbeek.github.io)
- SFX mostly from [Pixabay](https://pixabay.com/), some from [Kenney](https://kenney.nl/) (see [Credits](#credits))
- Undead animations from [Mesh2Motion](https://mesh2motion.org/) library
- [Cursor](https://www.cursor.com/) and [Claude](https://claude.com/claude-code)

---

## Feature list

This list is updated as the project grows. **Version** is the release that added the feature.

| ID | Category | Description | Status | Version |
| --- | --- | --- | --- | --- |
| 1.1 | Gameplay: player | Walk, sprint, jump, mouse look, head bob and footsteps: `res://player/player.tscn` | complete | 0.1 |
| 1.1.1 | Gameplay: death and respawn | `res://player/player.gd` (settings in the **Respawn** group) | complete | 0.2 |
| 1.1.2 | Gameplay: crouch | Input action exists (Ctrl)/ needs implementation | in progress | - |
| 1.2 | Gameplay: input | Input handled at `res://common/managers/input_manager.gd` | complete | 0.1 |
| 1.3 | Gameplay: global autoload | `res://common/autoloads/global.gd` | Complete | 0.1 |
| 2.0 | Weapons: base | weapons inherited from `res://common/weapon/weapon_base.tscn` managed using `res://common/managers/weapons_manager.gd` | complete | 0.1 |
| 2.0.1 | Weapons: ammo refill | tracked using autoload: `res://common/autoloads/bullets.gd`, ammo loot can use: `res://common/utils/ammo_refill.gd` | Complete | 0.1 |
| 2.1 | Weapons: knife | `res://weapons/knife.tscn` (melee, short-range hitscan) | complete | 0.1 |
| 2.2 | Weapons: Pistol | `res://weapons/pistol.tscn` (semi-automatic) | complete | 0.1 |
| 2.3 | Weapons: Assault rifle | `res://weapons/assault_rifle.tscn` (semi-automatic) | complete | 0.1 |
| 2.4 | Weapons: Assault burst rifle | `res://weapons/assault_burst.tscn` (automatic while fire is held) | complete | 0.1 |
| 2.5 | Weapons: LMG | `res://weapons/lmg.tscn` (automatic while fire is held) | complete | 0.1 |
| 2.6 | Weapons: SMG | FPS arms animations done/ needs implementation | in progress | - |
| 2.7 | Weapons: Shotgun | FPS arms animations done/ needs implementation | in progress | - |
| 2.8 | Weapons: Sniper | FPS arms animations done/ needs implementation | in progress | - |
| 2.9 | Weapons: Rifle | FPS arms animations done/ needs implementation | in progress | - |
| 2.10 | Weapons: Railgun | FPS arms animations done/ needs implementation | in progress | - |
| 2.11 | Weapons: Flamethrower | FPS arms animations done/ needs implementation | in progress | - |
| 2.12 | Weapons: Grenade launcher | FPS arms animations done/ needs implementation | in progress | - |
| 2.13 | Weapons: Hand grenade | FPS arms animations done/ needs implementation | in progress | - |
| 2.14 | Weapons: Smoke grenade | FPS arms animations done/ needs implementation | in progress | - |
| 2.15 | Weapons: Medi kit | FPS arms animations done/ needs implementation | in progress | - |
| 2.16 | Weapons: RPG | FPS arms animations done/ needs implementation | in progress | - |
| 2.17 | Weapons: projectiles | `res://common/projectile/projectile.tscn` works on its own, no weapon fires it yet | in progress | - |
| 3.0 | Enemy: base | Enemies inherit `res://common/enemy/enemy_base.tscn`. They idle, chase the player when close, and attack | Complete | 0.1 |
| 3.1 | Enemy: undead | `res://enemies/undead.tscn` | Complete | 0.1 |
| 4 | Interactives | Items the player can use, shoot or drive (listed below) | Complete | 0.1 |
| 4.1 | Interactives: Ammo refill pickup | `res://common/utils/ammo_refill.tscn` | Complete | 0.1 |
| 4.2 | Interactives: auto door | `res://world/auto_door/door.tscn` opens for anything in the `door_access` group (not placed in the test level) | Complete | 0.1 |
| 4.3 | Interactives: Exploding barrel | `res://world/interactive_items/exploding_barrel.tscn` damages the player and enemies nearby | Complete | 0.1 |
| 4.4 | Interactives: Vehicle | Drivable vehicle system (drive, steering, brake, enter/exit): `res://resources/vehicle/vehicle.gd` | Complete | 0.1 |
| 4.4.1 | Interactives: Vehicle: jeep | Vehicle camera + engine audio tuning: `res://resources/vehicle/jeep.tscn` (needs tuning) | complete | 0.1 |
| 5 | UI: HUD and feedback systems | `res://common/hud/` | Basic | 0.1 |
| 5.1 | UI: Gameplay HUD (health/ammo/kills/death message) | `res://common/hud/gameplay_hud.tscn`, `res://common/hud/hud.gd` | Basic | 0.1 |
| 5.2 | UI: Crosshair behaviors | `res://common/hud/crosshair.gd` | Basic | 0.1 |
| 5.3 | UI: Damage display feedback | `res://common/hud/damage_display.gd` | Basic | 0.1 |
| 6 | SFX| `res://resources/sfx/`, `res://player/sfx/` | Basic | 0.1 |
| 6.1 | SFX: Weapon sounds (fire/reload/empty) | `res://resources/sfx/weapons/` (`change_weapon.wav` and `smg.wav` are not used yet) | Basic | 0.1 |
| 6.2 | SFX: Movement and interaction sounds | `res://player/sfx/`, `res://resources/sfx/door_open.wav` | Basic | 0.1 |
| 6.3 | SFX: Enemy and other | `res://resources/undead/sfx/` | Basic | 0.1 |
| 7 | VFX |Visual effects systems and assets `res://resources/vfx/`, `res://resources/undead/vfx/` | Complete | 0.1 |
| 7.1 | VFX  Muzzle flashes | `res://resources/vfx/muzzle_flash/vfx_muzzle_1.tscn` | Complete | 0.1 |
| 7.2 | VFX Bullet decals / bullet holes | `res://resources/vfx/bullet_decal.tscn` | Complete | 0.1 |
| 7.3 | VFX Explosion effects | `res://resources/vfx/explosions/vfx_standard_explosion.tscn` | Complete | 0.1 |
| 7.4 | VFX Enemy death VFX | `res://resources/undead/vfx/undead_death_vfx.tscn` | Complete | 0.1 |
| 8 | Utils: spawner | `res://common/spawner/spawner.tscn` | Complete | 0.1 |

---

## Controls

| Action | Default Binding |
| --- | --- |
| Move | W A S D |
| Look | Mouse |
| Fire | Left Mouse |
| Aim (ADS) | Right Mouse |
| Jump | Space |
| Sprint | Shift |
| Crouch | Ctrl *(not implemented yet)* |
| Reload | R |
| Previous / Next Weapon | Mouse Wheel Up / Down |
| Interact / Use (ammo crate, enter or exit vehicle) | F |
| Release / Capture Mouse | Esc |
| Toggle Fullscreen | Alt + Enter *(built into Godot 4.8)* |
| Vehicle Brake | Space *(when driving)* |

Remap everything under **Project → Project Settings → Input Map**.

---

## Project Layout

| Path | Role |
| --- | --- |
| `main.tscn` | Entry scene |
| `common/` | Shared scripts and base scenes: autoloads, weapon and enemy base, managers, HUD, spawner, utilities |
| `enemies/` | Individual enemy scenes (undead) |
| `player/` | Player scene + movement, health, camera |
| `weapons/` | Individual weapon scenes (pistol, rifles, knife, etc.) |
| `world/` | Test level, static props, auto door, exploding barrel |
| `resources/` | Meshes, materials, textures, fonts, audio, VFX, and the jeep (`resources/vehicle/`) |

**Autoloads** (see **Project -> Project Settings -> Autoload**):

- `Global` — `common/autoloads/global.gd`: player reference, game state, UI signals (health, weapons, aim, etc.).
- `Bullets` — `common/autoloads/bullets.gd`: ammo pools / types used by weapons and refill stations.

---

## Customization Guide

### Player (`player/player.gd`)

| Variable | Purpose |
| --- | --- |
| `walk_speed` | Base move speed |
| `sprint_speed` | Move speed while sprinting (no sprinting while aiming) |
| `jump_velocity` | Jump strength |
| `sensitivity` | Mouse look sensitivity |
| `respawn_delay` | Seconds between dying and respawning |
| `respawn_protection` | Seconds without damage after respawning |
| `respawn_point` | Node to respawn at (empty: the player's starting position) |
| `fall_limit` | Falling below this height kills the player |

Health is defined in script (`MAX_HEALTH`, `current_health`); adjust there for different max HP or regen behavior. `Global` emits `player_dead` and `player_respawned` if you want to add your own game over flow.

### Weapons Manager (`WeaponsManager` on Player)

| Variable | Purpose |
| --- | --- |
| `follow_speed` | How fast the weapon rig follows the camera |
| `weapons_array` | Equipped weapons in switching order. The first one is the starting weapon |

### Per-Weapon (`common/weapon/weapon.gd`)

| Group / Variable | Purpose |
| --- | --- |
| **Weapon settings** | `is_melee_weapon`, `firing_distance`, `fps_arms_root`, `animation_player`, `animation_fire`, `animation_reload` (`is_projectile` has no effect yet) |
| **Bullets** | `bullet_type`, `damage`, `cooldown`, `burst_mode`, `consume`, `reload_required`, `mag_capacity`, `reload_time` |
| **Gameplay connections** | `focused_aim_fov`, `focused_aim_angle`, `standard_aim_angle` |
| **SFX / VFX** | Audio nodes, `firing_vfx`, `bullet_decal`, muzzle marker |

`burst_mode` means automatic fire while the button is held. Starting and maximum reserve ammo per type are set in `common/autoloads/bullets.gd`.

### Enemy (`common/enemy/enemy.gd`)

| Group | Variables |
| --- | --- |
| **Settings** | `move_speed`, `rotate_speed`, `max_health`, `show_health_bar`, `can_open_doors` |
| **Attack** | `attack_damage`, `attack_range`, `vision_range`, `chase_time` |
| **SFX / VFX** | Optional nodes for spawn, idle, alert, hit, attack and death |

Each hitbox is a physical bone with its own `damage_multiplier` (`common/enemy/enemy_bone_damage.gd`). The undead takes double damage to the head.

### Spawner (`common/spawner/spawner.gd`)

| Variable | Purpose |
| --- | --- |
| `item` | Scene to spawn |
| `wait_time` | Seconds before the first spawn |
| `spawn_time`, `time_increment` | Seconds between spawns, and how much shorter it gets each time |
| `min_spawn_time`, `max_spawn_time` | Limits for the time between spawns |
| `max_items` | How many spawned items can exist at once |
| `spawn_range` | Random offset around the spawner |

### Ammo Refill Pickup (`common/utils/ammo_refill.gd`)

| Variable | Purpose |
| --- | --- |
| `pistol_ammo`, `assault_ammo`, `lmg_ammo`, … | Ammo in stock per type. **Interact** refills the player's reserve from it until it runs out |
| `outline_mesh` | Optional highlight mesh, shown while the player is in range |

### Vehicle (`resources/vehicle/vehicle.gd`)

| Group | Variables |
| --- | --- |
| **Engine** | `engine_force_value`, `max_rpm`, `brake_strength` |
| **Steering** | `steering_limit`, `steering_speed` |
| **Camera** | `camera_sensitivity`, `camera_pitch_min`, `camera_pitch_max` |
| **Audio** | `engine_audio`, `engine_min_pitch`, `engine_max_pitch`, `engine_max_speed` |
| **Visuals** | Door / outline meshes, `animation_player`, `get_in_animation` |
| **Damage** | `damage`: dealt to whatever the bumper hits while driving |

### Global Flags (`common/autoloads/global.gd`)

| Variable | Purpose |
| --- | --- |
| `debug_mode` | Shows each enemy's current state above it and prints aim changes |
| `in_vehicle` | True while driving. Blocks weapons and ammo refills |

---

## Extending the Template

- **New weapon:** Create an inherited scene from `common/weapon/weapon_base.tscn` and save it in `weapons/`. Set the exported variables, make the weapon mesh visible under `fps_demo_arms`, add the scene under `WeaponsManager` in `player/player.tscn`, and add it to `weapons_array`. Animation names in the arms model still use the spelling `assualt`.
- **New enemy:** Create an inherited scene from `common/enemy/enemy_base.tscn`. Use `enemies/undead.tscn` as the example for the model, hitboxes and AnimationTree.
- **New level:** Duplicate `world/test_level.tscn` or set **Main Scene** to your level; ensure the player, `InputManager` and HUD are set up as in `main.tscn`. Put the level under a `NavigationRegion3D` and bake it, or enemies can't find their way.
- **Collision layers:** Layer 1 is solid ground and walls, layer 2 is enemy hitboxes, and layer 3 stops bullets. Put solid props on layers 1 and 3, otherwise shots pass through them.
- **Render layers:** Check **Project → Project Settings → Layer Names → 3D Render** (e.g. weapon layer vs world) when adding cameras or culling masks.

---

## Version Notes

| Version | Notes |
| --- | --- |
| `v0.1` | Initial release. |
| `v0.2` | Upgraded to Godot 4.8, added player death and respawn, fixed gameplay bugs. |

**Upgrading from v0.1**

- Open the project with Godot 4.8 or newer.
- Misspelled files were renamed: `ammo_refil` is now `ammo_refill`, `assualt_rifle` is now `assault_rifle`, `assualt_burst` is now `assault_burst`. The weapon nodes on the player are now `AssaultRifle` and `AssaultBurstRifle`. Scene UIDs did not change, so scenes that reference these files keep working. Update any script that loads them by path.
- The spawner's `min_spawn_time` now defaults to `2.0` (was `10.0`), so spawners speed up over time down to that value. Set it to your `spawn_time` for a constant rate.

---

## License

- **Code:** [MIT License](LICENSE). You can use, edit, fork and sell it.
- **Assets made by bukkbeek** (3D models, FPS arms animations, textures, materials, VFX): [asset license](ASSETS_LICENSE.md). Use and edit them for free in any project, including games you sell. You may not resell the assets themselves.
- **Third-party files** (font, sounds, undead animations, Godot icon): these keep their own licenses. [CREDITS.md](CREDITS.md) lists them, and the sounds whose source is not confirmed.

---

## Credits

**Godot FPS Template** by [bukkbeek](https://bukkbeek.github.io)

| Contributor / Tool | Role |
| --- | --- |
| [bukkbeek](https://bukkbeek.github.io) | Project author, 3D assets, FPS arm animations, VFX |
| [EffectBlocks](https://bukkbeek.itch.io/effectblocks) | VFX library |
| [Pixabay](https://pixabay.com/) | Other sound effects (as far as I remember; not recorded per file) |
| [Kenney](https://kenney.nl/) | Metal footstep and empty-gun sounds (CC0) |
| [Mesh2Motion](https://mesh2motion.org/) | Undead character animations (CC0) |
| [Share Tech](https://fonts.google.com/specimen/Share+Tech) by Carrois Type Design | Font (SIL OFL 1.1) |

Per-file sources and licenses: [CREDITS.md](CREDITS.md)

