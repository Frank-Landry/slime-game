# stat_modifier.gd
class_name StatModifier
extends Resource

enum Phase { OUTGOING_DAMAGE, INCOMING_DAMAGE, MOVE_SPEED }

@export var id: StringName
@export var phase: Phase
@export var damage_type: StringName = &"all" # &"fire", &"physical", or &"all"
@export var multiplier: float = 1.0 
@export var flat_bonus: float = 0.0 # Optional: +2.0 m/s flat speed boost
# Optional duration: <= 0 means permanent (e.g., passive gear/talents)         # 1.5 = +50% dmg, 0.8 = 20% reduction
@export var duration: float = 0.0
func apply(ctx: CombatContext) -> void:
	if damage_type == &"all" or damage_type == ctx.damage_type:
		ctx.final_damage *= multiplier
