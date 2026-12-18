# skill_data.gd
class_name SkillData
extends Resource

@export var id: StringName
@export var display_name: String
@export var trigger: TriggerType = TriggerType.MANUAL
@export_range(0.0, 1.0) var trigger_chance: float = 1.0 # Percent chance for the trigger itself
@export var resource_cost: float = 0.0
@export var cooldown: float = 0.0


# Drag and drop as many effects as you want in the Inspector!
@export var effects: Array[SkillEffect] = []

enum TriggerType {
	MANUAL,          # Player presses a button
	ON_HIT,          # Fires when caster hits a target
	ON_KILL,         # Fires when caster kills a target
	ON_TAKE_DAMAGE   # Fires when caster gets hit
}

func execute(ctx: CombatContext) -> void:
	for effect in effects:
		if effect:
			effect.try_execute(ctx)
