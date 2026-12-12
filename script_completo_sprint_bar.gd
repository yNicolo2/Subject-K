extends ProgressBar

@export var player_path: NodePath
@export var vignette_path: NodePath
@export var fade_in_speed: float = 14.0
@export var fade_out_speed: float = 8.0

var _player: Node = null
var _vignette: ColorRect = null
var _vignette_mat: ShaderMaterial = null
var _alpha: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	min_value = 0.0
	max_value = 1.0
	value = 1.0
	modulate.a = 0.0
	visible = false

	_player = _resolve_node(player_path, "Player")
	var vig_node: Node = _resolve_node(vignette_path, "ExhaustionVignette")
	if vig_node is ColorRect:
		_vignette = vig_node as ColorRect
		if _vignette.material is ShaderMaterial:
			_vignette_mat = _vignette.material as ShaderMaterial


func _resolve_node(path: NodePath, fallback_name: String) -> Node:
	if not path.is_empty():
		var n: Node = get_node_or_null(path)
		if n != null:
			return n
	var root: Node = get_tree().current_scene
	if root != null:
		return root.find_child(fallback_name, true, false)
	return null


func _process(delta: float) -> void:
	if _player == null:
		return

	var is_sprinting: bool = bool(_player.get("sprinting"))
	var stamina_ratio: float = float(_player.get("stamina_ratio"))
	var fatigue_level: float = float(_player.get("fatigue_level"))
	var breath_pulse: float = float(_player.get("breath_pulse"))

	value = stamina_ratio

	# Mostrar la barra únicamente mientras corres
	var target_alpha: float = 1.0 if is_sprinting else 0.0
	var speed: float = fade_in_speed if is_sprinting else fade_out_speed
	_alpha = lerpf(_alpha, target_alpha, 1.0 - exp(-speed * delta))
	modulate.a = _alpha
	visible = _alpha > 0.01

	# Oscurecer bordes de pantalla según el agotamiento y el pulso de respiración
	if _vignette_mat != null:
		_vignette_mat.set_shader_parameter("exhaustion", fatigue_level)
		_vignette_mat.set_shader_parameter("pulse", breath_pulse)
