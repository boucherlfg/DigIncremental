class_name UpgradeData
extends Resource
## Static definition of one upgrade.

@export var id: StringName
@export var display_name: String
@export var base_cost: int = 10
@export var cost_growth: float = 1.5
@export var coins_per_dig_bonus: int = 1


## Price of the next level when `level` levels are already owned.
func cost_for(level: int) -> int:
	return roundi(base_cost * pow(cost_growth, level))
