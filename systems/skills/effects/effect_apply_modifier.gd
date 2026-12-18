# effect_apply_modifier.gd
class_name EffectApplyModifier
extends SkillEffect

enum TargetType { CASTER, TARGET }

@export var apply_to: TargetType = TargetType.CASTER
@export var modifier: StatModifier

func execute(ctx: CombatContext) -> void:
	var recipient := ctx.caster if apply_to == TargetType.CASTER else ctx.target
	var target_manager := recipient.get_node_or_null("SkillManager") as SkillManager
	if target_manager and modifier:
		target_manager.add_modifier(modifier)
