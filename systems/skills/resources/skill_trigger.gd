# skill_effect.gd
class_name SkillTrigger
extends Resource

@export_range(0.0, 1.0) var activation_chance: float = 1.0 # 1.0 = 100%, 0.25 = 25%

func try_execute(ctx: CombatContext) -> void:
	if activation_chance < 1.0 and randf() > activation_chance:
		return
	execute(ctx)

# Override in child scripts
func execute(_ctx: CombatContext) -> void:
	pass
