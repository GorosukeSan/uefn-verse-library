using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { Library.PlayerSystem }
using { Library.SceneGraphSystem }
using { Package.ProjectileSystem.TooltipKit }

# Role: damages the Fortnite characters the projectile hits, in the name of the shooter
# Placement: the same entity as projectile_component
# ⚠ Unverified: damage to non-player characters
projectile_damage_component<public> := class<final_super>(component):

    # Damage of one hit
    @editable_number(float):
        ToolTip := ProjectileDamageAmountToolTip
        Categories := array{ProjectileCategory}
        MinValue := option{0.0}
        MaxValue := option{10000.0}
    Amount<public>:float = 20.0

    var<private> Subscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        if (Projectile := Entity.GetComponent[projectile_component]):
            set Subscription = option{Projectile.HitEvent.Subscribe(OnHit)}

    OnEndSimulation<override>():void =
        Subscription.CancelIfSet()
        set Subscription = false
        (super:)OnEndSimulation()

    OnHit<private>(Other:entity):void =
        if (Projectile := Entity.GetComponent[projectile_component], Shot := Projectile.FindShot[], Character := Other.FindHitAgent[].GetFortCharacter[]):
            Instigator:?game_action_instigator = if (Shooter := Shot.Shooter?) then option{Shooter.GetInstigator()} else false
            Character.Damage(damage_args{Instigator := Instigator, Amount := Amount})
