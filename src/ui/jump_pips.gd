class_name JumpPips
extends PipRow
## One pip for each jump the character has.
## Sits under the full screen button.


func _ready() -> void:
	super()
	Events.jumps_changed.connect(show_charges)
