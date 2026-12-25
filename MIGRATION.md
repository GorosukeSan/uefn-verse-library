# From 0.6.0 to 0.7.0

These tags moved into the `TagKit` of their System. Where your code names one, add the `using`. A tag chosen in the editor (a tag field of a placed component) has to be chosen again. No component moved.

| Tag | Add |
|---|---|
| `player_ready_tag` | `using { Library.InputSystem.TagKit }` |
| `character_modified_tag`, `character_speed_modified_tag`, `character_jump_modified_tag`, `character_gravity_modified_tag`, `character_air_jumps_added_tag`, `character_dash_granted_tag`, `character_side_style_modified_tag`, `character_cling_granted_tag`, `custom_character_tag` | `using { Package.CharacterSystem.TagKit }` |
| `on_checkpoint_tag` | `using { Package.CheckpointSystem.TagKit }` |
| `hovering_tag` | `using { Package.HoverSystem.TagKit }` |
| `jetpack_boosting_tag` | `using { Package.JetpackSystem.TagKit }` |
| `pickup_effect_tag` | `using { Package.PickupSystem.TagKit }` |
| `sighted_tag` | `using { Package.SightSystem.TagKit }` |
| `spectating_tag` | `using { Package.SpectateSystem.TagKit }` |
| `swinging_tag`, `swing_anchored_tag`, `swing_pendulum_tag` | `using { Package.SwingSystem.TagKit }` |
| `in_volume_tag` | `using { Package.VolumeSystem.TagKit }` |

# From 0.5.0 to 0.6.0

The wiring moved. **A placed wiring component must be placed again**: UEFN identifies it by its module path. Copy its settings first. The same goes for `using`.

| 0.5.0 | 0.6.0 |
|---|---|
| `Impl.CheckpointSpawnWiring` | `Impl.CheckpointSystem.WireKit` |
| `Impl.GimmickCharacterWiring` | `Impl.GimmickSystem.WireKit` |
| `Impl.McpCharacterWiring`, `Impl.McpCountdownWiring`, `Impl.McpGameSequenceWiring`, `Impl.McpMoverWiring`, `Impl.McpPickupWiring`, `Impl.McpSpawnWiring` | `Impl.MCPSystem.WireKit` |
| `Impl.PickupCharacterWiring`, `Impl.PickupVolumeWiring` | `Impl.PickupSystem.WireKit` |
| `Impl.ScheduleSequenceWiring` | `Impl.ScheduleSystem.WireKit` |

- The six MCP toolsets are in one folder now. Keep `McpWireKitTooltip.verse` next to those you use.

# From 0.4.0 to 0.5.0

Nothing has to be placed again. Look at `character_camera_component`:

| 0.4.0 | 0.5.0 |
|---|---|
| `OrbitCollision`, `OrbitCollisionRadiusCm`, `OrbitMinDistanceCm` | gone. Turn `OrbitAvoidWalls` on: it is the engine's camera collision now, which has no minimum distance |
| `PushViewOverride(View)` | `PushFixedView(View)` |
| calling `PushViewOverride` every frame to follow the body | `PushFollowView(Rotation, DistanceCm)` once |
| `PushOtherCameraView()` | gone. Turn `CutToOtherCameras` on to cut instead of blending |

- There is no camera before the first round starts. A view pushed then is not shown.
- `round_watcher.IsInRound` can still fail for one frame when a new game starts with the number of the round that ended last. Wait a frame in your round start handler before you rely on it.

# From 0.3.0 to 0.4.0

**Needs UEFN v44.10.** On v43, stay on the tag `v0.3.0`.

- `pickup_effect_hud_component` moved from `Package.PickupSystem.WidgetKit` to `Package.PickupSystem`. A placed one has to be placed again; copy its settings first. In code, `using { Package.PickupSystem }` is enough.
- `character_camera_component` keeps its settings and does not need to be placed again. Look at the camera near walls once: the push away from collision is now done by the public modifier.
- `LandedEvent` no longer reports 0 for a landing that ends inside the last move. A reaction that filtered those out can drop the filter.

# From 0.2.0 to 0.3.0

The Systems moved into `Library`, `Package` and `Impl`, and most Kits are gone: their components are now directly in their System.

**Components that are already placed must be placed again.** UEFN identifies a component by its module path, and the paths changed. If a project already uses 0.2.0 and works, staying on the tag `v0.2.0` is a good choice.

## In your code

1. Put `Library.` or `Package.` in front of the System (table below).
2. Remove the Kit: `using { PlayerSystem.ConditionKit }` becomes `using { Library.PlayerSystem }`.

