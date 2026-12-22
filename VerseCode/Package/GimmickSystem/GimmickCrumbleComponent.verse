using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { Library.ActivationSystem }
using { Library.SceneGraphSystem }
using { Package.GimmickSystem.TooltipKit }

# Role: a platform that vanishes shortly after it is activated and comes back after a while
# Placement: the platform's entity
# Same entity: the meshes of the platform
# When: on the activation signal (activated_event). Signals that arrive while it is vanishing or gone are ignored. gimmick_reset_event brings it back at once
# Notifies: CrumbledEvent, RestoredEvent
gimmick_crumble_component<public> := class<final_super>(component):

    # Seconds from the activation until it vanishes
    @editable_number(float):
        ToolTip := GimmickCrumbleDelaySecondsToolTip
        Categories := array{GimmickCategory}
        MinValue := option{0.0}
        MaxValue := option{60.0}
    DelaySeconds<public>:float = 0.6

    # Seconds from vanishing until it comes back
    @editable_number(float):
        ToolTip := GimmickCrumbleRespawnSecondsToolTip
        Categories := array{GimmickCategory}
        MinValue := option{0.1}
        MaxValue := option{600.0}
    RespawnSeconds<public>:float = 3.0

    CrumbledEventInternal<private><final>:event() = event(){}
    RestoredEventInternal<private><final>:event() = event(){}

    # Fires when it vanishes
    CrumbledEvent<public><final>:listenable(tuple()) = MakeProxyListenable(CrumbledEventInternal)
    # Fires when it comes back (by time or by a reset)
    RestoredEvent<public><final>:listenable(tuple()) = MakeProxyListenable(RestoredEventInternal)

    # true while about to vanish or gone
    var<private> Busy:logic = false
    # Goes up on every start and reset, so that a wait that is out of date ends without doing anything
    var<private> Generation:int = 0

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (activated_event[SceneEvent]):
            Trigger()
        else if (gimmick_reset_event[SceneEvent]):
            Reset()
        false

    OnEndSimulation<override>():void =
        set Generation += 1
        set Busy = false
        (super:)OnEndSimulation()

    # Succeeds while about to vanish or gone
    IsCrumbling<public>()<decides><transacts>:void =
        Busy?

    # Starts vanishing (same as the activation signal). Does nothing if already vanishing or gone
    Trigger<public>():void =
        if (not Busy?):
            set Busy = true
            set Generation += 1
            spawn{Run(Generation)}

    # Brings it back at once
    Reset<public>():void =
        set Generation += 1
        if (Busy?):
            Restore()

    Run<private>(MyGeneration:int)<suspends>:void =
        Sleep(DelaySeconds)
        if (MyGeneration = Generation):
            Entity.SetGimmickPresence(false, false, false)
            CrumbledEventInternal.Signal()
            Sleep(RespawnSeconds)
            if (MyGeneration = Generation):
                Restore()

    Restore<private>():void =
        set Busy = false
        Entity.SetGimmickPresence(true, true, true)
        RestoredEventInternal.Signal()
