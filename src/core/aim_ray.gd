class_name AimRay
extends RefCounted
## A ray from the character toward the pointer, passed along in events so that
## whatever stands on it can shorten it or claim it.

var start: Vector2
var end: Vector2
## Set by something on the ray that reacts to a click itself, instead of being mined.
var action := Callable()


func _init(from: Vector2, to: Vector2) -> void:
	start = from
	end = to
