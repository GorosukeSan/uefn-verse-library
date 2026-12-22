using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { Library.ActivationSystem }
using { Library.SceneGraphSystem }
using { Package.GimmickSystem.TooltipKit }

# How a switch goes back up
gimmick_switch_mode<public> := enum:
    # Stays pressed until gimmick_reset_event
    Once
    # The next activation releases it
    Toggle
    # Releases itself after HoldSeconds
    Timed

# Role: a switch. When it is pressed it sends the activation signal to Targets, and when it is released the deactivation signal
# Placement: the switch's entity
# When: pressed on the activation signal (activated_event). gimmick_reset_event releases it
# Notifies: activated_event (activated_by_agent_event when it is known who pressed it) / deactivated_event to Targets; PressedEvent, ReleasedEvent
# Requirements: Targets must not be this entity or its descendants, because the signal that presses the switch already reaches those
gimmick_switch_component<public> := class<final_super>(component):

    # Entities that receive the signals (they and their descendants). Not this entity or its descendants
    @editable:
        ToolTip := GimmickSwitchTargetsToolTip
        Categories := array{GimmickCategory}
    Targets<public>:[]entity = array{}

    # How the switch goes back up
    @editable:
        ToolTip := GimmickSwitchModeToolTip
        Categories := array{GimmickCategory}
    Mode<public>:gimmick_switch_mode = gimmick_switch_mode.Once

    # Seconds it stays pressed. Used only when Mode is Timed
    @editable_number(float):
        ToolTip := GimmickSwitchHoldSecondsToolTip
        Categories := array{GimmickCategory}
        MinValue := option{0.1}
        MaxValue := option{600.0}
    HoldSeconds<public>:float = 5.0

    PressedEventInternal<private><final>:event(?agent) = event(?agent){}
    ReleasedEventInternal<private><final>:event() = event(){}

    # Fires when it is pressed, with who pressed it if known
    PressedEvent<public><final>:listenable(?agent) = MakeProxyListenable(PressedEventInternal)
    # Fires when it is released
    ReleasedEvent<public><final>:listenable(tuple()) = MakeProxyListenable(ReleasedEventInternal)

    var<private> Pressed:logic = false
    # Goes up on every press and release, so that a hold timer that is out of date does nothing
    var<private> Generation:int = 0

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (activated_event[SceneEvent]):
            By:?agent = if (Agent := SceneEvent.FindActivatingAgent[]) then option{Agent} else false
            Activate(By)
        else if (gimmick_reset_event[SceneEvent]):
            Release()
        false

    OnEndSimulation<override>():void =
        set Generation += 1
        set Pressed = false
        (super:)OnEndSimulation()

    # Succeeds while pressed
    IsPressed<public>()<decides><transacts>:void =
        Pressed?

    # Presses it. Does nothing if already pressed
    Press<public>(By:?agent):void =
        if (not Pressed?):
            set Pressed = true
            set Generation += 1
            for (Target : Targets):
                if (Agent := By?):
                    Target.SendActivatedBy(Agent)
                else:
                    Target.SendActivated()
            PressedEventInternal.Signal(By)
            if (Mode = gimmick_switch_mode.Timed):
                spawn{ReleaseLater(Generation)}

    # Releases it. Does nothing if not pressed
    Release<public>():void =
        if (Pressed?):
            set Pressed = false
            set Generation += 1
            for (Target : Targets):
                Target.SendDeactivated()
            ReleasedEventInternal.Signal()

    Activate<private>(By:?agent):void =
        if (Pressed?, Mode = gimmick_switch_mode.Toggle):
            Release()
        else:
            Press(By)

    ReleaseLater<private>(MyGeneration:int)<suspends>:void =
        Sleep(HoldSeconds)
        if (MyGeneration = Generation):
            Release()
