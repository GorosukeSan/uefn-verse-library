using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { Library.SceneGraphSystem }

# Tells every gimmick below the receiving entity to return to its initial state (a stage restart)
# Direction: from the sending entity downward (SendDown). Sender: your code (ResetGimmicks). Receivers: every gimmick component. Not consumed
gimmick_reset_event<public> := class(scene_event):

# Notice that a gimmick appeared or disappeared. For parts on the same entity that must follow it (a touch box, a light)
# Direction: from the gimmick's entity downward (SendDown). Sender: SetGimmickPresence. Not consumed
gimmick_presence_changed_event<public> := class(scene_event):
    # The gimmick's entity
    Sender<public>:entity
    # true while it can be touched or stood on
    Touchable<public>:logic

# Returns every gimmick on InEntity and its descendants to its initial state
(InEntity:entity).ResetGimmicks<public>():void =
    InEntity.SendDown(gimmick_reset_event{})

# Shows or hides the meshes on InEntity and below it and makes them solid or passable, then sends gimmick_presence_changed_event. The one place where gimmicks change how they are present
#   ⚠ Unverified: whether a disabled mesh with Collidable off is always ignored by sweep queries (FindSweepHits)
(InEntity:entity).SetGimmickPresence<public>(Visible:logic, Solid:logic, Touchable:logic):void =
    for (Each : InEntity.GetComponents(), Mesh := mesh_component[Each]):
        Mesh.SetPresence(Visible, Solid)
    for (Mesh : InEntity.FindDescendantComponents(mesh_component)):
        Mesh.SetPresence(Visible, Solid)
    InEntity.SendDown(gimmick_presence_changed_event{Sender := InEntity, Touchable := Touchable})

(Mesh:mesh_component).SetPresence<internal>(Visible:logic, Solid:logic):void =
    if (Visible? or Solid?):
        Mesh.Enable()
        set Mesh.Visible = Visible
    else:
        Mesh.Disable()
    set Mesh.Collidable = Solid
