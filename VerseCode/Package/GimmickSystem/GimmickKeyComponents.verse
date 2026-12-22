using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { Library.ActivationSystem }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.GimmickSystem.TooltipKit }

# Role: how many keys each player holds. The only owner of the counts: keys add to it and locks take from it
# Placement: one per scope (or world), on the root of the stage so that gimmick_reset_event reaches it
# When: from start. gimmick_reset_event and leaving the game empty the counts
# Notifies: CountChangedEvent
gimmick_key_ring_component<public> := class<final_super>(component):

    CountChangedEventInternal<private><final>:event(tuple(agent, int)) = event(tuple(agent, int)){}

    # Fires with (player, new count) whenever a count changes
    CountChangedEvent<public><final>:listenable(tuple(agent, int)) = MakeProxyListenable(CountChangedEventInternal)

    var<private> Counts:[agent]int = map{}
    var<private> PlayerSubscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        set PlayerSubscription = Entity.SubscribePlayers(OnPlayerAdded, OnPlayerRemoved)

    OnEndSimulation<override>():void =
        PlayerSubscription.CancelIfSet()
        set PlayerSubscription = false
        set Counts = map{}
        (super:)OnEndSimulation()

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (gimmick_reset_event[SceneEvent]):
            ClearAll()
        false

    # Number of keys Agent holds
    GetCount<public>(Agent:agent)<transacts>:int =
        if (Count := Counts[Agent]) then Count else 0

    # Gives Agent keys (does nothing for 0 or less)
    AddKeys<public>(Agent:agent, Amount:int):void =
        if (Amount > 0):
            SetCount(Agent, GetCount(Agent) + Amount)

    # Takes Amount keys from Agent. true if they were taken; false (nothing taken) when Agent holds fewer
    TryUseKeys<public>(Agent:agent, Amount:int):logic =
        Count := GetCount(Agent)
        if (Count >= Amount):
            SetCount(Agent, Count - Amount)
            true
        else:
            false

    # Takes every key from everyone
    ClearAll<public>():void =
        for (Agent -> Count : Counts, Count > 0):
            SetCount(Agent, 0)

    SetCount<private>(Agent:agent, Count:int):void =
        if (set Counts[Agent] = Count):
            CountChangedEventInternal.Signal((Agent, Count))

    OnPlayerAdded<private>(Player:player):void = {}

    OnPlayerRemoved<private>(Player:player):void =
        set Counts = Counts.RemoveKey(Player)

# Role: a key. Whoever activates it gets one key, and it disappears until gimmick_reset_event
# Placement: the key's entity
# Same entity: the meshes of the key (they never collide)
# When: on an activation signal that tells who triggered it (activated_by_agent_event)
# Notifies: TakenEvent
# Requirements: gimmick_key_ring_component in the scope (or the world). Without it the key cannot be taken
gimmick_key_component<public> := class<final_super>(component):

    TakenEventInternal<private><final>:event(agent) = event(agent){}

    # Fires with the player who took it
    TakenEvent<public><final>:listenable(agent) = MakeProxyListenable(TakenEventInternal)

    var<private> Taken:logic = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        Entity.SetGimmickPresence(true, false, true)

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (Agent := SceneEvent.FindActivatingAgent[]):
            Take(Agent)
        else if (gimmick_reset_event[SceneEvent]):
            Reset()
        false

    # Succeeds while it has been taken
    IsTaken<public>()<decides><transacts>:void =
        Taken?

    # Gives the key to Agent (same as the activation signal). Does nothing if already taken
    Take<public>(Agent:agent):void =
        if (not Taken?):
            if (Ring := Entity.FindScopedComponent[gimmick_key_ring_component]):
                set Taken = true
                Entity.SetGimmickPresence(false, false, false)
                Ring.AddKeys(Agent, 1)
                TakenEventInternal.Signal(Agent)
            else:
                Print("[gimmick_key_component] No gimmick_key_ring_component in the scope; the key cannot be taken")

    # Puts the key back
    Reset<public>():void =
        if (Taken?):
            set Taken = false
            Entity.SetGimmickPresence(true, false, true)

# Role: a locked block. When someone who holds enough keys activates it, it takes the keys, disappears and sends the activation signal to Targets
# Placement: the block's entity
# Same entity: the meshes of the block
# When: on an activation signal that tells who triggered it (activated_by_agent_event). gimmick_reset_event closes it again
# Notifies: activated_by_agent_event to Targets when it opens, deactivated_event when it closes; OpenedEvent, ClosedEvent
# Requirements: gimmick_key_ring_component in the scope (or the world). Targets must not be this entity or its descendants, because the signal that tries the lock already reaches those
gimmick_lock_component<public> := class<final_super>(component):

    # How many keys it takes to open
    @editable_number(int):
        ToolTip := GimmickLockKeysNeededToolTip
        Categories := array{GimmickCategory}
        MinValue := option{1}
        MaxValue := option{100}
    KeysNeeded<public>:int = 1

    # Entities that receive the activation signal when it opens (optional). Not this entity or its descendants
    @editable:
        ToolTip := GimmickLockTargetsToolTip
        Categories := array{GimmickCategory}
    Targets<public>:[]entity = array{}

    OpenedEventInternal<private><final>:event(agent) = event(agent){}
    ClosedEventInternal<private><final>:event() = event(){}

    # Fires with the player who opened it
    OpenedEvent<public><final>:listenable(agent) = MakeProxyListenable(OpenedEventInternal)
    # Fires when a reset closes it again
    ClosedEvent<public><final>:listenable(tuple()) = MakeProxyListenable(ClosedEventInternal)

    var<private> Opened:logic = false

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (Agent := SceneEvent.FindActivatingAgent[]):
            TryOpen(Agent)
        else if (gimmick_reset_event[SceneEvent]):
            Close()
        false

    # Succeeds while open
    IsOpened<public>()<decides><transacts>:void =
        Opened?

    # Opens it with Agent's keys. true if it opened; false if it was open already or Agent holds too few keys
    TryOpen<public>(Agent:agent):logic =
        if (not Opened?, Ring := Entity.FindScopedComponent[gimmick_key_ring_component]):
            Used := Ring.TryUseKeys(Agent, KeysNeeded)
            if (Used?):
                Open(Agent)
            Used
        else:
            false

    # Closes it again (the keys are not given back)
    Close<public>():void =
        if (Opened?):
            set Opened = false
            Entity.SetGimmickPresence(true, true, true)
            for (Target : Targets):
                Target.SendDeactivated()
            ClosedEventInternal.Signal()

    Open<private>(Agent:agent):void =
        set Opened = true
        Entity.SetGimmickPresence(false, false, false)
        for (Target : Targets):
            Target.SendActivatedBy(Agent)
        OpenedEventInternal.Signal(Agent)
