using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { Library.SceneGraphSystem }
using { Package.GimmickSystem.TooltipKit }

# Role: slowly turns this entity in place and bobs it up and down (keys, crystals, decorations). The pose depends only on the time since the start, so it never drifts
# Placement: the entity to move. Put it on a child entity that holds the mesh when a touch box on the parent must stay still
# When: from start until it stops
gimmick_spin_bob_component<public> := class<final_super>(component):

    # Degrees turned per second. 0 does not turn
    @editable_number(float):
        ToolTip := GimmickSpinBobSpinDegreesPerSecondToolTip
        Categories := array{GimmickCategory}
        MinValue := option{-3600.0}
        MaxValue := option{3600.0}
    SpinDegreesPerSecond<public>:float = 90.0

    # How far it moves up and down from its place (cm). 0 does not bob
    @editable_number(float):
        ToolTip := GimmickSpinBobBobHeightCmToolTip
        Categories := array{GimmickCategory}
        MinValue := option{0.0}
        MaxValue := option{1000.0}
    BobHeightCm<public>:float = 0.0

    # Seconds for one up-and-down cycle
    @editable_number(float):
        ToolTip := GimmickSpinBobBobSecondsToolTip
        Categories := array{GimmickCategory}
        MinValue := option{0.1}
        MaxValue := option{60.0}
    BobSeconds<public>:float = 2.0

    # Pose relative to the parent at the start. Unset before the start
    var<private> Home:?transform = false
    var<private> StartSeconds:float = 0.0
    var<private> Active:logic = true
    var<private> Subscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        set Home = option{Entity.GetLocalTransform()}
        set StartSeconds = GetSimulationElapsedTime()
        set Subscription = option{TickEvents.PrePhysics.Subscribe(OnTick)}

    OnEndSimulation<override>():void =
        Subscription.CancelIfSet()
        set Subscription = false
        (super:)OnEndSimulation()

    # Runs it (true) or stops it at its starting pose (false)
    SetActive<public>(Value:logic):void =
        set Active = Value
        if (not Value?, Start := Home?):
            Entity.SetLocalTransform(Start)

    OnTick<private>(DeltaSeconds:float):void =
        if (Active?, Start := Home?):
            Elapsed := GetSimulationElapsedTime() - StartSeconds
            Spin := MakeRotationDegrees(vector3{Up := 1.0}, SpinDegreesPerSecond * Elapsed)
            Bob := BobHeightCm * Sin(2.0 * PiFloat * Elapsed / BobSeconds)
            Pose := transform:
                Translation := Start.Translation + vector3{Up := Bob}
                Rotation := Start.Rotation * Spin
                Scale := Start.Scale
            Entity.SetLocalTransform(Pose)
