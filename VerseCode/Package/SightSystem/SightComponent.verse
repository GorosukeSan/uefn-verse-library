using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { /Fortnite.com/Characters }
using { Library.MovementSystem }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.SightSystem.TooltipKit }

# Attached to a player while someone is aiming at them (see sight_component)
sighted_tag<public> := class(player_state_tag):

# Notice that someone started or stopped being aimed at
# Direction: from the sight_component's entity upward (SendUp). Not consumed
sight_changed_event<public> := class(scene_event):
    # The component that watches
    Sight<public>:sight_component
    # The player who is, or no longer is, aimed at
    Agent<public>:agent
    # true when it started, false when it stopped
    Sighted<public>:logic

# Role: finds the players that someone is aiming at. A target counts as aimed at while the line of sight of some viewer passes within LookCm of them, measured at the target's distance
#   Use it for a "you are being watched" warning, for things that freeze while looked at, and for hide-and-seek
# Placement: one for each pair of sides (one per scope is usual)
# When: from start until it stops
# Notifies: SightedChangedEvent, sight_changed_event
# Tags: sighted_tag on the player while they are aimed at
# Requirements: player_manager_component in the scope (or the world) when Viewers or Targets is empty. Walls do not block the line of sight
sight_component<public> := class<final_super>(component):

    # Entity with the player_group_component of those who look. Everyone when empty
    @editable:
        ToolTip := SightViewersToolTip
        Categories := array{SightCategory}
    Viewers<public>:?entity = false

    # Entity with the player_group_component of those who can be looked at. Everyone when empty
    @editable:
        ToolTip := SightTargetsToolTip
        Categories := array{SightCategory}
    Targets<public>:?entity = false

    # How close the line of sight must pass to a target (cm)
    @editable_number(float):
        ToolTip := SightLookCmToolTip
        Categories := array{SightCategory}
        MinValue := option{1.0}
        MaxValue := option{10000.0}
    LookCm<public>:float = 250.0

    # Targets farther away than this are never aimed at (cm). 0 has no limit
    @editable_number(float):
        ToolTip := SightRangeCmToolTip
        Categories := array{SightCategory}
        MinValue := option{0.0}
        MaxValue := option{1000000.0}
    RangeCm<public>:float = 0.0

    # Seconds between checks. 0 checks every frame
    @editable_number(float):
        ToolTip := SightCheckSecondsToolTip
        Categories := array{SightCategory}
        MinValue := option{0.0}
        MaxValue := option{10.0}
    CheckSeconds<public>:float = 0.0

    SightedChangedEventInternal<private><final>:event(tuple(agent, logic)) = event(tuple(agent, logic)){}

    # (player, true) when someone starts aiming at them, (player, false) when nobody does any more
    SightedChangedEvent<public><final>:listenable(tuple(agent, logic)) = MakeProxyListenable(SightedChangedEventInternal)

    var<private> Sighted:[agent]logic = map{}
    # Remembered, so that the scope is not searched on every check
    var<private> Manager:?player_manager_component = false
    StateTags<private>:player_tag_holder = player_tag_holder{}

    OnSimulate<override>()<suspends>:void =
        loop:
            set Manager = Entity.ResolveScopedComponent(Manager, player_manager_component)
            Update(FindSighted())
            Sleep(CheckSeconds)

    OnEndSimulation<override>():void =
        StateTags.RemoveAll()
        set Sighted = map{}
        (super:)OnEndSimulation()

    # Succeeds while someone is aiming at Agent
    IsSighted<public>(Agent:agent)<decides><transacts>:void =
        Sighted[Agent]?

    # Every player someone is aiming at now
    GetSighted<public>()<transacts>:[]agent =
        for (Agent -> Value : Sighted, Value?):
            Agent

    FindSighted<private>()<transacts>:[agent]logic =
        var Now:[agent]logic = map{}
        TargetAgents := GetSide(Targets)
        for:
            Viewer : GetSide(Viewers)
            ViewerCharacter := Viewer.GetFortCharacter[]
            Eye := ViewerCharacter.FindGlobalTranslation[]
        do:
            Direction := ViewerCharacter.GetViewDirection()
            for:
                Target : TargetAgents
                Target <> Viewer
                not Now[Target]
                Body := Target.GetFortCharacter[].FindGlobalTranslation[]
                IsWithinRange[Eye, Body]
                IsLookingAt[Eye, Direction, Body, LookCm]
            do:
                if (set Now[Target] = true) {}
        Now

    IsWithinRange<private>(Eye:vector3, Body:vector3)<decides><transacts>:void =
        RangeCm <= 0.0 or Distance(Eye, Body) <= RangeCm

    # The members of the group on Side, or everyone when Side is empty
    GetSide<private>(Side:?entity)<transacts>:[]agent =
        if (GroupEntity := Side?):
            if (Group := GroupEntity.GetComponent[player_group_component]) then Group.GetMembers() else array{}
        else if (Found := Manager?):
            for (Slot : Found.GetSlots()):
                Slot.Player
        else:
            array{}

    # Keeps Now and notifies the players whose state changed
    Update<private>(Now:[agent]logic):void =
        Started := for (Agent -> Value : Now, not Sighted[Agent]):
            Agent
        Stopped := for (Agent -> Value : Sighted, not Now[Agent]):
            Agent
        set Sighted = Now
        for (Agent : Stopped):
            Notify(Agent, false)
        for (Agent : Started):
            Notify(Agent, true)

    Notify<private>(Agent:agent, Value:logic):void =
        StateTags.Set(Agent, Value, sighted_tag{})
        SightedChangedEventInternal.Signal((Agent, Value))
        Entity.SendUp(sight_changed_event{Sight := Self, Agent := Agent, Sighted := Value})

# Succeeds if a line from Eye along Direction (length 1) passes within LookCm of Position, measured at Position's distance from Eye. Fails for what is behind the eye, unless it is closer than about LookCm
IsLookingAt<public>(Eye:vector3, Direction:vector3, Position:vector3, LookCm:float)<decides><transacts>:void =
    LookedAt := Eye + Direction * Distance(Eye, Position)
    Distance(LookedAt, Position) <= LookCm
