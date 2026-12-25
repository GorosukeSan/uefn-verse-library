# UEFN Verse Library: Scene Graph building blocks

Verse building blocks for UEFN (Fortnite Creative) Scene Graph (entity / component): a small foundation, and packages you pick one by one. Targets UEFN **v44.10** or later (use `v0.3.0` for v43).

- Version: **0.6.0** ([CHANGELOG.md](CHANGELOG.md))
- Coming from 0.2.0? The folders and module paths changed: see [MIGRATION.md](MIGRATION.md).

> This is an **unofficial** project. It is not affiliated with or endorsed by Epic Games (Verse, Unreal Engine, UEFN and Fortnite are the property of Epic Games).

## Layout

```
VerseCode/
├ Library/    the foundation. Install all of it
├ Package/    features. Pick the ones you want
├ Impl/       your game, and the wiring between packages
├ _Test/      in-editor tests (optional)
└ _Samples/   examples to place and try (optional)
```

`Impl` uses `Package` and `Library`, `Package` uses `Library`, and packages never use each other. The reasons and the coding rules are in [DESIGN.md](DESIGN.md).

## Packages

| Package | What it does |
|---|---|
| [CharacterSystem](VerseCode/Package/CharacterSystem/README.md) | Custom characters: own physics, walk, jump, dash, crouch, cling, swing, buffs, surfaces to touch and ride |
| [CheckpointSystem](VerseCode/Package/CheckpointSystem/README.md) | Platforms that remember who stands on them and who reached them last |
| [CollectionSystem](VerseCode/Package/CollectionSystem/README.md) | Things a player unlocks one by one and looks at later |
| [CountdownSystem](VerseCode/Package/CountdownSystem/README.md) | Countdowns with notifications |
| [DaySkySystem](VerseCode/Package/DaySkySystem/README.md) | The look of a sky as values, written to a Day Sequence Device |
| [FNDeviceSystem](VerseCode/Package/FNDeviceSystem/README.md) | Bridges to Creative devices (triggers, score, classes, end game, audio, cinematics) |
| [GameSequenceSystem](VerseCode/Package/GameSequenceSystem/README.md) | The flow of a game as nodes and transitions |
| [GimmickSystem](VerseCode/Package/GimmickSystem/README.md) | Crumbling platforms, switches, keys and locks, spinning decorations |
| [GravitySystem](VerseCode/Package/GravitySystem/README.md) | Gravity wells, and an ability that places one |
| [HoverSystem](VerseCode/Package/HoverSystem/README.md) | Hover ability |
| [InteractSystem](VerseCode/Package/InteractSystem/README.md) | Things you press to use |
| [JetpackSystem](VerseCode/Package/JetpackSystem/README.md) | Jetpack ability |
| [LoadoutSystem](VerseCode/Package/LoadoutSystem/README.md) | One player's set of parts, created per player from a prefab |
| [MCPSystem](VerseCode/Package/MCPSystem/README.md) | Commands from MCP (outside the editor) to the running session |
| [ModeSystem](VerseCode/Package/ModeSystem/README.md) | Choosing a mode, by condition or by vote |
| [MoverSystem](VerseCode/Package/MoverSystem/README.md) | Moving things along routes and curves |
| [PickupSystem](VerseCode/Package/PickupSystem/README.md) | Pickups and the effects they give |
| [ProjectileSystem](VerseCode/Package/ProjectileSystem/README.md) | Things that fly and hit: falling, drag, curve, homing, damage |
| [ScheduleSystem](VerseCode/Package/ScheduleSystem/README.md) | Things that happen at real-world times |
| [SightSystem](VerseCode/Package/SightSystem/README.md) | Who is being aimed at |
| [SpawnSystem](VerseCode/Package/SpawnSystem/README.md) | Spawning prefabs, at places or continuously in a band |
| [SpectateSystem](VerseCode/Package/SpectateSystem/README.md) | Watching through placed cameras without being eliminated |
| [SwingSystem](VerseCode/Package/SwingSystem/README.md) | Rope swing ability for Fortnite characters |
| [VolumeSystem](VerseCode/Package/VolumeSystem/README.md) | Players entering and leaving a volume |

The foundation (players, signals, conditions, widgets, input, abilities, items, ...) is listed in [Library/README.md](VerseCode/Library/README.md), and the wiring in [Impl/README.md](VerseCode/Impl/README.md).

## Installation

1. In your UEFN project, make the folder `Content/VerseCode` and copy into it: `VerseCodeModules.verse`, `Library/`, `Package/PackageModules.verse`, `Impl/ImplModules.verse`.
2. Copy the packages you want into `Content/VerseCode/Package/`.
3. If you use two packages that work together, copy their wiring from `Impl/<Name>System/WireKit/`, with that System's `<Name>SystemKits.verse`. [Impl/README.md](VerseCode/Impl/README.md) lists the files.
4. Build Verse, then attach the components to your entities. Each package's `README.md` shows where they go.

To take everything, copy the whole `VerseCode/` folder. UEFN limits how many files a project may contain, so a large project should take only what it needs.

Write your own code in `Content/VerseCode/Impl/` and refer to the parts like this:

```verse
using { Library.PlayerSystem }
using { Package.CountdownSystem }
```

Some folders still have a name ending in `ExperimentalKit`. On UEFN v44.10 the APIs they use are no longer `@experimental`; the names stay so that placed components stay valid.

## Status

- This is a 0.x version: the public API may still change.
- `⚠ Unverified` in a comment or README marks behavior that has not been confirmed in UEFN.
- GimmickSystem, ProjectileSystem, SightSystem and SpectateSystem are new: they are type checked, but have not been run in a session in this form.

## Versioning

Versions follow `vA.B.C` (git tags use the same form): A for breaking changes, B for new features, C for fixes. During 0.x, B may also contain breaking changes.

## License

[MIT License](LICENSE). Verse, Unreal Engine, UEFN and Fortnite are trademarks or registered trademarks of Epic Games, Inc.
