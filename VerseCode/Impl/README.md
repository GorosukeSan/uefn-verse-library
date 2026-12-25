# Impl

Your game goes here, together with the wiring between packages. Only Systems sit directly under `Impl`. The wiring is in the `WireKit` of the System its components are named after. Keep the files whose packages you use and delete the rest.

| Folder | File | Packages | What it connects |
|---|---|---|---|
| `CheckpointSystem/WireKit` | `CheckpointFactoryComponent.verse` | Checkpoint + Spawn | `checkpoint_factory_component`: the spawner makes checkpoints |
| `GimmickSystem/WireKit` | `GimmickOnSurfaceComponent.verse` | Gimmick + Character | `gimmick_on_surface_component`: custom characters use gimmicks by touching them |
| `MCPSystem/WireKit` | `McpCharacterToolset.verse` | MCP + Character | MCP toolset for the package |
| `MCPSystem/WireKit` | `McpCountdownToolset.verse` | MCP + Countdown | MCP toolset for the package |
| `MCPSystem/WireKit` | `McpFlowToolset.verse` | MCP + GameSequence | MCP toolset for the package |
| `MCPSystem/WireKit` | `McpMoverToolset.verse` | MCP + Mover | MCP toolset for the package |
| `MCPSystem/WireKit` | `McpPickupToolset.verse` | MCP + Pickup | MCP toolset for the package |
| `MCPSystem/WireKit` | `McpSpawnToolset.verse` | MCP + Spawn | MCP toolset for the package |
| `PickupSystem/WireKit` | `PickupOnSurfaceComponent.verse` | Pickup + Character | `pickup_on_surface_component`: custom characters pick things up |
| `PickupSystem/WireKit` | `PickupOnVolumeComponent.verse` | Pickup + Volume | `pickup_on_volume_component`: Fortnite characters pick things up |
| `ScheduleSystem/WireKit` | `ScheduleSequenceComponent.verse` | Schedule | `schedule_sequence_component`: plays a Cinematic Sequence device during a schedule |

- `MCPSystem/WireKit/McpWireKitTooltip.verse` is shared by the toolsets: keep it while you use any of them.
- When a `WireKit` becomes empty, delete its System folder and the line in `ImplModules.verse`, unless the System has code of your own.
