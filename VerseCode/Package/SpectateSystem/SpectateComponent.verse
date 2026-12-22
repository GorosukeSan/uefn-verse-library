using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { Library.ActivationSystem }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.SpectateSystem.TooltipKit }

# Attached to a player while they are spectating (see spectate_component)
spectating_tag<public> := class(player_state_tag):

# Role: lets players watch without being eliminated. While a player spectates, their character is hidden and held in place, and they watch through the cameras below this entity, one at a time
#   The game decides who spectates. Fortnite's own elimination and spectator mode are not used, so its round does not end when everyone is out
# Placement: one per scope (or world)
# Children: spectate_camera_component, one entity per camera, shown in order of Order
# When: an activation signal that tells who triggered it (activated_by_agent_event) starts that player; the deactivation signal (deactivated_event) ends it for everyone. From code: Start / Stop
# Notifies: ChangedEvent, ExitRequestedEvent
# Tags: spectating_tag on the player while they spectate
# Requirements: a player whose character comes back (respawns) while spectating is not hidden again; respawn them after Stop
spectate_component<public> := class<final_super>(component):

    # Input trigger a spectator presses for the next camera
    @editable:
        ToolTip := SpectateNextInputToolTip
        Categories := array{SpectateCategory}
    NextInput<public>:?input_trigger_device = false

    # Input trigger a spectator presses for the previous camera
    @editable:
        ToolTip := SpectatePreviousInputToolTip
        Categories := array{SpectateCategory}
    PreviousInput<public>:?input_trigger_device = false

    # Input trigger a spectator presses to ask to leave (ExitRequestedEvent). What happens then is up to the game
    @editable:
        ToolTip := SpectateExitInputToolTip
        Categories := array{SpectateCategory}
    ExitInput<public>:?input_trigger_device = false

    ChangedEventInternal<private><final>:event(tuple(agent, logic)) = event(tuple(agent, logic)){}
    ExitRequestedEventInternal<private><final>:event(agent) = event(agent){}

    # (player, true) when they start spectating, (player, false) when they stop or leave the game
    ChangedEvent<public><final>:listenable(tuple(agent, logic)) = MakeProxyListenable(ChangedEventInternal)
    # A spectator pressed ExitInput. Nothing else happens on its own: call Stop to end it
    ExitRequestedEvent<public><final>:listenable(agent) = MakeProxyListenable(ExitRequestedEventInternal)

    # Which camera (index in Cameras) each spectator watches through
    var<private> Views:[agent]int = map{}
    var<private> Cameras:[]spectate_camera_component = array{}
    var<private> Subscriptions:cancelable_group = cancelable_group{}
    StateTags<private>:player_tag_holder = player_tag_holder{}

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        set Subscriptions = cancelable_group{}
        MaybePlayers := Entity.SubscribePlayers(OnPlayerAdded, OnPlayerRemoved)
        if (Players := MaybePlayers?):
            Subscriptions.Add(Players)
        if (Input := NextInput?):
            Subscriptions.Add(Input.PressedEvent.Subscribe(OnNextPressed))
        if (Input := PreviousInput?):
            Subscriptions.Add(Input.PressedEvent.Subscribe(OnPreviousPressed))
        if (Input := ExitInput?):
            Subscriptions.Add(Input.PressedEvent.Subscribe(OnExitPressed))

    OnEndSimulation<override>():void =
        Subscriptions.Cancel()
        StopAll()
        (super:)OnEndSimulation()

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (Agent := SceneEvent.FindActivatingAgent[]):
            Start(Agent)
        else if (deactivated_event[SceneEvent]):
            StopAll()
        false

    # Succeeds while Agent is spectating
    IsSpectating<public>(Agent:agent)<decides><transacts>:void =
        Views[Agent]

    # Everyone who is spectating
    GetSpectators<public>()<transacts>:[]agent =
        for (Agent -> View : Views):
            Agent

    # The camera Agent is watching through. Fails when Agent is not spectating or there is no camera
    FindCamera<public>(Agent:agent)<decides><transacts>:spectate_camera_component =
        Cameras[Views[Agent]]

    # Starts spectating with the first camera. Does nothing if Agent is spectating already
    Start<public>(Agent:agent):void =
        if (not Views[Agent]):
            # Nobody is watching yet: take the cameras as they are now
            if (Views.Length = 0):
                set Cameras = FindCameras()
            if (Character := Agent.GetFortCharacter[]):
                Character.Hide()
                Character.PutInStasis(stasis_args{AllowTurning := true, AllowFalling := false, AllowEmotes := false})
            if (set Views[Agent] = 0) {}
            if (Camera := FindCamera[Agent]):
                Camera.AddTo(Agent)
            else:
                Print("[spectate_component] No spectate_camera_component below this entity")
            StateTags.Add(Agent, spectating_tag{})
            ChangedEventInternal.Signal((Agent, true))

    # Ends spectating: the camera goes and the character comes back. Does nothing if Agent is not spectating
    Stop<public>(Agent:agent):void =
        if (Views[Agent]):
            if (Camera := FindCamera[Agent]):
                Camera.RemoveFrom(Agent)
            set Views = Views.RemoveKey(Agent)
            if (Character := Agent.GetFortCharacter[]):
                Character.ReleaseFromStasis()
                Character.Show()
            StateTags.Remove(Agent)
            ChangedEventInternal.Signal((Agent, false))

    # Ends spectating for everyone
    StopAll<public>():void =
        for (Agent : GetSpectators()):
            Stop(Agent)

    # Moves Agent to the next camera (after the last comes the first). Does nothing if Agent is not spectating
    ShowNext<public>(Agent:agent):void =
        MoveView(Agent, 1)

    # Moves Agent to the previous camera (before the first comes the last). Does nothing if Agent is not spectating
    ShowPrevious<public>(Agent:agent):void =
        MoveView(Agent, -1)

    MoveView<private>(Agent:agent, Step:int):void =
        if:
            Cameras.Length > 1
            From := FindCamera[Agent]
            Index := Mod[Views[Agent] + Step, Cameras.Length]
            To := Cameras[Index]
            set Views[Agent] = Index
        then:
            From.RemoveFrom(Agent)
            To.AddTo(Agent)

    # The cameras below this entity, lowest Order first
    FindCameras<private>()<transacts>:[]spectate_camera_component =
        var Sorted:[]spectate_camera_component = array{}
        for (Camera : Entity.FindDescendantComponents(spectate_camera_component)):
            Before := for (Known : Sorted, Known.Order <= Camera.Order):
                Known
            After := for (Known : Sorted, Known.Order > Camera.Order):
                Known
            set Sorted = Before + array{Camera} + After
        Sorted

    OnNextPressed<private>(Agent:agent):void =
        ShowNext(Agent)

    OnPreviousPressed<private>(Agent:agent):void =
        ShowPrevious(Agent)

    OnExitPressed<private>(Agent:agent):void =
        if (IsSpectating[Agent]):
            ExitRequestedEventInternal.Signal(Agent)

    OnPlayerAdded<private>(Player:player):void = {}

    # A player who left has no camera or character to restore
    OnPlayerRemoved<private>(Player:player):void =
        if (Views[Player]):
            set Views = Views.RemoveKey(Player)
            StateTags.Remove(Player)
            ChangedEventInternal.Signal((Player, false))
