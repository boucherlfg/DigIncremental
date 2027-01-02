class_name SkillBonus
extends RefCounted
## Adds up what the bought skills give each effect, as several may share one.

## By effect, then by skill id.
var _parts: Dictionary[StringName, Dictionary] = {}


func take(skill: SkillData, owned: bool) -> void:
	var effect := skill.effect_name()
	if not _parts.has(effect):
		_parts[effect] = {}
	_parts[effect][skill.id] = skill.amount if owned else 0.0


func of(effect: StringName) -> float:
	var total := 0.0
	for part: float in _parts.get(effect, {}).values():
		total += part
	return total
