# GimmickSystem

Stage gimmicks that are driven by the activation signal: a platform that crumbles, a switch, keys and locks, and a part that spins and bobs. None of them knows who or what activates it, so they work with a button, a volume, a custom character or your own code.

## Setup (placement)

| component | Where to place | What it does |
|---|---|---|
| `gimmick_crumble_component` | The platform's entity (with its meshes) | Vanishes `DelaySeconds` after the activation signal and comes back after `RespawnSeconds` |
| `gimmick_switch_component` | The switch's entity | Sends the activation signal to `Targets` when pressed and the deactivation signal when released (`Mode`: `Once` / `Toggle` / `Timed`) |
| `gimmick_key_ring_component` | One per scope, on the root of the stage | Counts the keys of each player |
| `gimmick_key_component` | The key's entity | Gives one key to whoever activates it and disappears |
| `gimmick_lock_component` | The locked block's entity | Takes `KeysNeeded` keys from whoever activates it, disappears and activates `Targets` |
| `gimmick_spin_bob_component` | The entity that holds the mesh | Turns and bobs in place |

```
Stage (gimmick_key_ring_component)
├ Switch (gimmick_switch_component, Targets = Lift)
├ Key (gimmick_key_component)
│ └ Look (mesh + gimmick_spin_bob_component)
└ Gate (mesh + gimmick_lock_component)
```

What activates a gimmick:
- A Fortnite character: `interact_trigger_component` (InteractSystem) or `volume_activation_component` (VolumeSystem) with the gimmick in its `Targets`.
- A custom character (CharacterSystem): add `character_surface_component` and `gimmick_on_surface_component` (`Impl/GimmickCharacterWiring`) to the gimmick's entity.
- Your code: `GimmickEntity.SendActivatedBy(Agent)`. Keys and locks need a signal that tells who triggered it.

To restart a stage, call `StageEntity.ResetGimmicks()`: every gimmick below it returns to its initial state.

## Settings (@editable)
- `gimmick_crumble_component.DelaySeconds : float = 0.6` — Seconds from the activation until it vanishes
- `gimmick_crumble_component.RespawnSeconds : float = 3.0` — Seconds from vanishing until it comes back
- `gimmick_switch_component.Targets : []entity = array{}` — Entities that receive the signals (they and their descendants). Not this entity or its descendants
- `gimmick_switch_component.Mode : gimmick_switch_mode = gimmick_switch_mode.Once` — How the switch goes back up
- `gimmick_switch_component.HoldSeconds : float = 5.0` — Seconds it stays pressed. Used only when Mode is Timed
- `gimmick_lock_component.KeysNeeded : int = 1` — How many keys it takes to open
- `gimmick_lock_component.Targets : []entity = array{}` — Entities that receive the activation signal when it opens (optional). Not this entity or its descendants
- `gimmick_spin_bob_component.SpinDegreesPerSecond : float = 90.0` — Degrees turned per second. 0 does not turn
- `gimmick_spin_bob_component.BobHeightCm : float = 0.0` — How far it moves up and down from its place (cm). 0 does not bob
- `gimmick_spin_bob_component.BobSeconds : float = 2.0` — Seconds for one up-and-down cycle

## Events
- `gimmick_crumble_component.CrumbledEvent` / `RestoredEvent`
- `gimmick_switch_component.PressedEvent : listenable(?agent)` / `ReleasedEvent`
- `gimmick_key_ring_component.CountChangedEvent : listenable(tuple(agent, int))` (player, new count): subscribe to it to show the count on screen
- `gimmick_key_component.TakenEvent : listenable(agent)`
- `gimmick_lock_component.OpenedEvent : listenable(agent)` / `ClosedEvent`
- `gimmick_presence_changed_event` (scene_event, SendDown from the gimmick's entity): `Sender`, `Touchable`. For parts that must follow a gimmick that appears and disappears
- Received: `activated_event` / `activated_by_agent_event`, `gimmick_reset_event`

## Public API
```verse
(InEntity:entity).ResetGimmicks<public>():void
(InEntity:entity).SetGimmickPresence<public>(Visible:logic, Solid:logic, Touchable:logic):void   # for gimmicks of your own

gimmick_crumble_component: Trigger(), Reset(), IsCrumbling[]
gimmick_switch_component: Press(By:?agent), Release(), IsPressed[]
gimmick_key_ring_component: GetCount(Agent), AddKeys(Agent, Amount), TryUseKeys(Agent, Amount):logic, ClearAll()
gimmick_key_component: Take(Agent), Reset(), IsTaken[]
gimmick_lock_component: TryOpen(Agent):logic, Close(), IsOpened[]
gimmick_spin_bob_component: SetActive(Value)
```

## Requirements and caveats
- A gimmick shows and hides every mesh below its entity too. Do not put one gimmick below another that disappears.
- Do not put `Targets` of a switch or a lock below its own entity: the signal that presses it already reaches everything below it.
- Keys are counted for the stage only. Nothing is saved.
- ⚠ Unverified: whether a disabled mesh with `Collidable` off is always ignored by sweep queries. If a vanished platform still stops something, `SetGimmickPresence` is the one place to change.
- ⚠ Unverified: this package has been type checked but not yet run in a session.

## Verifying
- `_Test/GimmickSystemTest` (`gimmick_system_test_component`): crumble, switch and spin, without a player.
- By hand: activate a lock without a key (nothing happens), take a key, activate the lock again (it opens), call `ResetGimmicks` (both are back and the count is 0).
