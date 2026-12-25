# Changelog

Versions follow `vA.B.C` (A: breaking change, B: new feature that may require changes on your side, C: bug fix). During 0.x a B bump may also change default behavior; see MIGRATION.md.

## v0.7.0 — UEFN v44.10

**Breaking** for code that names these tags; [MIGRATION.md](MIGRATION.md) has the table.

- **Layout**: a tag that extends a tag of another System is in the `TagKit` of its own System. A tag a System defines anew stays directly in it. Names and behavior are unchanged.

## v0.6.0 — UEFN v44.10

**Breaking** for the wiring; [MIGRATION.md](MIGRATION.md) has the table.

- **Layout**: only Systems sit directly under `Impl`. The wiring moved from `Impl/<A><B>Wiring` to `Impl/<Name>System/WireKit`, where `<Name>` is the package the component is named after. The components and their settings are unchanged.
- The READMEs no longer call the camera API and `Character.Move` experimental: on v44.10 they are not.

## v0.5.0 — UEFN v44.10

**Breaking** for code and settings of `character_camera_component`; [MIGRATION.md](MIGRATION.md) has the table.

- **CharacterSystem**: `character_camera_component` leaves the camera to the engine's modifiers. `OrbitAvoidWalls` uses the engine's camera collision instead of writing the distance from Verse every frame, and is the only wall setting left. `PushFixedView` and `PushFollowView` replace `PushViewOverride`. The camera is made after a round has started and removed when it ends.
- `character_input_mapping_component` adds its mappings again at the start of every round.
- **ActivationSystem**: `round_watcher.IsInRound` no longer succeeds between two rounds when the watcher was started there.
- **PlayerSystem**: `player_manager_component` listens to the playspace again at the start of every round, and catches up with whoever joined or left meanwhile.
- **WidgetSystem**: `hud_hide_component` hides the standard HUD again at the start of every round.

## v0.4.0 — UEFN v44.10

**Needs UEFN v44.10.** Stay on `v0.3.0` for v43.

- **New package `DaySkySystem`**: the look of a sky as values (`day_sky_look`), written to a Day Sequence Device with `ShowLook`.
- **CharacterSystem**: `character_camera_component` uses the public camera modifiers (attach, boom arm, collision push); the orbit modifier it used is no longer public. `LandedEvent` and `GetLastLandingSpeed` give the right speed when the last move ran into the floor (they could say 0).
- **PickupSystem**: `pickup_effect_hud_component` and `pickup_effect_hud_style` are directly in the System, so a game can name them (**breaking**: a placed component has to be placed again).
- `pickup_on_surface_component` starts in step with the pickup when the pickup begins hidden.
- `reticle_hud_component` builds in UEFN (a type alias from a later file is not usable in a field).

## v0.3.0 — UEFN v43.00

**Breaking: the library is now a foundation plus packages.** Folders and module paths changed; [MIGRATION.md](MIGRATION.md) has the table.

- **Layout**: `VerseCode/Library` (foundation, 12 Systems), `VerseCode/Package` (23 features to pick from) and `VerseCode/Impl` (your game and the wiring). Packages no longer refer to each other: what connected two of them is now a small wiring folder in `Impl`.
- Public components, events and functions are directly in their System. The Kits that are left are internal.
- **New packages**
  - `GimmickSystem`: crumbling platform, switch, keys and locks, spinning decoration.
  - `ProjectileSystem`: projectiles with falling, drag, curve, homing and damage, and a launcher.
  - `SightSystem`: which players are being aimed at.
  - `SpectateSystem`: watching through placed cameras without being eliminated.
  - `CollectionSystem`: things a player unlocks one by one.
- **New in the foundation**: `SessionSystem` (is this an edit session, a playtest or the published island), math helpers, `entity_keep_children_component`, `SetMeshesEnabled`.
- **CharacterSystem**: crouch, rope swing, wall slide, a perspective camera, and an up direction that can be turned (`PushUpDirection`). `GetInheritedVelocity` and `GetClingNormal` return world space.
- **WidgetSystem**: buttons are named actions (`BindAction`, `AwaitAction`), `reticle_hud_component`, `hold_gauge_hud_component`, `hud_notice`.
- **PickupSystem**: `pickup_hold_component`, `pickup_component.AvailableChangedEvent`. `pickup_component` no longer detects touching by itself.
- **MCPSystem**: every screen can be used without an opt-in component.

## v0.2.0 (2026-11-09) — UEFN v43.00
- **English only.** Every comment, editor tooltip, log message and README in the library is now in English (the repository used to be in Japanese). No identifiers or logic changed for this.
- **CharacterSystem** (see the "Migration notes (2026-11-09, …)" sections in `CharacterSystem/README.md`):
  - New Kits: `CellKit` (action cells shared by air jump / boost / wall kick), `ClingKit` (clinging to and crawling on walls and ceilings), `LookKit` (squash and stretch), `CameraExperimentalKit` (`player_orbit_camera`).
  - Side-input style (`character_side_style`: Turn / Strafe / TankTurn / toggle).
  - Feel changes with new defaults: fall gravity, ground snap, step-up, corner correction, turn-around, apex hang, air control split into acceleration / braking / turn-around, momentum kept in the air, riding moving floors rebuilt (ground sweep, inherited velocity), wall sticking fixed, dash rebuilt (speed, end speed, gravity scale, direction). Each note lists the values that restore the previous behavior.
  - Enumerators were appended: `character_action` gained `WallKicked`, `ClingStart`, `ClingEnd`; `character_motor_state` gained `Clinging`. Code that `case`s over every value without `_` must add them.
  - Fixed the two type errors listed as known issues in v0.1.0 (`MotorLedgeAssistToolTip`, `Distance` ambiguity in `CharacterMotorComponent.verse`).
- **PickupSystem**: `pickup_effect_stack_mode.Tier` (`MaxTier`, `GetTier`, `RaiseTier`, `TierChangedEvent`), persistent effects (`GrantPersistentPickupEffect`, `pickup_effect_grant_component.Persistent`), effects end when a part inside sends `activation_finished_event`. `case`s over `pickup_effect_stack_mode` must add `Tier`.
- **WidgetSystem**: `CardKit` (card views, buttons, grids, skins), `MenuKit/card_menu_component`, `PointerKit` (screen projection, pointer injection), `MarkerKit` (screen markers), `widget_view.AwaitButtonChoice`, text styles and panels on `text_hud_component`.
- **InputSystem**: `InputMappingLease` (leasing input mappings such as touch). **ActivationSystem**: `activation_finished_event`.
- **MCPSystem**: `widget.pointer` tool (114 tools in 13 toolsets); the tool table in the README is generated from the English tool descriptions; `CharacterKit` updated for the new enumerators.
- Removed: `MCPSystem/README.ja.md` (the repository is English only).

## v0.1.0 (2026-11-09) — UEFN v43.00
- First release (still being organized; the public API may change during 0.x).
- Known issues (real errors reported by the standalone type checker; not yet confirmed in a UEFN build):
  - `CharacterSystem/CharacterMotorComponent.verse`: `MotorLedgeAssistToolTip` is undefined (missing from TooltipKit).
  - `CharacterSystem/CharacterMotorComponent.verse`: `Distance` inside `StopDistance` is ambiguous with `Distance` from `/Verse.org/SpatialMath` (V3532 / V3588).
