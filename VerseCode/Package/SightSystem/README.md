# SightSystem

Finds the players that someone is aiming at: "you are being watched" warnings, things that freeze while looked at, hide-and-seek.

## Setup (placement)

| component | Where to place | What it does |
|---|---|---|
| `sight_component` | One for each pair of sides | Checks who of `Targets` some member of `Viewers` is aiming at, and notifies when that changes |

```
Area
├ Player management (player_manager_component)
├ Seekers (player_group_component)
├ Hiders (player_group_component)
└ Sight (sight_component, Viewers = Seekers, Targets = Hiders)
```
With both sides empty, everyone looks at everyone else.

## Settings (@editable)
- `sight_component.Viewers : ?entity = false` — Entity with the player_group_component of those who look. Everyone when empty
- `sight_component.Targets : ?entity = false` — Entity with the player_group_component of those who can be looked at. Everyone when empty
- `sight_component.LookCm : float = 250.0` — How close the line of sight must pass to a target (cm)
- `sight_component.RangeCm : float = 0.0` — Targets farther away than this are never aimed at (cm). 0 has no limit
- `sight_component.CheckSeconds : float = 0.0` — Seconds between checks. 0 checks every frame

## Events
- `sight_component.SightedChangedEvent : listenable(tuple(agent, logic))` — (player, true = someone started aiming at them / false = nobody does any more)
- `sight_changed_event` (scene_event, SendUp): `Sight`, `Agent`, `Sighted`

## Tags

To name `sighted_tag` in code, add `using { Package.SightSystem.TagKit }`.
- `sighted_tag` (subclass of `player_state_tag`): on the player while they are aimed at. Other parts check `Agent.HasPlayerTag[sighted_tag]`.

## Public API
```verse
sight_component: IsSighted[Agent], GetSighted():[]agent
IsLookingAt<public>(Eye:vector3, Direction:vector3, Position:vector3, LookCm:float)<decides><transacts>:void
```

## Requirements and caveats
- Walls do not block the line of sight.
- The check compares every viewer with every target. Raise `CheckSeconds` when both sides are large.
- The line starts at the viewer's body, not at the camera behind it.
- ⚠ Unverified: this package has been type checked but not yet run in a session in this form.

## Verifying
- `_Test/SightSystemTest` (`sight_system_test_component`): the aiming test with fixed positions, without a player.
- By hand, with two players: aim at the other player and away again; `SightedChangedEvent` fires once each time.
