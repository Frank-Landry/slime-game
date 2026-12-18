# effect_resource_refund.gd
class_name EffectResourceRefund
extends SkillEffect

@export_range(0.0, 1.0) var refund_percent: float = 0.5
@export var resource_name: StringName = &"mana"

func execute(ctx: CombatContext) -> void:
	var refund_amount := ctx.resource_cost * refund_percent
	ctx.caster.restore_resource(resource_name, refund_amount)
