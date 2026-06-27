extends Control

var direction: Vector2 = Vector2.ZERO
var is_pressed: bool = false
var touch_index: int = -1
var thumb_offset: Vector2 = Vector2.ZERO

const BASE_RADIUS: float = 55.0
const THUMB_RADIUS: float = 20.0
const MAX_DISTANCE: float = 42.0
const DEADZONE: float = 8.0
const ACTIVATION_RADIUS: float = 130.0

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed and _is_in_joystick_zone(event.position):
			is_pressed = true
			touch_index = event.index
			_update_direction(event.position)
			accept_event()
		elif not event.pressed and event.index == touch_index:
			_reset()
			accept_event()
	elif event is InputEventScreenDrag:
		if event.index == touch_index:
			_update_direction(event.position)
			accept_event()

func _is_in_joystick_zone(screen_pos: Vector2) -> bool:
	var center = global_position + size * 0.5
	return screen_pos.distance_to(center) < ACTIVATION_RADIUS

func _update_direction(screen_pos: Vector2):
	var center = global_position + size * 0.5
	var diff = screen_pos - center
	var dist = diff.length()

	if dist < DEADZONE:
		direction = Vector2.ZERO
		thumb_offset = Vector2.ZERO
	else:
		var clamped = min(dist, MAX_DISTANCE)
		direction = diff / dist * (clamped / MAX_DISTANCE)
		thumb_offset = diff.normalized() * clamped

	queue_redraw()

func _reset():
	direction = Vector2.ZERO
	is_pressed = false
	touch_index = -1
	thumb_offset = Vector2.ZERO
	queue_redraw()

func _draw():
	var center = size * 0.5
	draw_circle(center, BASE_RADIUS, Color(1, 1, 1, 0.12))
	draw_circle(center, BASE_RADIUS, Color(1, 1, 1, 0.25), false, 2.0)

	if is_pressed:
		var thumb_pos = center + thumb_offset
		draw_circle(thumb_pos, THUMB_RADIUS, Color(1, 1, 1, 0.55))
		draw_circle(thumb_pos, THUMB_RADIUS, Color(1, 1, 1, 0.8), false, 2.0)
	else:
		draw_circle(center, THUMB_RADIUS, Color(1, 1, 1, 0.2))
