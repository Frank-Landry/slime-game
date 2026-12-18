# skill_manager.gd
class_name SkillManager
extends Node

# Core combat signals
signal on_hit(ctx: CombatContext)
signal on_kill(ctx: CombatContext)
signal on_take_damage(ctx: CombatContext)

@export var skills: Array[SkillData] = []
@export var modifiers: Array[StatModifier] = [] # Permanent/passive modifiers

# Internal tracker for timed modifiers: Array of { "mod": StatModifier, "time_left": float }
var _active_timed_modifiers: Array[Dictionary] = []
# Internal tracker for periodic modifiers, eg Damage over Time
var _active_periodic_effects: Array[Dictionary] = []

func get_move_speed(base_speed: float) -> float:
	var final_speed := base_speed
	var flat_total := 0.0
	var mult_total := 1.0

	for mod in _get_all_modifiers():
		if mod.phase == StatModifier.Phase.MOVE_SPEED:
			flat_total += mod.flat_bonus
			mult_total *= mod.multiplier

	return (final_speed + flat_total) * mult_total
	
func _ready() -> void:
	# Route signals directly to the trigger dispatcher
	on_hit.connect(_on_trigger.bind(SkillData.TriggerType.ON_HIT))
	on_kill.connect(_on_trigger.bind(SkillData.TriggerType.ON_KILL))
	on_take_damage.connect(_on_trigger.bind(SkillData.TriggerType.ON_TAKE_DAMAGE))
	for skill : SkillData in skills:
		if skill and skill.trigger == SkillData.TriggerType.MANUAL: # Or add a PASSIVE trigger type
			for effect in skill.effects:
				if effect is EffectApplyModifier and effect.modifier.duration <= 0.0:
					add_modifier(effect.modifier)

func _process(delta: float) -> void:
	# Tick down timed modifiers backwards so we can safely remove expired ones
	for i in range(_active_timed_modifiers.size() - 1, -1, -1):
		var entry := _active_timed_modifiers[i]
		entry.time_left -= delta
		if entry.time_left <= 0.0:
			_active_timed_modifiers.remove_at(i)
	# 2. Periodic Effect (DoT / HoT) loop
	for i in range(_active_periodic_effects.size() - 1, -1, -1):
		var entry := _active_periodic_effects[i]
		entry.time_left -= delta
		entry.tick_timer -= delta

		if entry.tick_timer <= 0.0:
			entry.tick_timer += entry.effect.tick_interval
			_execute_periodic_tick(entry)

		if entry.time_left <= 0.0:
			_active_periodic_effects.remove_at(i)
			
func add_periodic_effect(effect: PeriodicEffect, caster: Node) -> void:
	# Check if this effect ID is already active on this entity
	for entry in _active_periodic_effects:
		if entry.effect.id == effect.id and effect.id != &"":
			entry.time_left = effect.duration # Refresh duration
			if entry.stacks < effect.max_stacks:
				entry.stacks += 1
			return

	_active_periodic_effects.append({
		"effect": effect,
		"caster": caster,
		"time_left": effect.duration,
		"tick_timer": effect.tick_interval,
		"stacks": 1
	})

func _execute_periodic_tick(entry: Dictionary) -> void:
	var ctx : CombatContext = CombatContext.new()
	ctx.caster = entry.caster if is_instance_valid(entry.caster) else null
	ctx.target = get_parent()
	
	# Execute tick effects once per stack (or scale damage by entry.stacks if preferred)
	for s in range(entry.stacks):
		for skill_effect : SkillEffect in entry.effect.tick_effects:
			if skill_effect:
				skill_effect.try_execute(ctx)

func _on_trigger(ctx: CombatContext, trigger_type: SkillData.TriggerType) -> void:
	for skill in skills:
		if skill.trigger == trigger_type:
			if skill.trigger_chance < 1.0 and randf() > skill.trigger_chance:
				continue
			skill.execute(ctx)

func add_modifier(mod: StatModifier) -> void:
	if mod.duration <= 0.0:
		if not modifiers.has(mod):
			modifiers.append(mod)
	else:
		# Refresh duration if the same modifier ID is already active
		for entry in _active_timed_modifiers:
			if entry.mod.id == mod.id and mod.id != &"":
				entry.time_left = mod.duration
				return
		_active_timed_modifiers.append({ "mod": mod, "time_left": mod.duration })

func calculate_damage(ctx: CombatContext, target_manager: SkillManager) -> float:
	ctx.final_damage = ctx.base_damage

	# Combine permanent + active timed modifiers for both caster and target
	var caster_mods : Array[StatModifier] = _get_all_modifiers()
	for mod in caster_mods:
		if mod.phase == StatModifier.Phase.OUTGOING_DAMAGE:
			mod.apply(ctx)

	var target_mods : Array[StatModifier] = target_manager._get_all_modifiers()
	for mod in target_mods:
		if mod.phase == StatModifier.Phase.INCOMING_DAMAGE:
			mod.apply(ctx)

	return ctx.final_damage

func _get_all_modifiers() -> Array[StatModifier]:
	var all: Array[StatModifier] = modifiers.duplicate()
	for entry in _active_timed_modifiers:
		all.append(entry.mod)
	return all
