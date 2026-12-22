using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { Library.ActivationSystem }
using { Library.SceneGraphSystem }
using { Package.ProjectileSystem.TooltipKit }

# Role: fires a projectile from this entity's position along its forward direction
# Placement: an entity at the muzzle (a cannon, a trap, something carried by a player)
# When: on the activation signal (activated_event; with activated_by_agent_event that player is the shooter). From code: Fire
# Notifies: FiredEvent
# Requirements: Prefab has projectile_component and keyframed_movement_component on its root. Put projectile_ignored_tag on the entities around the muzzle, or the projectile hits them as it starts
projectile_launcher_component<public> := class<final_super>(component):

    # Projectile prefab (projectile_component and keyframed_movement_component on its root)
    @editable:
        ToolTip := ProjectileLauncherPrefabToolTip
        Categories := array{ProjectileCategory}
    Prefab<public>:concrete_subtype(entity)

    # Forward speed at the start (cm per second)
    @editable_number(float):
        ToolTip := ProjectileLauncherSpeedCmPerSecondToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{100000.0}
    SpeedCmPerSecond<public>:float = 3000.0

    # What the projectile follows, if it has projectile_homing_component
    @editable:
        ToolTip := ProjectileLauncherTargetToolTip
        Categories := array{ProjectileCategory}
    Target<public>:?entity = false

    FiredEventInternal<private><final>:event(projectile_component) = event(projectile_component){}

    # Fires with each projectile. Subscribe to its HitEvent to know what it hits
    FiredEvent<public><final>:listenable(projectile_component) = MakeProxyListenable(FiredEventInternal)

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (activated_event[SceneEvent]):
            By:?agent = if (Agent := SceneEvent.FindActivatingAgent[]) then option{Agent} else false
            Fire(By)
        false

    # Fires one projectile in the name of Shooter. false when it could not be fired
    Fire<public>(Shooter:?agent):?projectile_component =
        if (Root := FindRoot[]):
            Muzzle := Entity.GetGlobalTransform()
            Spawned := Prefab{}
            Root.AddEntities(array{Spawned})
            # The size stays the prefab's, whatever the scale of the launcher
            Placed := transform:
                Translation := Muzzle.Translation
                Rotation := Muzzle.Rotation
                Scale := Spawned.GetGlobalTransform().Scale
            Spawned.SetGlobalTransform(Placed)
            if (Projectile := Spawned.GetComponent[projectile_component]):
                Projectile.Launch(projectile_shot{SpeedCmPerSecond := SpeedCmPerSecond, Shooter := Shooter, Target := Target})
                FiredEventInternal.Signal(Projectile)
                option{Projectile}
            else:
                Print("[projectile_launcher_component] The root of Prefab has no projectile_component")
                Spawned.RemoveFromParent()
                false
        else:
            false

    # Projectiles belong to the scope (or the world), so they do not move with the launcher
    FindRoot<private>()<decides><transacts>:entity =
        if (Scope := Entity.FindScopeEntity[]) then Scope else Entity.GetSimulationEntity[]