| 0.2.0 | 0.3.0 | Parts that became wiring |
|---|---|---|
| `AbilitySystem` | `Library.AbilitySystem` |  |
| `ActivationSystem` | `Library.ActivationSystem` |  |
| `CharacterSystem` | `Package.CharacterSystem` |  |
| `CheckpointSystem` | `Package.CheckpointSystem` | `Impl/CheckpointSpawnWiring` |
| `ConditionSystem` | `Library.ConditionSystem` |  |
| `CountdownSystem` | `Package.CountdownSystem` |  |
| `EnergySystem` | `Library.EnergySystem` |  |
| `FNDeviceSystem` | `Package.FNDeviceSystem` | `Impl/ScheduleSequenceWiring` |
| `GameSequenceSystem` | `Package.GameSequenceSystem` |  |
| `GravitySystem` | `Package.GravitySystem` |  |
| `GridSystem` | `Library.GridSystem` |  |
| `HoverSystem` | `Package.HoverSystem` |  |
| `InputSystem` | `Library.InputSystem` |  |
| `InteractSystem` | `Package.InteractSystem` |  |
| `ItemSystem` | `Library.ItemSystem` |  |
| `JetpackSystem` | `Package.JetpackSystem` |  |
| `LoadoutSystem` | `Package.LoadoutSystem` |  |
| `MCPSystem` | `Package.MCPSystem` | `Impl/McpCharacterWiring`, `Impl/McpCountdownWiring`, `Impl/McpGameSequenceWiring`, `Impl/McpMoverWiring`, `Impl/McpPickupWiring`, `Impl/McpSpawnWiring` |
| `ModeSystem` | `Package.ModeSystem` |  |
| `MovementSystem` | `Library.MovementSystem` |  |
| `MoverSystem` | `Package.MoverSystem` |  |
| `PickupSystem` | `Package.PickupSystem` |  |
| `PlayerSystem` | `Library.PlayerSystem` |  |
| `SceneGraphSystem` | `Library.SceneGraphSystem` |  |
| `ScheduleSystem` | `Package.ScheduleSystem` |  |
| `SpawnSystem` | `Package.SpawnSystem` |  |
| `SwingSystem` | `Package.SwingSystem` |  |
| `VolumeSystem` | `Package.VolumeSystem` |  |
| `WidgetSystem` | `Library.WidgetSystem` |  |

`CharacterSystem.CameraExperimentalKit` keeps its name: `Package.CharacterSystem.CameraExperimentalKit`.

## Pickups

`pickup_component` no longer detects touching. Add `pickup_on_surface_component` (custom characters) or `pickup_on_volume_component` (Fortnite characters) to every pickup.

## Renamed and removed

| 0.2.0 | 0.3.0 |
|---|---|
| `AwaitClick`, `AwaitChoice`, `AwaitButtonChoice`, `AwaitButtonGroupChoice` (widget_view) | `BindAction`, then `AwaitAction` / `AwaitActionNamed` / `ActionEvent` |
| `GetWaitingButtons`, `PressButton`, `InjectPointer`, `PointerFed` | `GetActions`, `PerformAction`, `SimulatePointer`, `SimulatedPointerEvent` |
| `widget_press_result`, `widget_button_info` | `widget_action_result`, `widget_action_info` |
| `player_widget_component.IsShown`, `SendToWidgetFor` | `IsActive`, `SendToWidgetsFor` |
| `pickup_filter_component.CanPick` | `AllowsPickup` |
| `character_motor_component`: `GetGroundEntity`, `GetClingSurface`, `GetSideStyleOverride`, `CanCling` | `FindGroundEntity`, `FindClingSurface`, `FindSideStyleOverride`, `IsClingGranted` |
| `character_walk_component.GetViewOverride` | `FindViewOverride` |
| `SetCrouching`, `SetHeightScale` | `PushCrouch(Scale)` (cancel it to stand up) |
| `character_camera_component`: `SetCutToOtherCameras`, `SetOrbitAvoidWallsPaused` | `PushOtherCameraView()` (gone again in 0.5.0) |
| `character_move_grant_component`: `GrantDash`, `GrantCling` | `GrantsDash`, `GrantsCling` (set them again on prefabs) |
| `character_cell_action.Boost`, `character_cell_grant_component.RefillOnLanding` | `Dash`, `Refills` (set them again on prefabs) |
| `character_cling_component`: `IsClinging`, `GetClingSurface`, `GetClingNormal` | ask `character_motor_component` |
| `mcp_widget_control_tag` | removed: every screen can be used from MCP |
| `McpWorldToMoveInput` | `character_walk_component.GetMoveInputToward` |
