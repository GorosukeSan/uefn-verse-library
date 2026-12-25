# Design rules

## Three layers

| Folder | What goes in | May refer to |
|---|---|---|
| `Library/` | The foundation. Installed as a whole | `Library` |
| `Package/` | Features you pick one by one | `Library` |
| `Impl/` | Your game, and the wiring between packages | `Library`, `Package` |

- **Packages never refer to each other.** That is what lets you take one and leave the rest, replace one, or delete one without touching the others.
- When two packages must work together, a small component in `Impl/<Name>System/WireKit/` connects them, where `<Name>` is the package the component is named after (`pickup_on_surface_component` is in `Impl/PickupSystem/WireKit/`). Only Systems sit directly under `Impl`. Install a component only when you use both packages.
- Before wiring in code, see whether a signal is enough: a part sends `activated_event` to its `Targets`, and the receiver does not know who sent it (ActivationSystem).

## Folders of a System

- `<Name>System/`: one mechanism. Everything others may use, inherit or name is directly in this folder.
- `<Name>System/<Name>Kit/`: internal. Either the connection to the Library System of that name (`WidgetKit`) or a piece of internal logic. Kits are one level deep, and are not `<public>`: you place their components in the editor, but code outside the System does not name them. One exception is `<public>`: `CameraExperimentalKit` of CharacterSystem. `TooltipKit` holds the descriptions shown in the editor.
- `<Name>System/README.md`: how to use it.
- Where a type goes: what a System defines anew sits directly in it. What extends a type of another System goes in a Kit named after what it is. For tags: a tag that extends only the engine's `tag` is directly in the System; one that extends a tag of another System, with its own subclasses, is in `TagKit` (`hovering_tag` extends `player_state_tag` of PlayerSystem, so it is in `HoverSystem/TagKit`).
  `TagKit` is `<public>`, because other code names the tags.
- `<Name>System/WireKit/` (in `Impl`): the components of that System that connect it to another package.
- `...ExperimentalKit/`: the only place where `@experimental` APIs are used. An island that uses them cannot be published, so these folders can be deleted.
- `Library/LibraryModules.verse`, `Package/PackageModules.verse` and `Impl/ImplModules.verse` make the Systems `<public>`. A new System adds a line there.
- File names are unique in the whole tree. A System name is unique within its layer: `Impl/PickupSystem` holds the wiring of `Package/PickupSystem`.

## Rules for the code

### Compose by attaching and removing components instead of inheriting
- Components are normally concrete `class<final_super>(component)`. Settings are `@editable`.
- Separate "what it does" from "when, to whom, in which situation" into different components. Example: an ability (`AbilitySystem`) is an `ability_component` subclass that holds only its contents; how it is granted is chosen by `ability_grant_players` / `ability_grant_item` / `ability_grant_condition` on the same entity. The contents component knows nothing about how it is granted.
- Inheritance is allowed only to "have exactly one piece of content written" (one step: abstract base → concrete). Never build chains like abstract → abstract → concrete. Avoid writing the flow in the base and having subclasses fill many holes (protected hooks); use event subscriptions or another component on the same entity instead.
- Do not use the "implement an interface to receive" (listener) form. Pass a callback (function) or a `listenable`.
- For per-player processing, the component holds a `player_view_set` (PlayerSystem) and creates views of ordinary components under the slot (no base class inheritance).
- Parts placed under a player's slot (inside a LoadoutSystem loadout, etc.) "have an owner". Parts for which `Entity.FindOwningPlayer[]` succeeds affect only the owner, not everyone (ability grants, widgets, attached things, items, the standard HUD, custom characters). New parts follow the same rule.

### Public events have the same shape as Epic's standard components
- State changes are `XxxEventInternal<private><final>:event(t)` + `XxxEvent<public><final>:listenable(t) = MakeProxyListenable(XxxEventInternal)`. They cannot be signaled from outside.
- For delivery within the entity tree, also send `scene_event` subclasses. Names: something happened = past tense (`*_reached_event`), a change = `*_changed_event`, a request = `*_request_event`. Fields carry the sender (component or entity), and a player is held as `Agent:agent`. Above the type, write "direction, sender, receivers, whether it is consumed".
- Sender field name: the sending component, as its concrete type, placed first among the fields and named by its role (the noun from the type name without `_component` and the System prefix: `player_group_component` → `Group`, `countdown_component` → `Countdown`). Events sent from an ability (`*_ability_component`) use `Ability`. When the role name clashes with another field, use the whole type name without `_component` (`player_ready_component` → `PlayerReady`, because it clashes with `Ready:logic`). Only when the sender can be of various types (`component` / `entity` type) use `Sender` (entity only when the sender is not a component). Never use `Source`. The player (`Agent:agent`, or `?agent` when there may be none) comes right after the sender. The activation / deactivation signal family, requests from anyone (`hud_*_request_event`) and wrappers that reach only the creating side's view (`player_view_source_event`) need no sender.
- To find "the one in the world", use `FindScopedComponent` (inside the scope `game_scope_component`, or the world without one). To send to everything, use `SendScoped`.
- To remember what you found: `set Manager = Entity.ResolveScopedComponent(Manager, player_manager_component)` (store it in your own field. Inside `<decides>` checks such as a condition's `IsSatisfied`, do not look it up; read `Manager?`. Reset it to `false` when stopping). To wait until it exists, `Entity.AwaitScopedComponent(...)`. For the nearest on itself or an ancestor, `Entity.FindNearestAncestorComponent[...]` (the engine's `FindAncestorComponents` has no defined order).
- A part that sends the activation signal uses `SendActivatedBy(Agent)` (`activated_by_agent_event`; a subclass of `activated_event`, so receivers run as usual) when it knows who triggered it. Receivers that need a player (device bridges, etc.) read it with `FindActivatingAgent[]`.
- Do not use module-level `var` `weak_map`s (per-session / per-player records) (they have a count limit). Keep per-player records in component fields (`[agent]t`) and find them from the entity under the slot.

