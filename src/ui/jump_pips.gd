class_name JumpPips
extends PipRow
## One pip for each jump the character has.
## Sits above the bomb pips.


func _ready() -> void:
	super()
	Events.jumps_changed.connect(show_charges)
