using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { Library.ActivationSystem }
using { Library.SceneGraphSystem }
using { Package.CharacterSystem }
using { Package.GimmickSystem }

# Descriptions shown in the editor
GimmickSurfaceCategory<localizes>:message = "Gimmick"
GimmickSurfaceContactToolTip<localizes>:message = "The kind of contact that activates the gimmick (Touched: any side, SteppedOn: only from above)"

# Role: lets a custom character use the gimmick on the same entity by touching its character_surface_component. The surface follows the gimmick: it cannot be touched while the gimmick is gone
# Placement: the gimmick's entity
# Same entity: character_surface_component and a gimmick (gimmick_crumble_component, gimmick_switch_component, gimmick_key_component, gimmick_lock_component)
# Notifies: activated_by_agent_event to this entity and its descendants
gimmick_on_surface_component<public> := class<final_super>(component):

    # The kind of contact that activates the gimmick (Touched: any side, SteppedOn: only from above)
    @editable:
        ToolTip := GimmickSurfaceContactToolTip
        Categories := array{GimmickSurfaceCategory}
    Contact<public>:character_surface_contact = character_surface_contact.Touched

    var<private> Subscription:?cancelable = false

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        if (Surface := Entity.GetComponent[character_surface_component]):
            set Subscription = option{Surface.ContactEvent.Subscribe(OnContact)}
        else:
            Print("[gimmick_on_surface_component] character_surface_component is needed on the same entity")

    OnEndSimulation<override>():void =
        Subscription.CancelIfSet()
        set Subscription = false
        (super:)OnEndSimulation()

    OnReceive<override>(SceneEvent:scene_event):logic =
        if (Changed := gimmick_presence_changed_event[SceneEvent], Changed.Sender = Entity, Surface := Entity.GetComponent[character_surface_component]):
            Surface.SetActive(Changed.Touchable)
        false

    OnContact<private>(Payload:tuple(character_motor_component, character_surface_contact)):void =
        if (Payload(1) = Contact, Agent := Payload(0).FindOwner[]):
            Entity.SendActivatedBy(Agent)
