class_name BombPips
extends PipRow
## One pip for each bomb bought, lit while it is ready.
## Sits under the jump pips, in the corner.


func _ready() -> void:
	super()
	Events.bombs_changed.connect(show_charges)
