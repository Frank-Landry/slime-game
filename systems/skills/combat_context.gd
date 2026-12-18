# combat_context.gd
class_name CombatContext
extends RefCounted

var caster: Node
var target: Node
var skill: SkillData

# Mutable values that effects and passive skills can modify mid-flight
var base_damage: float = 0.0
var damage_type: StringName = &"physical"
var final_damage: float = 0.0
var resource_cost: float = 0.0
var was_crit: bool = false
