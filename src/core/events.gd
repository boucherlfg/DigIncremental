## Global event bus (autoload "Events"). Declares signals only: no state, no logic.
extends Node

## The player wants to move: -1 is left, 1 is right, 0 is stop.
signal move_requested(direction: float)
## The player wants to jump.
signal jump_requested
