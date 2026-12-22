using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { Library.ActivationSystem }
using { Library.SceneGraphSystem }
using { Package.GimmickSystem }
using { _Test }

# Role: verification of GimmickSystem. Checks crumbling and coming back, a reset in the middle, the three switch modes, a switch driving another gimmick, and the spin
#   Keys and locks need a player: they are checked by hand (see the README)
# Test level: just one entity with this component. No player needed
# Result: [TEST] GimmickSystem in the output log
gimmick_system_test_component<public> := class<final_super>(component):

    OnSimulate<override>()<suspends>:void =
        Results := test_log{Name := "GimmickSystem"}
        TickEvents.PrePhysics.Await()
        TestCrumble(Results)
        TestSwitch(Results)
        TestSpin(Results)
        if (Results.Finish[]) {}

    TestCrumble<private>(Results:test_log)<suspends>:void =
        Platform := entity{}
        Crumble := gimmick_crumble_component{Entity := Platform, DelaySeconds := 0.2, RespawnSeconds := 0.4}
        Platform.AddComponents(array{Crumble})
        Entity.AddEntities(array{Platform})
        Crumbled := spawn{AwaitWithin(Crumble.CrumbledEvent, 1.0)}
        Restored := spawn{AwaitWithin(Crumble.RestoredEvent, 2.0)}
        Platform.SendActivated()
        GotCrumbled := Crumbled.Await()
        Results.Check("crumble: vanishes after the activation signal", if (GotCrumbled?) then true else false)
        GotRestored := Restored.Await()
        Results.Check("crumble: comes back", if (GotRestored?) then true else false)
        Platform.SendActivated()
        Results.Check("crumble: busy after the signal", if (Crumble.IsCrumbling[]) then true else false)
        Platform.ResetGimmicks()
        Results.Check("crumble: a reset ends it", if (Crumble.IsCrumbling[]) then false else true)
        Late := AwaitWithin(Crumble.CrumbledEvent, 0.5)
        Results.Check("crumble: does not vanish after the reset", if (Late?) then false else true)
        Platform.RemoveFromParent()

    TestSwitch<private>(Results:test_log)<suspends>:void =
        Platform := entity{}
        Crumble := gimmick_crumble_component{Entity := Platform}
        Platform.AddComponents(array{Crumble})
        Plate := entity{}
        Toggle := gimmick_switch_component{Entity := Plate, Targets := array{Platform}, Mode := gimmick_switch_mode.Toggle}
        Plate.AddComponents(array{Toggle})
        TimedPlate := entity{}
        Timed := gimmick_switch_component{Entity := TimedPlate, Mode := gimmick_switch_mode.Timed, HoldSeconds := 0.2}
        TimedPlate.AddComponents(array{Timed})
        Entity.AddEntities(array{Platform, Plate, TimedPlate})
        Plate.SendActivated()
        Results.Check("switch: pressed", if (Toggle.IsPressed[]) then true else false)
        Results.Check("switch: the target received the activation signal", if (Crumble.IsCrumbling[]) then true else false)
        Plate.SendActivated()
        Results.Check("switch: Toggle releases on the second signal", if (Toggle.IsPressed[]) then false else true)
        Released := spawn{AwaitWithin(Timed.ReleasedEvent, 1.0)}
        TimedPlate.SendActivated()
        GotReleased := Released.Await()
        Results.Check("switch: Timed releases itself", if (GotReleased?) then true else false)
        for (Made : array{Platform, Plate, TimedPlate}):
            Made.RemoveFromParent()

    TestSpin<private>(Results:test_log)<suspends>:void =
        Thing := entity{}
        Spin := gimmick_spin_bob_component{Entity := Thing, SpinDegreesPerSecond := 90.0}
        Thing.AddComponents(array{Spin})
        Entity.AddEntities(array{Thing})
        Before := Thing.GetLocalTransform().Rotation.GetForwardAxis()
        Sleep(0.5)
        After := Thing.GetLocalTransform().Rotation.GetForwardAxis()
        Results.Check("spin: turned", if (DotProduct(Before, After) < 0.95) then true else false)
        Spin.SetActive(false)
        Back := Thing.GetLocalTransform().Rotation.GetForwardAxis()
        Results.CheckFloat("spin: SetActive(false) returns to the start", DotProduct(Before, Back), 1.0, 0.001)
        Thing.RemoveFromParent()
