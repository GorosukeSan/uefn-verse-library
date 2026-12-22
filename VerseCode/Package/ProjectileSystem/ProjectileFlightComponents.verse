using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.ProjectileSystem.TooltipKit }

# Role: slows the projectile down while it flies
# Placement: the same entity as projectile_component
projectile_drag_component<public> := class<final_super>(component):

    # Speed lost every second (cm per second)
    @editable_number(float):
        ToolTip := ProjectileDragSlowCmPerSecondSquaredToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{100000.0}
    SlowCmPerSecondSquared<public>:float = 600.0

    var<private> Subscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        if (Projectile := Entity.GetComponent[projectile_component]):
            set Subscription = option{Projectile.StepEvent.Subscribe(OnStep)}

    OnEndSimulation<override>():void =
        Subscription.CancelIfSet()
        set Subscription = false
        (super:)OnEndSimulation()

    OnStep<private>(DeltaSeconds:float):void =
        if (Projectile := Entity.GetComponent[projectile_component]):
            Projectile.SetSpeed(Projectile.GetSpeed() - SlowCmPerSecondSquared * DeltaSeconds)

# Role: turns the projectile sideways at a steady rate (a curve ball)
# Placement: the same entity as projectile_component
projectile_curve_component<public> := class<final_super>(component):

    # Degrees turned per second around the vertical axis. The sign chooses the side
    @editable_number(float):
        ToolTip := ProjectileCurveTurnDegreesPerSecondToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{-3600.0}
        MaxValue := option{3600.0}
    TurnDegreesPerSecond<public>:float = 45.0

    var<private> Subscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        if (Projectile := Entity.GetComponent[projectile_component]):
            set Subscription = option{Projectile.StepEvent.Subscribe(OnStep)}

    OnEndSimulation<override>():void =
        Subscription.CancelIfSet()
        set Subscription = false
        (super:)OnEndSimulation()

    OnStep<private>(DeltaSeconds:float):void =
        if (Projectile := Entity.GetComponent[projectile_component]):
            Turn := MakeRotationDegrees(vector3{Up := 1.0}, TurnDegreesPerSecond * DeltaSeconds)
            Forward := Entity.GetGlobalTransform().Rotation.GetForwardAxis()
            Projectile.FaceAlong(Forward * Turn)

# How a projectile follows its target
projectile_homing_style<public> := enum:
    # Keeps facing the way it was fired and is pulled sideways toward the target (a helping hand)
    Pull
    # Turns to face the target (a missile)
    Face

# Role: makes the projectile follow the Target of its shot or, without one, the nearest player other than the shooter
# Placement: the same entity as projectile_component. Set GravityCmPerSecondSquared of the projectile to 0 for a missile
# Requirements: player_manager_component in the scope (or the world) to look for the nearest player
projectile_homing_component<public> := class<final_super>(component):

    # How it follows the target
    @editable:
        ToolTip := ProjectileHomingStyleToolTip
        Categories := array{ProjectileCategory}
    Style<public>:projectile_homing_style = projectile_homing_style.Pull

    # Highest sideways speed toward the target (cm per second). Used only when Style is Pull
    @editable_number(float):
        ToolTip := ProjectileHomingPullCmPerSecondToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{100000.0}
    PullCmPerSecond<public>:float = 750.0

    # Closer than this it no longer turns, so it can be dodged (cm). Used only when Style is Face
    @editable_number(float):
        ToolTip := ProjectileHomingStopFacingCmToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{100000.0}
    StopFacingCm<public>:float = 500.0

    # When on, a shot without a Target follows the nearest player other than the shooter
    @editable:
        ToolTip := ProjectileHomingSeekNearestPlayerToolTip
        Categories := array{ProjectileCategory}
    SeekNearestPlayer<public>:logic = true

    # Remembered, so that the scope is not searched every frame
    var<private> Manager:?player_manager_component = false

    var<private> Subscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        if (Projectile := Entity.GetComponent[projectile_component]):
            set Subscription = option{Projectile.StepEvent.Subscribe(OnStep)}

    OnEndSimulation<override>():void =
        Subscription.CancelIfSet()
        set Subscription = false
        (super:)OnEndSimulation()

    OnStep<private>(DeltaSeconds:float):void =
        if (SeekNearestPlayer?):
            set Manager = Entity.ResolveScopedComponent(Manager, player_manager_component)
        if:
            Projectile := Entity.GetComponent[projectile_component]
            Goal := FindGoal[Projectile.FindShot[]]
            ToGoal := Goal - Entity.GetGlobalTranslation()
            ToGoal.Length() > 0.001
        then:
            case (Style):
                projectile_homing_style.Pull =>
                    # Only the sideways part, so the forward speed stays as it is
                    Forward := Entity.GetGlobalTransform().Rotation.GetForwardAxis()
                    Pull := ToGoal.MakeUnitVector() * PullCmPerSecond
                    Projectile.AddSteer(Pull - Forward * DotProduct(Pull, Forward))
                projectile_homing_style.Face =>
                    if (ToGoal.Length() > StopFacingCm):
                        Projectile.FaceAlong(ToGoal)

    # Where to fly. Fails when there is nothing to follow
    FindGoal<private>(Shot:projectile_shot)<decides><transacts>:vector3 =
        if (Target := Shot.Target?) then Target.GetGlobalTranslation() else FindNearestPlayer[Shot]

    FindNearestPlayer<private>(Shot:projectile_shot)<decides><transacts>:vector3 =
        SeekNearestPlayer?
        Found := Manager?
        Here := Entity.GetGlobalTranslation()
        var Nearest:?vector3 = false
        for (Slot : Found.GetSlots(), not Shot.Shooter? = Slot.Player, Body := Slot.Player.FindPlayerEntity[]):
            Position := Body.GetGlobalTranslation()
            KnownCm := if (Known := Nearest?) then Distance(Here, Known) else Inf
            if (Distance(Here, Position) < KnownCm):
                set Nearest = option{Position}
        Nearest?
