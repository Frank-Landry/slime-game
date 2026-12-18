# res://systems/skills/resources/periodic_effect.gd
class_name PeriodicEffect
extends Resource

@export var id: StringName             # Used to refresh duration instead of stacking endlessly
@export var duration: float = 5.0      # Total duration in seconds
@export var tick_interval: float = 1.0 # Fires every X seconds
@export var max_stacks: int = 1        # Set > 1 if you want stacking poisons/bleeds

# Reuse your existing SkillEffect building blocks!
@export var tick_effects: Array[SkillEffect] = []
