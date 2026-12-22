# ProjectileSystem

Things that fly and hit: balls, arrows, missiles. `projectile_component` only flies and reports what it touches. How it flies and what a hit does are separate components on the same prefab.

## Setup (placement)

| component | Where to place | What it does |
|---|---|---|
| `projectile_component` | Root of the projectile prefab, with `keyframed_movement_component` and the meshes | Flies, falls, reports hits and ends |
| `projectile_drag_component` | Same entity (optional) | Slows it down |
| `projectile_curve_component` | Same entity (optional) | Turns it sideways (a curve ball) |
| `projectile_homing_component` | Same entity (optional) | Follows a target: `Pull` (helped along) or `Face` (a missile) |
| `projectile_damage_component` | Same entity (optional) | Damages the Fortnite characters it hits |
| `projectile_launcher_component` | An entity at the muzzle | Fires `Prefab` along its forward direction on the activation signal |

```
Projectile prefab
├ root: keyframed_movement_component, mesh, projectile_component, projectile_damage_component
└ Burst: particle system + enable_on_activation_component     # activated when the projectile ends

Trap
└ Muzzle (projectile_launcher_component, Prefab = ...)
```

To fire from your own code, create the prefab, set its transform and call `Launch(projectile_shot{SpeedCmPerSecond := 3000.0, Shooter := option{Agent}})`.

To react to a hit:
- on the firing side: `HitEvent` of the projectile (`FiredEvent` of the launcher gives you the projectile);
- on the side that was hit: `projectile_hit_event` in `OnReceive`, without knowing who fired.

## Settings (@editable)
- `projectile_component.HitBoxCm : vector3 = vector3{Forward := 100.0, Left := 50.0, Up := 50.0}` — Half size of the hit box (cm). Not changed by the scale of the entity
- `projectile_component.GravityCmPerSecondSquared : float = 980.0` — How fast it starts to fall (cm per second, per second). 0 flies straight
- `projectile_component.LifetimeSeconds : float = 10.0` — Seconds after which it ends on its own
- `projectile_component.PopOnHit : logic = true` — When on, it ends on the first hit. When off, it goes through and hits each thing once
- `projectile_component.LingerSeconds : float = 2.0` — Seconds the hidden entity stays after the end, so that effects on its children can finish
- `projectile_drag_component.SlowCmPerSecondSquared : float = 600.0` — Speed lost every second (cm per second)
- `projectile_curve_component.TurnDegreesPerSecond : float = 45.0` — Degrees turned per second around the vertical axis. The sign chooses the side
- `projectile_homing_component.Style : projectile_homing_style = projectile_homing_style.Pull` — How it follows the target
- `projectile_homing_component.PullCmPerSecond : float = 750.0` — Highest sideways speed toward the target (cm per second). Used only when Style is Pull
- `projectile_homing_component.StopFacingCm : float = 500.0` — Closer than this it no longer turns, so it can be dodged (cm). Used only when Style is Face
- `projectile_homing_component.SeekNearestPlayer : logic = true` — When on, a shot without a Target follows the nearest player other than the shooter
- `projectile_damage_component.Amount : float = 20.0` — Damage of one hit
- `projectile_launcher_component.Prefab : concrete_subtype(entity)` — Projectile prefab (projectile_component and keyframed_movement_component on its root)
- `projectile_launcher_component.SpeedCmPerSecond : float = 3000.0` — Forward speed at the start (cm per second)
- `projectile_launcher_component.Target : ?entity = false` — What the projectile follows, if it has projectile_homing_component

## Events
- `projectile_component.StepEvent : listenable(float)` — every frame before it moves. Change the speed or call `AddSteer` here to write a flight part of your own
- `projectile_component.HitEvent : listenable(entity)`, `PoppedEvent : listenable(tuple())`
- `projectile_launcher_component.FiredEvent : listenable(projectile_component)`
- `projectile_hit_event` (scene_event, SendDown from the entity that was hit): `Projectile`, `Shooter`
- At the end the projectile sends `activated_event` to its children.

## Tags
- `projectile_ignored_tag`: put it on entities a projectile flies through (trigger volumes, decorations, the launcher itself).

## Public API
```verse
projectile_shot: SpeedCmPerSecond, Shooter:?agent, Target:?entity
projectile_component: Launch(Shot), Pop(), IsPopped[], FindShot[], GetSpeed(), SetSpeed(Speed), AddSteer(Push), FaceAlong(Direction)
projectile_launcher_component: Fire(Shooter:?agent):?projectile_component
```

## Requirements and caveats
- Hits are looked up once per frame with an overlap box. Make `HitBoxCm.Forward` long enough for the speed, or a fast projectile passes through thin things.
- It never hits its shooter or another projectile, and hits each entity once.
- `projectile_homing_component` needs `player_manager_component` in the scope to find the nearest player.
- ⚠ Unverified: this package has been type checked but not yet run in a session in this form.

## Verifying
- `_Test/ProjectileSystemTest` (`projectile_system_test_component`): distance, falling, drag, homing and lifetime, without a player.
- By hand: fire at a player (damage, the shooter's name in the feed) and at a wall (it ends on the wall).
