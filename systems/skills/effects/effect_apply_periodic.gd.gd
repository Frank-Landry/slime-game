# res://systems/skills/effects/effect_apply_periodic.gd
class_name EffectApplyPeriodic
extends SkillEffect

enum TargetType { CASTER, TARGET }

@export var apply_to: TargetType = TargetType.TARGET
@export var periodic_effect: PeriodicEffect

func execute(ctx: CombatContext) -> void:
	var recipient := ctx.caster if apply_to == TargetType.CASTER else ctx.target
	var target_manager := recipient.get_node_or_null("SkillManager") as SkillManager
	if target_manager and periodic_effect:
		target_manager.add_periodic_effect(periodic_effect, ctx.caster)
