extends Control

@export_group("Apariencia")
@export var color := Color(1.0, 1.0, 1.0, 0.92)
@export var outline_color := Color(0.0, 0.0, 0.0, 0.65)
@export var base_gap := 5.0
@export var length := 7.0
@export var thickness := 1.6
@export var outline_width := 1.0
@export var show_dot := true
@export var dot_radius := 1.4

@export_group("Apertura dinámica")
@export var jump_spread := 7.0
@export var crouch_spread := 4.5
@export var sprint_spread := 2.0
@export var spread_speed := 14.0
@export var player_path: NodePath

var _current_gap: float = 5.0
var _player: Node = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_current_gap = base_gap
	_player = _find_player()
	if not get_viewport().size_changed.is_connected(queue_redraw):
		get_viewport().size_changed.connect(queue_redraw)
	queue_redraw()


func _find_player() -> Node:
	if not player_path.is_empty():
		var target := get_node_or_null(player_path)
		if target != null:
			return target
	if get_tree() != null and get_tree().current_scene != null:
		return get_tree().current_scene.find_child("Player", true, false)
	return null


func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = _find_player()

	var extra_gap: float = 0.0
	if _player != null:
		var on_floor: bool = true
		if _player.has_method("is_on_floor"):
			on_floor = bool(_player.call("is_on_floor"))
		var is_crouching: bool = bool(_player.get("crouching")) if "crouching" in _player else false
		var is_sprinting: bool = bool(_player.get("sprinting")) if "sprinting" in _player else false

		if not on_floor:
			extra_gap = maxf(extra_gap, jump_spread)
		if is_crouching:
			extra_gap = maxf(extra_gap, crouch_spread)
		if is_sprinting and on_floor and not is_crouching:
			extra_gap = maxf(extra_gap, sprint_spread)

	var target_gap: float = base_gap + extra_gap
	var t: float = 1.0 - exp(-spread_speed * delta)
	var next_gap: float = lerpf(_current_gap, target_gap, t)

	if not is_equal_approx(next_gap, _current_gap):
		_current_gap = next_gap
		queue_redraw()


func _snap(v: Vector2) -> Vector2:
	return Vector2(floor(v.x) + 0.5, floor(v.y) + 0.5)


func _draw() -> void:
	var c: Vector2 = _snap(size * 0.5)
	var dirs: Array[Vector2] = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]

	for dir: Vector2 in dirs:
		var a: Vector2 = c + dir * _current_gap
		var b: Vector2 = c + dir * (_current_gap + length)
		draw_line(a, b, outline_color, thickness + outline_width * 2.0, true)
		draw_line(a, b, color, thickness, true)

	if show_dot:
		draw_circle(c, dot_radius + outline_width * 0.8, outline_color, true)
		draw_circle(c, dot_radius, color, true)
