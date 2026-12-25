using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { Library.PlayerSystem }

# The tags of SightSystem that extend a tag of another System

# Attached to a player while someone is aiming at them (see sight_component)
sighted_tag<public> := class(player_state_tag):