### Player state is announced with tags
- A System that holds "this player is currently doing X" (hovering, swinging, on a checkpoint, ready, etc.) attaches a Verse tag (a `tag` subclass) to the player (`agent`; in v43 an `agent` is also an entity, so it can carry tags) for that time and removes it afterwards. Because it goes on the agent rather than the character entity, it survives before spawning, while downed and after a respawn (⚠ Unverified: tagging agents in UEFN. Check with `_Test/PlayerSystemTest`).
- Attach and remove through `player_tag_holder` (PlayerSystem/PlayerTags.verse). It remembers the `tag_key` returned by `AddTag` and only `RemoveTag`s its own, so tags of the same type attached by other parts are kept. Always remove when stopping (`OnEndSimulation`, an ability's `defer`).
- The checking side uses `Agent.HasPlayerTag[tag type]` (internally `ContainsTag`). It does not look up or `using` the other component.
- Tag types live in the System that holds the state and all derive from `player_state_tag`. States that control movement (velocity, position) derive from `controlled_movement_tag`, and other forces (gravity, hover) leave players carrying one alone.
- Current tags: `pickup_effect_tag` (Pickup; while under an effect), `character_modified_tag` subclasses (Character; speed, jump, gravity, air jump, dash), `hovering_tag` (Hover), `swinging_tag` (Swing; controlled_movement. What is actually attached is a subclass, `swing_anchored_tag` (waiting on the ground) / `swing_pendulum_tag` (swinging). `HasPlayerTag[swinging_tag]` succeeds for either), `jetpack_boosting_tag` (Jetpack; controlled_movement), `on_checkpoint_tag` (Checkpoint), `player_ready_tag` (Input), `in_volume_tag` (Volume), `custom_character_tag` (Character; while driving a custom character), `sighted_tag` (Sight; while someone aims at them), `spectating_tag` (Spectate).

### Real-time processing
- `Sleep(0.0)` is the usual way to wait one frame. When you need the seconds since the previous frame, or want a per-frame callback, use the component's `TickEvents.PrePhysics.Await()` (returns the seconds since the previous frame) or `TickEvents.PrePhysics.Subscribe` (subscribe in OnBeginSimulation, Cancel in OnEndSimulation). Library code uses the latter.
- Run-time classes that are not components (runners) receive a `listenable(float)` (pass `TickEvents.PrePhysics`) from the owning component and wait on it.
- Measure elapsed time by summing DeltaTime or by the difference of `GetSimulationElapsedTime()`, not by counting frames.
- When the same calculation applies to many things, one component computes them all at a fixed interval (e.g. every second). Make the result "a value determined by the time elapsed since the start" so that late joins, pauses and restarts do not drift (no per-object loops).
- Do not search the whole world every frame. Remember what you found. Prefer waiting for an event over polling at a fixed interval.
- Prefer engine-driven movement such as `keyframed_movement_component` over moving positions from Verse every frame.
- To follow Fortnite rounds (`fort_round_manager`), do not subscribe to rounds directly in parts. Place signal-driven parts under `activate_on_round_component` (`round_started_event` on round start, `round_ended_event` on round end; both are subclasses of the activation / deactivation signals) and turn off their ActiveOnBegin / StartOnBegin. When code needs it, hold a `round_watcher` (ActivationSystem) in a field (the `SubscribeRoundStarted` handler is canceled at the end of the round). Clean up per-round state at both the start and the end.
- Per-player choices (the mode, genre, role, etc. chosen in a menu) go into `player_group_component` (PlayerSystem) and affect only that player. Unless a screen (widget) is shown to everyone, put a filter such as `widget_show_in_group_component` on the same entity (do not have each part remember who chose what).

### Names and values
- Queries that may fail are `<decides>` (`Find*` / `Is*` / `Has*`). `Get*` never fails. Only those with side effects that cannot be `<decides>` are `Try*` returning `logic`, with the reason in a comment.
- State that is only read from outside is `var<private> X<public>`; state that need not be readable is `<private>`. State queries are functions such as `IsActive[]`.
- Public numbers carry their unit in the name: length `Cm`, time `Seconds`, angle `Degrees`, speed `CmPerSecond`. Ratios and multipliers (`Ratio` / `Multiplier`) have no unit. Lengths are in centimeters like the engine.
- Child order carries no meaning. When an order is needed, use `@editable Order:int`.
- Internal helpers are `<internal>`. Classes created only at run time are `class<internal>` so the constructor is internal.
- Shared helpers used across Systems are functions. Using a generic class (a container like `scoped_lookup(t)`) in a field of a module that sorts before that module by name gives V3502 (Can't access a function from a preceding type).

### Descriptions
- Public types, functions and events get a 1-2 line description right above them (what it does, when it fails, units, requirements).
- A component starts with whichever of `Role` / `Placement` / `Parent` / `Children` / `Same entity` / `When` / `Notifies` / `Tags` / `From outside` / `Requirements` apply.
- Behavior not confirmed in UEFN is marked `⚠ Unverified:` (removed once confirmed). `@experimental` APIs are used only inside `...ExperimentalKit` folders and noted in the README and the component's `Requirements` (an island using them cannot be published).
- Logs (Print) have the form `[snake_case component name] what happened`. When a requirement is missing, Print instead of failing silently.
- `@editable`s get a `ToolTip` (a TooltipKit message) and `Categories`.
- Everything in the library is written in English: comments, tooltips, log messages, test names and READMEs (the public repository is English only).
