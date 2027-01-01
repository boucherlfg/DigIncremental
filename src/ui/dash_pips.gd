class_name DashPips
extends PipRow
## One pip for each dash bought, lit while it is ready. Nothing until the first.


func _ready() -> void:
	super()
	Events.dashes_changed.connect(show_pips)
