# Impl

Your game goes here, together with the wiring between packages. The folders that come with the repository are wiring only: keep those whose packages you use and delete the rest.

| Folder | Packages | What it connects |
|---|---|---|
| `CheckpointSpawnWiring` | Checkpoint + Spawn | `checkpoint_factory_component`: the spawner makes checkpoints |
| `GimmickCharacterWiring` | Character + Gimmick | `gimmick_on_surface_component`: custom characters use gimmicks by touching them |
| `McpCharacterWiring` | Character + MCP | MCP toolset for the package |
| `McpCountdownWiring` | Countdown + MCP | MCP toolset for the package |
| `McpGameSequenceWiring` | GameSequence + MCP | MCP toolset for the package |
| `McpMoverWiring` | MCP + Mover | MCP toolset for the package |
| `McpPickupWiring` | MCP + Pickup | MCP toolset for the package |
| `McpSpawnWiring` | MCP + Spawn | MCP toolset for the package |
| `PickupCharacterWiring` | Character + Pickup | `pickup_on_surface_component`: custom characters pick things up |
| `PickupVolumeWiring` | Pickup + Volume | `pickup_on_volume_component`: Fortnite characters pick things up |
| `ScheduleSequenceWiring` | Schedule | `schedule_sequence_component`: plays a Cinematic Sequence device during a schedule |
