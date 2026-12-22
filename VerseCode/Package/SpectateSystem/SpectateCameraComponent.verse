using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Fortnite.com/Devices }
using { Package.SpectateSystem.TooltipKit }

# Role: one camera a spectator can watch through. Set exactly one of the devices
# Placement: an entity below spectate_component (one entity per camera)
# Requirements: the camera device must not add itself to players on start and must not be removed on elimination (settings of the device)
spectate_camera_component<public> := class<final_super>(component):

    # Place in the cycle. Lower comes first
    @editable_number(int):
        ToolTip := SpectateCameraOrderToolTip
        Categories := array{SpectateCategory}
        MinValue := option{-1000}
        MaxValue := option{1000}
    Order<public>:int = 0

    # Orbit camera device (the spectator can turn it)
    @editable:
        ToolTip := SpectateCameraOrbitToolTip
        Categories := array{SpectateCategory}
    Orbit<public>:?gameplay_camera_orbit_device = false

    # Fixed point camera device
    @editable:
        ToolTip := SpectateCameraFixedPointToolTip
        Categories := array{SpectateCategory}
    FixedPoint<public>:?gameplay_camera_fixed_point_device = false

    # Fixed angle camera device
    @editable:
        ToolTip := SpectateCameraFixedAngleToolTip
        Categories := array{SpectateCategory}
    FixedAngle<public>:?gameplay_camera_fixed_angle_device = false

    # Shows this camera to Agent
    AddTo<public>(Agent:agent):void =
        if (Camera := Orbit?):
            Camera.AddTo(Agent)
        if (Camera := FixedPoint?):
            Camera.AddTo(Agent)
        if (Camera := FixedAngle?):
            Camera.AddTo(Agent)

    # Takes this camera away from Agent
    RemoveFrom<public>(Agent:agent):void =
        if (Camera := Orbit?):
            Camera.RemoveFrom(Agent)
        if (Camera := FixedPoint?):
            Camera.RemoveFrom(Agent)
        if (Camera := FixedAngle?):
            Camera.RemoveFrom(Agent)
