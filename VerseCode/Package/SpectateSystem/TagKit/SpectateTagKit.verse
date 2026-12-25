using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { Library.PlayerSystem }

# The tags of SpectateSystem that extend a tag of another System

# Attached to a player while they are spectating (see spectate_component)
spectating_tag<public> := class(player_state_tag):
