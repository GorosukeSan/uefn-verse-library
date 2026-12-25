# SpectateSystem

Lets players watch the game without being eliminated in Fortnite. While a player spectates, their character is hidden and held in place, and they look through the cameras you placed, one at a time.

## Setup (placement)

| component | Where to place | What it does |
|---|---|---|
| `spectate_component` | One per scope | Starts and ends spectating, and moves between the cameras |
| `spectate_camera_component` | Entities below it, one per camera | One camera: an orbit, fixed point or fixed angle camera device |

```
Spectate (spectate_component, NextInput / PreviousInput / ExitInput = input_trigger_device)
├ Overview (spectate_camera_component, Orbit = ..., Order 0)
└ Goal (spectate_camera_component, FixedPoint = ..., Order 1)
```

- Start: `Start(Agent)` from your code, or an activation signal that tells who triggered it (`activated_by_agent_event`).
- End: `Stop(Agent)`, or the deactivation signal (ends it for everyone).
- `ExitInput` only fires `ExitRequestedEvent`. Decide in your code what leaving means (back to a lobby, back to the game), then call `Stop`.

## Settings (@editable)
- `spectate_camera_component.Order : int = 0` — Place in the cycle. Lower comes first
- `spectate_camera_component.Orbit : ?gameplay_camera_orbit_device = false` — Orbit camera device (the spectator can turn it)
- `spectate_camera_component.FixedPoint : ?gameplay_camera_fixed_point_device = false` — Fixed point camera device
- `spectate_camera_component.FixedAngle : ?gameplay_camera_fixed_angle_device = false` — Fixed angle camera device
- `spectate_component.NextInput : ?input_trigger_device = false` — Input trigger a spectator presses for the next camera
- `spectate_component.PreviousInput : ?input_trigger_device = false` — Input trigger a spectator presses for the previous camera
- `spectate_component.ExitInput : ?input_trigger_device = false` — Input trigger a spectator presses to ask to leave (ExitRequestedEvent). What happens then is up to the game

## Events
- `spectate_component.ChangedEvent : listenable(tuple(agent, logic))` — (player, true = started / false = stopped or left the game)
- `spectate_component.ExitRequestedEvent : listenable(agent)`

## Tags

To name `spectating_tag` in code, add `using { Package.SpectateSystem.TagKit }`.
- `spectating_tag` (subclass of `player_state_tag`): on the player while they spectate.

## Public API
```verse
spectate_component: Start(Agent), Stop(Agent), StopAll(), ShowNext(Agent), ShowPrevious(Agent)
                    IsSpectating[Agent], GetSpectators():[]agent, FindCamera[Agent]
spectate_camera_component: AddTo(Agent), RemoveFrom(Agent)
```

## Requirements and caveats
- Camera devices: turn off adding to players on start and removing on elimination.
- The cameras are looked up when the first spectator starts. Cameras added while someone is watching are used from the next time on.
- A character that respawns while its player spectates is not hidden again. Respawn it after `Stop`.
- This package uses Creative devices, because the cameras of Scene Graph are still experimental.
- ⚠ Unverified: this package has been type checked but not yet run in a session in this form.

## Verifying
- `_Test/SpectateSystemTest` (`spectate_system_test_component`): starting, cycling and ending with the first player.
- By hand: place two camera devices and check the picture, the inputs and that the character is back after `Stop`.
