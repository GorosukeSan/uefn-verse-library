using { /Verse.org/SceneGraph }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { Library.SceneGraphSystem }
using { Package.ProjectileSystem }
using { _Test }

# Role: verification of ProjectileSystem. Fires projectiles without a look 50 m above this entity and checks the distance flown, falling, drag, following a target, and the end by lifetime
#   Hits and damage need something to hit: they are checked by hand (see the README)
# Test level: one entity with this component, with nothing in the 50 m above and the 20 m in front of that. No player needed
# Result: [TEST] ProjectileSystem in the output log
projectile_system_test_component<public> := class<final_super>(component):

    OnSimulate<override>()<suspends>:void =
        Results := test_log{Name := "ProjectileSystem"}
        TickEvents.PrePhysics.Await()
        TestStraight(Results)
        TestFall(Results)
        TestDrag(Results)
        TestHoming(Results)
        if (Results.Finish[]) {}

    # An entity with a projectile (not launched yet) and the movement component, 50 m above this entity and facing forward
    MakeProjectile<private>(GravityCmPerSecondSquared:float, LifetimeSeconds:float):projectile_component =
        Made := entity{}
        Projectile := projectile_component{Entity := Made, GravityCmPerSecondSquared := GravityCmPerSecondSquared, LifetimeSeconds := LifetimeSeconds, LingerSeconds := 0.0}
        Made.AddComponents(array{Projectile, keyframed_movement_component{Entity := Made}})
        Entity.AddEntities(array{Made})
        Made.SetGlobalTransform(MakeTranslationTransform(GetStart()))
        Projectile

    GetStart<private>()<transacts>:vector3 =
        Entity.GetGlobalTranslation() + vector3{Up := 5000.0}

    TestStraight<private>(Results:test_log)<suspends>:void =
        Projectile := MakeProjectile(0.0, 1.5)
        Popped := spawn{AwaitWithin(Projectile.PoppedEvent, 3.0)}
        Projectile.Launch(projectile_shot{SpeedCmPerSecond := 1000.0})
        Sleep(1.0)
        Moved := Projectile.Entity.GetGlobalTranslation() - GetStart()
        Results.CheckFloat("straight: about 1000 cm in one second", Moved.Forward, 1000.0, 150.0)
        Results.CheckFloat("straight: does not fall", Moved.Up, 0.0, 1.0)
        GotPopped := Popped.Await()
        Results.Check("ends after LifetimeSeconds", if (GotPopped?) then true else false)

    TestFall<private>(Results:test_log)<suspends>:void =
        Projectile := MakeProjectile(980.0, 5.0)
        Projectile.Launch(projectile_shot{SpeedCmPerSecond := 0.0})
        Sleep(1.0)
        Moved := Projectile.Entity.GetGlobalTranslation() - GetStart()
        Results.CheckFloat("gravity: about 490 cm in one second", Moved.Up, -490.0, 100.0)
        Projectile.Pop()

    TestDrag<private>(Results:test_log)<suspends>:void =
        Projectile := MakeProjectile(0.0, 5.0)
        Projectile.Entity.AddComponents(array{projectile_drag_component{Entity := Projectile.Entity, SlowCmPerSecondSquared := 500.0}})
        Projectile.Launch(projectile_shot{SpeedCmPerSecond := 1000.0})
        Sleep(1.0)
        Results.CheckFloat("drag: about 500 cm per second lost in one second", Projectile.GetSpeed(), 500.0, 80.0)
        Projectile.Pop()

    TestHoming<private>(Results:test_log)<suspends>:void =
        Goal := entity{}
        Entity.AddEntities(array{Goal})
        Goal.SetGlobalTransform(MakeTranslationTransform(GetStart() + vector3{Left := 2000.0}))
        Projectile := MakeProjectile(0.0, 5.0)
        Projectile.Entity.AddComponents(array{projectile_homing_component{Entity := Projectile.Entity, Style := projectile_homing_style.Face}})
        Projectile.Launch(projectile_shot{SpeedCmPerSecond := 1000.0, Target := option{Goal}})
        Sleep(1.0)
        Moved := Projectile.Entity.GetGlobalTranslation() - GetStart()
        Results.CheckFloat("homing: flies toward the target", Moved.Left, 1000.0, 200.0)
        Projectile.Pop()
        Goal.RemoveFromParent()
