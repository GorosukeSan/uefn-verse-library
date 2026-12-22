using { /Verse.org/SceneGraph }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/SpatialMath }
using { Library.ActivationSystem }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.ProjectileSystem.TooltipKit }

# How a projectile was fired. Given once to projectile_component.Launch
projectile_shot<public> := struct:
    # Forward speed at the start (cm per second)
    SpeedCmPerSecond<public>:float
    # Who fired it, if anyone. It never hits them
    Shooter<public>:?agent = false
    # What it chases, if anything (projectile_homing_component)
    Target<public>:?entity = false

# Put this tag on entities a projectile flies through (trigger volumes, decorations)
projectile_ignored_tag<public> := class(tag):

# Notice that a projectile hit something
# Direction: from the entity that was hit downward (SendDown), so what was hit can react without knowing who fired. Not consumed
projectile_hit_event<public> := class(scene_event):
    # The projectile
    Projectile<public>:projectile_component
    # Who fired it, if anyone
    Shooter<public>:?agent

# Role: something that flies. After Launch it moves forward, falls by GravityCmPerSecondSquared and reports what it touches. It ends (Pop) on the first hit, after LifetimeSeconds, or when told to
#   How else it flies and what a hit does is added by other components on the same entity, through StepEvent and HitEvent
# Placement: the root of a projectile prefab. Created at runtime by projectile_launcher_component or by your code, which then calls Launch
# Same entity: keyframed_movement_component (required), meshes, and any mix of projectile_drag_component, projectile_curve_component, projectile_homing_component, projectile_damage_component
# Children: parts for the end effect. They receive the activation signal when it ends (e.g. a particle system with enable_on_activation_component)
# Notifies: HitEvent, PoppedEvent; projectile_hit_event to what was hit; activated_event to its children at the end
# Requirements: what it touches is looked up once per frame, so a fast projectile needs a long hit box (at 6000 cm per second it moves 200 cm per frame at 30 frames per second)
projectile_component<public> := class<final_super>(component):

    # Half size of the hit box (cm). Not changed by the scale of the entity
    @editable:
        ToolTip := ProjectileHitBoxCmToolTip
        Categories := array{ProjectileCategory}
    HitBoxCm<public>:vector3 = vector3{Forward := 100.0, Left := 50.0, Up := 50.0}

    # How fast it starts to fall (cm per second, per second). 0 flies straight
    @editable_number(float):
        ToolTip := ProjectileGravityCmPerSecondSquaredToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{100000.0}
    GravityCmPerSecondSquared<public>:float = 980.0

    # Seconds after which it ends on its own
    @editable_number(float):
        ToolTip := ProjectileLifetimeSecondsToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.1}
        MaxValue := option{600.0}
    LifetimeSeconds<public>:float = 10.0

    # When on, it ends on the first hit. When off, it goes through and hits each thing once
    @editable:
        ToolTip := ProjectilePopOnHitToolTip
        Categories := array{ProjectileCategory}
    PopOnHit<public>:logic = true

    # Seconds the hidden entity stays after the end, so that effects on its children can finish
    @editable_number(float):
        ToolTip := ProjectileLingerSecondsToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{60.0}
    LingerSeconds<public>:float = 2.0

    StepEventInternal<private><final>:event(float) = event(float){}
    HitEventInternal<private><final>:event(entity) = event(entity){}
    PoppedEventInternal<private><final>:event() = event(){}
    LaunchedEventInternal<private><final>:event(projectile_shot) = event(projectile_shot){}

    # Every frame before it moves, with the seconds since the last frame. Parts change the speed or add steering here
    StepEvent<public><final>:listenable(float) = MakeProxyListenable(StepEventInternal)
    # What it hit (once per entity)
    HitEvent<public><final>:listenable(entity) = MakeProxyListenable(HitEventInternal)
    # Once, when it ends (hit, lifetime, Pop, or removed from the scene)
    PoppedEvent<public><final>:listenable(tuple()) = MakeProxyListenable(PoppedEventInternal)

    var<private> Shot:?projectile_shot = false
    var<private> SpeedCmPerSecond:float = 0.0
    var<private> FallCmPerSecond:float = 0.0
    var<private> SteerCmPerSecond:vector3 = vector3{}
    var<private> AlreadyHit:[]entity = array{}
    var<private> Popped:logic = false

    # Starts the flight. Later calls do nothing
    Launch<public>(NewShot:projectile_shot):void =
        if (not Shot?):
            set Shot = option{NewShot}
            set SpeedCmPerSecond = NewShot.SpeedCmPerSecond
            LaunchedEventInternal.Signal(NewShot)

    # How it was fired. Fails before Launch
    FindShot<public>()<decides><transacts>:projectile_shot =
        Shot?

    # Forward speed now (cm per second)
    GetSpeed<public>()<transacts>:float =
        SpeedCmPerSecond

    # Changes the forward speed (cm per second; never below 0)
    SetSpeed<public>(NewSpeedCmPerSecond:float):void =
        set SpeedCmPerSecond = Max(NewSpeedCmPerSecond, 0.0)

    # Adds a push for this frame only (cm per second). Call it from StepEvent
    AddSteer<public>(PushCmPerSecond:vector3):void =
        set SteerCmPerSecond = SteerCmPerSecond + PushCmPerSecond

    # Turns it to fly along Direction (any length; nothing happens when it is almost zero)
    FaceAlong<public>(Direction:vector3):void =
        if (Direction.Length() > 0.001):
            Front := Direction.MakeUnitVector()
            Current := Entity.GetGlobalTransform()
            # A direction straight up or down has no "up" of its own
            Up := if (Abs(Front.Up) > 0.999) then vector3{Forward := 1.0} else vector3{Up := 1.0}
            Facing := transform:
                Translation := Current.Translation
                Rotation := MakeLookRotation(Front, Up)
                Scale := Current.Scale
            Entity.SetGlobalTransform(Facing)

    # Succeeds once it has ended
    IsPopped<public>()<decides><transacts>:void =
        Popped?

    # Ends the flight: stops, hides, sends the activation signal to its children and removes the entity after LingerSeconds
    Pop<public>():void =
        if (not Popped?):
            set Popped = true
            PoppedEventInternal.Signal()
            spawn{End()}

    OnSimulate<override>()<suspends>:void =
        Flying := AwaitShot()
        if (Movement := Entity.GetComponent[keyframed_movement_component]):
            race:
                PoppedEventInternal.Await()
                Sleep(LifetimeSeconds)
                Fly(Flying, Movement)
            Pop()
        else:
            Print("[projectile_component] keyframed_movement_component is needed on the same entity")
            Pop()

    OnEndSimulation<override>():void =
        if (not Popped?):
            set Popped = true
            PoppedEventInternal.Signal()
        (super:)OnEndSimulation()

    AwaitShot<private>()<suspends>:projectile_shot =
        if (Known := Shot?) then Known else LaunchedEventInternal.Await()

    Fly<private>(Flying:projectile_shot, Movement:keyframed_movement_component)<suspends>:void =
        loop:
            DeltaSeconds := TickEvents.PrePhysics.Await()
            StepEventInternal.Signal(DeltaSeconds)
            Move(Movement, DeltaSeconds)
            CheckHits(Flying)

    # Gives the engine a short straight path that is longer than a frame; the next frame replaces it, so the motion stays smooth on every screen
    Move<private>(Movement:keyframed_movement_component, DeltaSeconds:float):void =
        set FallCmPerSecond += GravityCmPerSecondSquared * DeltaSeconds
        Forward := Entity.GetGlobalTransform().Rotation.GetForwardAxis()
        Velocity := Forward * SpeedCmPerSecond + SteerCmPerSecond - vector3{Up := FallCmPerSecond}
        set SteerCmPerSecond = vector3{}
        PathSeconds := 0.1
        Path := transform:
            Translation := ToParentOffset(Velocity * PathSeconds)
            Rotation := IdentityRotation()
            Scale := vector3{}
        Keys := array{keyframed_movement_delta{Transform := Path, Duration := PathSeconds, Easing := linear_easing_function{}}}
        Movement.SetKeyframes(Keys, oneshot_keyframed_movement_playback_mode{})
        Movement.Play()

    # Keyframes are relative to the parent, so a world offset is turned into the parent's space
    ToParentOffset<private>(WorldOffset:vector3)<transacts>:vector3 =
        if (Parent := Entity.GetParent[]):
            Here := Entity.GetGlobalTranslation()
            Parent.ToLocalPosition(Here + WorldOffset) - Parent.ToLocalPosition(Here)
        else:
            WorldOffset

    CheckHits<private>(Flying:projectile_shot):void =
        Current := Entity.GetGlobalTransform()
        Place := transform:
            Translation := Current.Translation
            Rotation := Current.Rotation
            Scale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}
        Box := collision_box{Extents := HitBoxCm}
        for (Overlap : Entity.FindOverlapHits(Place, Box), not Popped?):
            Other := Overlap.TargetComponent.Entity
            if (CanHit[Flying, Other]):
                set AlreadyHit += array{Other}
                HitEventInternal.Signal(Other)
                Other.SendDown(projectile_hit_event{Projectile := Self, Shooter := Flying.Shooter})
                if (PopOnHit?):
                    Pop()

    # Fails for its own parts, other projectiles and their parts, ignored things, the shooter and what it already hit
    CanHit<private>(Flying:projectile_shot, Other:entity)<decides><transacts>:void =
        not Other.FindNearestAncestorComponent[projectile_component]
        not Other.ContainsTag[projectile_ignored_tag]
        not AlreadyHit.Find[Other]
        not Flying.Shooter? = Other.FindHitAgent[]

    End<private>()<suspends>:void =
        if (Movement := Entity.GetComponent[keyframed_movement_component]):
            Movement.Stop()
        Entity.SetMeshesEnabled(false, ?IncludeDescendants := true)
        for (Child : Entity.GetEntities()):
            Child.SendActivated()
        Sleep(LingerSeconds)
        Entity.RemoveFromParent()

# The agent whose character Other is, or is a part of. Fails for anything else
(Other:entity).FindHitAgent<internal>()<decides><transacts>:agent =
    Other.FindNearestAncestorComponent[possessable_component].Agent?
