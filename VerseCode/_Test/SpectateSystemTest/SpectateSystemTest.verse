using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.SpectateSystem }
using { _Test }
using { Package.SpectateSystem.TagKit }

# Role: verification of SpectateSystem. Makes the first player spectate through two empty cameras, cycles through them and ends it. The picture itself is checked by hand with real camera devices (see the README)
# Test level: one entity with player_manager_component, and one entity with this component
# Result: [TEST] SpectateSystem in the output log
spectate_system_test_component<public> := class<final_super>(component):

    OnSimulate<override>()<suspends>:void =
        Results := test_log{Name := "SpectateSystem"}
        Root := entity{}
        Spectate := spectate_component{Entity := Root}
        Root.AddComponents(array{Spectate})
        SecondEntity := entity{}
        Second := spectate_camera_component{Entity := SecondEntity, Order := 2}
        SecondEntity.AddComponents(array{Second})
        FirstEntity := entity{}
        First := spectate_camera_component{Entity := FirstEntity, Order := 1}
        FirstEntity.AddComponents(array{First})
        Root.AddEntities(array{SecondEntity, FirstEntity})
        Entity.AddEntities(array{Root})
        Manager := Entity.AwaitScopedComponent(player_manager_component)
        Agent := AwaitPlayer(Manager)
        Sleep(2.0)
        Spectate.Start(Agent)
        Results.Check("Start: spectating", if (Spectate.IsSpectating[Agent]) then true else false)
        Results.Check("Start: tag", if (Agent.HasPlayerTag[spectating_tag]) then true else false)
        Results.Check("Start: the lowest Order comes first", if (Spectate.FindCamera[Agent] = First) then true else false)
        Spectate.ShowNext(Agent)
        Results.Check("ShowNext: second camera", if (Spectate.FindCamera[Agent] = Second) then true else false)
        Spectate.ShowNext(Agent)
        Results.Check("ShowNext: back to the first", if (Spectate.FindCamera[Agent] = First) then true else false)
        Spectate.ShowPrevious(Agent)
        Results.Check("ShowPrevious: wraps to the last", if (Spectate.FindCamera[Agent] = Second) then true else false)
        Spectate.Stop(Agent)
        Results.Check("Stop: not spectating", if (Spectate.IsSpectating[Agent]) then false else true)
        Results.Check("Stop: tag removed", if (Agent.HasPlayerTag[spectating_tag]) then false else true)
        Root.RemoveFromParent()
        if (Results.Finish[]) {}

    AwaitPlayer<private>(Manager:player_manager_component)<suspends>:agent =
        if (Slot := Manager.GetSlots()[0]):
            Slot.Player
        else:
            Manager.PlayerAddedEvent.Await()
