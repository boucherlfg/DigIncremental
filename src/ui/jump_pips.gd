class_name JumpPips
extends PipRow
## One pip for each jump the character has, lit while it is still unused.


func _ready() -> void:
	super()
	Events.jumps_changed.connect(show_pips)
