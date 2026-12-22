using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { Package.SightSystem }
using { _Test }

# Role: verification of SightSystem's aiming test (IsLookingAt) with fixed positions. Aiming at a real player needs two people: check it by hand (see the README)
# Test level: just one entity with this component. No player needed
# Result: [TEST] SightSystem in the output log
sight_system_test_component<public> := class<final_super>(component):

    OnSimulate<override>()<suspends>:void =
        Results := test_log{Name := "SightSystem"}
        Eye := vector3{Up := 100.0}
        Ahead := vector3{Forward := 1.0}
        Results.Check("straight ahead", if (IsLookingAt[Eye, Ahead, Eye + vector3{Forward := 2000.0}, 250.0]) then true else false)
        Results.Check("200 cm to the side is inside 250", if (IsLookingAt[Eye, Ahead, Eye + vector3{Forward := 2000.0, Left := 200.0}, 250.0]) then true else false)
        Results.Check("400 cm to the side is outside 250", if (IsLookingAt[Eye, Ahead, Eye + vector3{Forward := 2000.0, Left := 400.0}, 250.0]) then false else true)
        Results.Check("behind", if (IsLookingAt[Eye, Ahead, Eye + vector3{Forward := -2000.0}, 250.0]) then false else true)
        if (Results.Finish[]) {}
