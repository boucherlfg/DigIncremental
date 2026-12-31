class_name AimRay
extends RefCounted
## A ray from the character toward the pointed spot, passed along in events so
## that whatever stands on it can shorten it or claim it.

var start: Vector2
## The spot the player points at, however far.
var pointed: Vector2
## Where the ray stops: the pointed spot, or short of it if out of reach or blocked.
var end: Vector2
## Set by something on the ray that reacts to a click itself, instead of being mined.
var action := Callable()


func _init(from: Vector2, toward: Vector2, reach: float) -> void:
	start = from
	pointed = toward
	end = from.move_toward(toward, reach)
