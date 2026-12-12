extends Control

signal external_settings_closed

# ---------------------------------------------------------------------------
# Interruptor visual propio (reemplaza a CheckButton para que todas las filas
# se vean igual y el estado se anime con interpolación suave).
# ---------------------------------------------------------------------------
class ToggleSwitch extends Control:
	var is_on: bool = false
	var _t: float = 0.0
	var _tween: Tween = null
	var _track: StyleBoxFlat = StyleBoxFlat.new()
	var _knob: StyleBoxFlat = StyleBoxFlat.new()

	func _init() -> void:
		custom_minimum_size = Vector2(40.0, 18.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_track.set_border_width_all(1)

	func set_state(value: bool, animate: bool) -> void:
		is_on = value
		var target: float = 1.0 if value else 0.0
		if _tween != null and _tween.is_valid():
			_tween.kill()
		if not animate or not is_inside_tree():
			_t = target
			queue_redraw()
			return
		_tween = create_tween()
		_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_tween.tween_method(_set_t, _t, target, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	func _set_t(value: float) -> void:
		_t = value
		queue_redraw()

	func _draw() -> void:
		var h: float = size.y
		var pad: float = 3.0
		var knob_size: float = h - pad * 2.0
		# Pastilla redondeada: radio = mitad de la altura
		_track.set_corner_radius_all(int(round(h * 0.5)))
		_track.bg_color = Color(0.08, 0.08, 0.09, 0.90).lerp(Color(0.80, 0.12, 0.10, 1.0), _t)
		_track.border_color = Color(1.0, 1.0, 1.0, 0.45).lerp(Color(1.0, 0.45, 0.38, 1.0), _t)
		draw_style_box(_track, Rect2(Vector2.ZERO, size))
		# Botón redondo que se desliza
		_knob.set_corner_radius_all(int(round(knob_size * 0.5)))
		_knob.bg_color = Color(0.70, 0.70, 0.72, 0.95).lerp(Color(1.0, 1.0, 1.0, 1.0), _t)
		var x: float = lerpf(pad, size.x - knob_size - pad, _t)
		draw_style_box(_knob, Rect2(x, pad, knob_size, knob_size))


const SETTINGS_PATH: String = "user://settings.cfg"
const SECTION_GAMEPLAY: String = "gameplay"
const SECTION_AUDIO: String = "audio"
const SECTION_VIDEO: String = "video"

const PRESET_ORDER: PackedStringArray = ["PATATA", "LOW", "MEDIUM", "HIGH", "ULTRA"]

const FPS_ROW_HEIGHT: float = 32.0
const FPS_CAP_MAX: int = 2000

const CRIMSON_ACTIVE: Color = Color(0.56, 0.05, 0.04, 0.88)
const CRIMSON_ACCENT: Color = Color(0.84, 0.14, 0.11, 1.0)
const INK_WHITE: Color = Color(0.95, 0.95, 0.95, 0.96)
const INK_DIM: Color = Color(0.78, 0.78, 0.80, 0.80)
const ROW_BG: Color = Color(0.05, 0.05, 0.06, 0.55)
const ROW_RED: Color = Color(0.56, 0.05, 0.04, 0.88) # reposo: rojo
const ROW_DARK: Color = Color(0.05, 0.05, 0.06, 0.70) # hover: oscuro
const ROW_BORDER: Color = Color(1.0, 1.0, 1.0, 0.14)

@export var player_path: NodePath
@export var play_screen_path: NodePath
@export var fps_label_path: NodePath
@export var gunshot_stream: AudioStream
@export var exit_delay_seconds: float = 0.8
@export var button_spacing: int = 10
@export var anim_duration: float = 0.4
@export var max_blur: float = 1.6
@export var stagger_step: float = 0.045
## Fuente para el texto "ARE YOU SURE?". Si está vacía, usa la fuente de título de PlayScreen.
@export var confirm_font: Font

@onready var dimmer: ColorRect = get_node_or_null("Dimmer") as ColorRect
@onready var main_panel: Control = get_node_or_null("MainPanel") as Control
@onready var settings_panel: Control = get_node_or_null("SettingsPanel") as Control
@onready var resume_button: Button = get_node_or_null("MainPanel/VBoxContainer/ResumeButton") as Button
@onready var settings_button: Button = get_node_or_null("MainPanel/VBoxContainer/SettingsButton") as Button
@onready var quit_button: Button = _find_exit_button()

@onready var sens_label: Label = get_node_or_null("SettingsPanel/VBoxContainer/SensLabel") as Label
@onready var sens_slider: HSlider = get_node_or_null("SettingsPanel/VBoxContainer/SensSlider") as HSlider
@onready var back_button: Button = get_node_or_null("SettingsPanel/VBoxContainer/BackButton") as Button

var _main_menu_button: Button = null
var _volume_label: Label = null
var _volume_slider: HSlider = null
var _graphics_button: Button = null

var _sw_crouch: ToggleSwitch = null
var _sw_fps: ToggleSwitch = null
var _sw_vsync: ToggleSwitch = null
var _fps_cap_input: LineEdit = null
var _rows: Dictionary = {}

var _graphics_panel: Control = null
var _graphics_scroll: ScrollContainer = null
var _graphics_header_label: Label = null
var _graphics_preset_label: Label = null
var _graphics_info_label: Label = null
var _graphics_back_button: Button = null
var _preset_buttons: Dictionary = {}

var _main_header_label: Label = null
var _main_title_label: Label = null
var _settings_header_label: Label = null
var _settings_scroll: ScrollContainer = null
var _scanline_overlay: ColorRect = null
var _gunshot_player: AudioStreamPlayer = null

var _confirm_overlay: Control = null
var _confirm_panel: PanelContainer = null
var _confirm_tag_label: Label = null
var _confirm_msg_label: Label = null
var _confirm_yes_btn: Button = null
var _confirm_no_btn: Button = null
var _pending_action: String = "" # "main_menu" | "exit"
var _is_exiting: bool = false

var _player: Node = null
var _play_screen: Control = null
var _fps_label: Label = null
var _blur_mat: ShaderMaterial = null
var _is_open: bool = false
var _external_settings_mode: bool = false
var _show_fps: bool = true
var _master_volume: float = 1.0
var _vsync_enabled: bool = true
var _fps_cap: int = 0 # 0 = sin límite (Engine.max_fps = 0)
var _graphics_preset: String = "HIGH"
var _syncing_ui: bool = false

var _menu_tween: Tween = null
var _panel_tween: Tween = null
var _confirm_tween: Tween = null
var _flash_rect: ColorRect = null
var _hover_tweens: Dictionary = {}
var _hover_states: Dictionary = {}


func _find_exit_button() -> Button:
	for p in [
		"MainPanel/VBoxContainer/QuitButton",
		"MainPanel/VBoxContainer/ExitButton",
		"VBoxContainer/QuitButton",
		"VBoxContainer/ExitButton"
	]:
		var b: Node = get_node_or_null(p)
		if b is Button:
			return b as Button
	var found_exit: Node = find_child("*Exit*", true, false)
	if found_exit is Button:
		return found_exit as Button
	var found_quit: Node = find_child("*Quit*", true, false)
	if found_quit is Button:
		return found_quit as Button
	return null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_cleanup_legacy_nodes()

	if dimmer != null and dimmer.material is ShaderMaterial:
		_blur_mat = dimmer.material as ShaderMaterial

	_player = _resolve_player()
	_play_screen = _resolve_play_screen()
	_fps_label = _resolve_fps_label()

	_ensure_ui_structure()
	_setup_gunshot_audio()
	_style_horror_interface()
	_connect_signals()
	_load_and_apply_settings()
	_sync_ui_from_targets()
	_update_fps_visibility()
	_set_menu_open(false, true)

	if _main_menu_button == null or quit_button == null:
		push_warning("PauseMenu: no encontré los botones MAIN MENU o EXIT en MainPanel/VBoxContainer.")
	else:
		print("PauseMenu: MAIN MENU -> ", _main_menu_button.get_path(), " | EXIT -> ", quit_button.get_path())

	await get_tree().process_frame
	_refresh_panel_layouts()


func _cleanup_legacy_nodes() -> void:
	for path in [
		"SettingsPanel/VBoxContainer/CrosshairCheck",
		"SettingsPanel/ScrollContainer/VBoxContainer/CrosshairCheck",
		"SideVignette"
	]:
		var node: Node = get_node_or_null(path)
		if node != null:
			node.queue_free()


func _resolve_player() -> Node:
	if not player_path.is_empty():
		var node: Node = get_node_or_null(player_path)
		if node != null:
			return node
	var root: Node = get_tree().current_scene
	if root != null:
		return root.find_child("Player", true, false)
	return null


func _resolve_play_screen() -> Control:
	if not play_screen_path.is_empty():
		var node: Node = get_node_or_null(play_screen_path)
		if node is Control:
			return node as Control
	var root: Node = get_tree().current_scene
	if root != null:
		var found: Node = root.find_child("PlayScreen", true, false)
		if found is Control:
			return found as Control
	return null


func _resolve_fps_label() -> Label:
	if not fps_label_path.is_empty():
		var node: Node = get_node_or_null(fps_label_path)
		if node is Label:
			return node as Label
	var root: Node = get_tree().current_scene
	if root != null:
		var found: Node = root.find_child("FpsLabel", true, false)
		if found is Label:
			return found as Label
	return null


func _setup_gunshot_audio() -> void:
	_gunshot_player = get_node_or_null("GunshotPlayer") as AudioStreamPlayer
	if _gunshot_player == null:
		_gunshot_player = AudioStreamPlayer.new()
		_gunshot_player.name = "GunshotPlayer"
		_gunshot_player.process_mode = Node.PROCESS_MODE_ALWAYS
		_gunshot_player.bus = "Master"
		_gunshot_player.volume_db = 4.0
		add_child(_gunshot_player)

	if gunshot_stream == null:
		gunshot_stream = _find_project_gunshot_stream()
	if gunshot_stream == null:
		gunshot_stream = _build_fallback_gunshot_stream()

	_gunshot_player.stream = gunshot_stream


func _find_project_gunshot_stream() -> AudioStream:
	for preferred_path in [
		"res://sounds/bullet1.wav",
		"res://sounds/bullet2.wav",
		"res://bullet1.wav",
		"res://bullet2.wav"
	]:
		if ResourceLoader.exists(preferred_path):
			var pref_res: Resource = load(preferred_path)
			if pref_res is AudioStream:
				return pref_res as AudioStream

	var keywords: PackedStringArray = ["bullet", "gunshot", "shot", "fire", "shoot", "gun", "disparo", "tiro"]
	var queue: Array[String] = ["res://"]
	while not queue.is_empty():
		var dir_path: String = queue.pop_front()
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while entry != "":
			if entry.begins_with("."):
				entry = dir.get_next()
				continue
			var full_path: String = dir_path.path_join(entry)
			if dir.current_is_dir():
				queue.append(full_path)
			else:
				var lower_name: String = entry.to_lower()
				var is_audio: bool = lower_name.ends_with(".ogg") or lower_name.ends_with(".wav") or lower_name.ends_with(".mp3")
				if is_audio:
					for kw in keywords:
						if lower_name.contains(kw):
							var res: Resource = load(full_path)
							if res is AudioStream:
								return res as AudioStream
			entry = dir.get_next()
	return null


func _build_fallback_gunshot_stream() -> AudioStreamWAV:
	var sample_rate: int = 22050
	var duration_sec: float = 0.35
	var total_samples: int = int(sample_rate * duration_sec)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false

	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var low_pass: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(sample_rate)
		var env: float = exp(-t * 18.0)
		var punch: float = sin(TAU * (145.0 * exp(-t * 15.0) + 30.0) * t) * exp(-t * 28.0) * 0.9
		var white: float = rng.randf_range(-1.0, 1.0)
		low_pass = lerpf(low_pass, white, 0.35)
		var crack: float = (white * 0.55 + low_pass * 0.45) * env * 0.8
		var sample_f: float = clampf(punch + crack, -1.0, 1.0)
		var sample_i: int = int(sample_f * 32767.0)
		pcm.encode_s16(i * 2, sample_i)

	wav.data = pcm
	return wav


func _build_scanline_shader() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform float line_density : hint_range(60.0, 480.0) = 240.0;
uniform float strength : hint_range(0.0, 0.35) = 0.06;
uniform float grain_amount : hint_range(0.0, 0.2) = 0.03;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	float scan = sin(UV.y * line_density * 3.14159265) * 0.5 + 0.5;
	float n = hash21(UV * vec2(1920.0, 1080.0) + vec2(TIME * 37.0, TIME * 19.0)) - 0.5;
	float alpha = (1.0 - scan) * strength + abs(n) * grain_amount;
	COLOR = vec4(0.0, 0.0, 0.0, clamp(alpha, 0.0, 0.18));
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _ensure_ui_structure() -> void:
	if dimmer == null:
		dimmer = ColorRect.new()
		dimmer.name = "Dimmer"
		add_child(dimmer)
		move_child(dimmer, 0)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dimmer.color = Color(0.0, 0.0, 0.0, 0.14)

	if _scanline_overlay == null:
		_scanline_overlay = ColorRect.new()
		_scanline_overlay.name = "ScanlineOverlay"
		_scanline_overlay.material = _build_scanline_shader()
		add_child(_scanline_overlay)
	_scanline_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scanline_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if main_panel == null:
		main_panel = Control.new()
		main_panel.name = "MainPanel"
		add_child(main_panel)
	main_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_panel.clip_contents = false

	_rebuild_pause_menu_content()
	var main_vbox := main_panel.get_node_or_null("VBoxContainer") as Control
	if main_vbox == null:
		main_vbox = VBoxContainer.new()
		main_vbox.name = "VBoxContainer"
		main_panel.add_child(main_vbox)
	main_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vbox.clip_contents = false
	main_vbox.add_theme_constant_override("separation", button_spacing)

	_main_header_label = main_vbox.get_node_or_null("PauseHeaderTag") as Label
	if _main_header_label == null:
		_main_header_label = Label.new()
		_main_header_label.name = "PauseHeaderTag"
		main_vbox.add_child(_main_header_label)
	_main_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_main_title_label = null
	for child in get_children():
		if child is Label and child != _main_header_label:
			var t_upper: String = (child as Label).text.strip_edges().to_upper()
			if t_upper == "PAUSE" or (child as Label).name.to_lower().contains("pause"):
				_main_title_label = child as Label
				if _main_title_label.get_parent() != main_vbox:
					_main_title_label.get_parent().remove_child(_main_title_label)
					main_vbox.add_child(_main_title_label)
				break

	if _main_title_label == null:
		_main_title_label = main_vbox.get_node_or_null("TitleLabel") as Label
	if _main_title_label == null:
		_main_title_label = main_vbox.get_node_or_null("PauseTitleLabel") as Label
	if _main_title_label == null:
		_main_title_label = Label.new()
		_main_title_label.name = "TitleLabel"
		main_vbox.add_child(_main_title_label)
	_main_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if resume_button == null:
		resume_button = main_vbox.get_node_or_null("ResumeButton") as Button
		if resume_button == null:
			resume_button = Button.new()
			resume_button.name = "ResumeButton"
			main_vbox.add_child(resume_button)

	if settings_button == null:
		settings_button = main_vbox.get_node_or_null("SettingsButton") as Button
		if settings_button == null:
			settings_button = Button.new()
			settings_button.name = "SettingsButton"
			main_vbox.add_child(settings_button)

	_main_menu_button = main_vbox.get_node_or_null("MainMenuButton") as Button
	if _main_menu_button == null:
		_main_menu_button = Button.new()
		_main_menu_button.name = "MainMenuButton"
		main_vbox.add_child(_main_menu_button)

	if quit_button == null:
		quit_button = Button.new()
		quit_button.name = "QuitButton"
		main_vbox.add_child(quit_button)
	elif quit_button.get_parent() != main_vbox:
		quit_button.get_parent().remove_child(quit_button)
		main_vbox.add_child(quit_button)

	var idx: int = 0
	for n in [_main_header_label, _main_title_label, resume_button, settings_button, _main_menu_button, quit_button]:
		if n != null and n.get_parent() == main_vbox:
			main_vbox.move_child(n, idx)
			if n is Control:
				(n as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
			idx += 1

	if settings_panel == null:
		settings_panel = Control.new()
		settings_panel.name = "SettingsPanel"
		add_child(settings_panel)
	settings_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_panel.clip_contents = false

	var existing_vbox := settings_panel.get_node_or_null("VBoxContainer") as VBoxContainer
	_settings_scroll = settings_panel.get_node_or_null("ScrollContainer") as ScrollContainer
	if _settings_scroll == null:
		_settings_scroll = ScrollContainer.new()
		_settings_scroll.name = "ScrollContainer"
		settings_panel.add_child(_settings_scroll)
	_settings_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_settings_scroll.clip_contents = false
	_settings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_settings_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var vbar: VScrollBar = _settings_scroll.get_v_scroll_bar()
	if vbar != null:
		vbar.visible = false
		vbar.modulate.a = 0.0

	var set_vbox := _settings_scroll.get_node_or_null("VBoxContainer") as VBoxContainer
	if set_vbox == null:
		set_vbox = VBoxContainer.new()
		set_vbox.name = "VBoxContainer"
		set_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_settings_scroll.add_child(set_vbox)
	set_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	set_vbox.clip_contents = false
	set_vbox.add_theme_constant_override("separation", 6)

	if existing_vbox != null and existing_vbox != set_vbox:
		for child in existing_vbox.get_children():
			existing_vbox.remove_child(child)
			set_vbox.add_child(child)
		existing_vbox.queue_free()

	# Quita los CheckButton y el FpsCapPanel heredados: ahora cada opción es una fila propia.
	for legacy_name in ["CrouchToggleCheck", "FpsCheck", "VsyncCheck", "FpsCapPanel"]:
		var legacy: Node = set_vbox.get_node_or_null(legacy_name)
		if legacy != null:
			set_vbox.remove_child(legacy)
			legacy.queue_free()

	_sw_crouch = ToggleSwitch.new()
	_sw_fps = ToggleSwitch.new()
	_sw_vsync = ToggleSwitch.new()
	_fps_cap_input = LineEdit.new()
	_fps_cap_input.name = "FpsCapInput"
	_fps_cap_input.max_length = 4
	_fps_cap_input.placeholder_text = "0"
	_fps_cap_input.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_cap_input.custom_minimum_size = Vector2(72.0, 22.0)
	_fps_cap_input.mouse_filter = Control.MOUSE_FILTER_STOP
	_fps_cap_input.focus_mode = Control.FOCUS_ALL

	set_vbox.add_child(_make_row("crouch", "Crouch Toggle", _sw_crouch))
	set_vbox.add_child(_make_row("fps", "Show FPS", _sw_fps))
	set_vbox.add_child(_make_row("vsync", "V-Sync", _sw_vsync))
	set_vbox.add_child(_make_row("fpscap", "FPS Cap", _fps_cap_input))

	if sens_label == null:
		sens_label = set_vbox.get_node_or_null("SensLabel") as Label
		if sens_label == null:
			sens_label = Label.new()
			sens_label.name = "SensLabel"
			set_vbox.add_child(sens_label)

	if sens_slider == null:
		sens_slider = set_vbox.get_node_or_null("SensSlider") as HSlider
		if sens_slider == null:
			sens_slider = HSlider.new()
			sens_slider.name = "SensSlider"
			set_vbox.add_child(sens_slider)
	sens_slider.min_value = 0.0002
	sens_slider.max_value = 0.0120
	sens_slider.step = 0.0001

	_volume_label = set_vbox.get_node_or_null("VolumeLabel") as Label
	if _volume_label == null:
		_volume_label = Label.new()
		_volume_label.name = "VolumeLabel"
		set_vbox.add_child(_volume_label)

	_volume_slider = set_vbox.get_node_or_null("VolumeSlider") as HSlider
	if _volume_slider == null:
		_volume_slider = HSlider.new()
		_volume_slider.name = "VolumeSlider"
		set_vbox.add_child(_volume_slider)
	_volume_slider.min_value = 0.0
	_volume_slider.max_value = 1.0
	_volume_slider.step = 0.01

	_graphics_button = set_vbox.get_node_or_null("GraphicsButton") as Button
	if _graphics_button == null:
		_graphics_button = Button.new()
		_graphics_button.name = "GraphicsButton"
		set_vbox.add_child(_graphics_button)

	if back_button == null:
		back_button = set_vbox.get_node_or_null("BackButton") as Button
		if back_button == null:
			back_button = Button.new()
			back_button.name = "BackButton"
			set_vbox.add_child(back_button)

	_settings_header_label = set_vbox.get_node_or_null("SettingsHeaderTag") as Label
	if _settings_header_label == null:
		_settings_header_label = Label.new()
		_settings_header_label.name = "SettingsHeaderTag"
		set_vbox.add_child(_settings_header_label)

	# Orden visual de la pestaña OPTIONS
	var ordered: Array[Node] = [_settings_header_label]
	var settings_title: Node = set_vbox.get_node_or_null("SettingsTitle")
	if settings_title != null:
		ordered.append(settings_title)
	for name_key in ["crouch", "fps", "vsync", "fpscap"]:
		ordered.append(_rows[name_key]["panel"])
	ordered.append_array([sens_label, sens_slider, _volume_label, _volume_slider, _graphics_button, back_button])
	var order_idx: int = 0
	for node in ordered:
		if node != null and node.get_parent() == set_vbox:
			set_vbox.move_child(node, order_idx)
			order_idx += 1

	_build_graphics_panel()
	_build_confirm_overlay()

	if _scanline_overlay != null:
		move_child(_scanline_overlay, get_child_count() - 1)
	for panel_node in [main_panel, settings_panel, _graphics_panel]:
		if panel_node != null and panel_node.get_parent() == self:
			move_child(panel_node, get_child_count() - 1)
	if _confirm_overlay != null and _confirm_overlay.get_parent() == self:
		move_child(_confirm_overlay, get_child_count() - 1)
	_build_flash_rect()


# ---------------------------------------------------------------------------
# Reconstruye el menú de pausa en código: borra los nodos sobrantes de la escena
# (Labels sueltos en la raíz, botones duplicados) y crea RESUME, OPTIONS, MAIN MENU
# y EXIT en orden, con nombres fijos. Las señales se conectan en _connect_signals().
func _rebuild_pause_menu_content() -> void:
	for child in get_children():
		if child is Label:
			print("PauseMenu: quito Label sobrante -> ", child.name)
			remove_child(child)
			child.queue_free()
	if main_panel == null:
		return
	for child in main_panel.get_children():
		main_panel.remove_child(child)
		child.queue_free()

	var vbox := Control.new()
	vbox.name = "VBoxContainer"
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", button_spacing)
	main_panel.add_child(vbox)

	_main_header_label = _make_menu_label("PauseHeaderTag", "> SYSTEM // PAUSED", 12, CRIMSON_ACCENT)
	_main_title_label = _make_menu_label("TitleLabel", "PAUSE", 32, INK_WHITE)
	_main_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	resume_button = _make_menu_button("ResumeButton", "RESUME", false)
	settings_button = _make_menu_button("SettingsButton", "OPTIONS", false)
	_main_menu_button = _make_menu_button("MainMenuButton", "MAIN MENU", false)
	quit_button = _make_menu_button("QuitButton", "EXIT", true)

	for node in [_main_header_label, _main_title_label, resume_button, settings_button, _main_menu_button, quit_button]:
		vbox.add_child(node)


# Posiciona el menú de pausa a mano (sin contenedor): encabezado, título y botones
# en filas fijas. Así el área de clic de cada botón coincide con lo que se dibuja.
func _layout_pause_buttons(root: Control, w: float) -> float:
	var y: float = 0.0
	for child in root.get_children():
		if child is Label:
			var lbl := child as Label
			var lh: float = lbl.get_minimum_size().y
			lbl.position = Vector2(0.0, y)
			lbl.size = Vector2(w, lh)
			y += lh + 4.0
		elif child is Button:
			var btn := child as Button
			btn.position = Vector2(0.0, y)
			btn.size = Vector2(w, 38.0)
			y += 38.0 + button_spacing
	root.position = Vector2.ZERO
	root.size = Vector2(w, y)
	return y


func _make_menu_label(node_name: String, text: String, font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.name = node_name
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_font_size_override("font_size", font_size)
	return lbl


func _make_menu_button(node_name: String, text: String, is_danger: bool) -> Button:
	var btn := Button.new()
	btn.name = node_name
	btn.text = text
	_style_horror_button(btn, 20, is_danger, false)
	return btn


# Destello de disparo: capa a pantalla completa, la más alta del menú.
func _build_flash_rect() -> void:
	if _flash_rect != null:
		_flash_rect.queue_free()
	_flash_rect = ColorRect.new()
	_flash_rect.name = "ShotFlash"
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color.WHITE
	_flash_rect.modulate.a = 0.0
	add_child(_flash_rect)


# Efecto de "te dispararon": blanco instantáneo, sacudida de la pausa y fundido a negro.
func _play_shot_flash(duration: float) -> void:
	if _flash_rect == null:
		return
	var base: Vector2 = main_panel.position if main_panel != null else Vector2.ZERO
	_flash_rect.color = Color.WHITE
	_flash_rect.modulate.a = 0.0

	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_flash_rect, "modulate:a", 1.0, 0.03).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(_flash_rect, "color", Color.BLACK, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	if main_panel != null:
		var shake: Tween = create_tween()
		shake.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		for i in range(10):
			shake.tween_property(main_panel, "position", base + Vector2(randf_range(-10.0, 10.0), randf_range(-7.0, 7.0)), 0.035)
		shake.tween_property(main_panel, "position", base, 0.05)


# Volver al menú principal: fundido a negro antes de cambiar de pantalla.
func _main_menu_transition() -> void:
	if _flash_rect == null:
		_return_to_main_menu()
		return
	_flash_rect.color = Color.BLACK
	_flash_rect.modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_flash_rect, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	var timer: SceneTreeTimer = get_tree().create_timer(0.4, true)
	await timer.timeout
	_return_to_main_menu()


# Filas de opciones: todas comparten el mismo componente visual.
# ---------------------------------------------------------------------------
func _make_row(key: String, label_text: String, right_node: Control) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "%sRow" % key.capitalize().replace(" ", "")
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(0.0, FPS_ROW_HEIGHT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	# Los interruptores solo reaccionan al mouse: si tomaran el foco al hacer clic,
	# se quedaban en estado oscuro ("hover") después de cambiar la opción.
	panel.focus_mode = Control.FOCUS_ALL if key == "fpscap" else Control.FOCUS_NONE

	var sb := StyleBoxFlat.new()
	sb.bg_color = ROW_DARK
	sb.border_width_left = 2
	sb.border_width_bottom = 1
	sb.border_color = ROW_BORDER
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 3.0
	panel.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hbox)

	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", INK_WHITE)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_font_size_override("font_size", 15)
	hbox.add_child(label)

	if right_node != null:
		right_node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(right_node)

	_rows[key] = {"panel": panel, "sb": sb, "label": label, "t": 0.0, "tween": null}

	panel.gui_input.connect(_on_row_gui_input.bind(key))
	panel.mouse_entered.connect(_tween_row.bind(key, true))
	panel.mouse_exited.connect(_on_row_mouse_exited.bind(key))
	panel.focus_entered.connect(_tween_row.bind(key, true))
	panel.focus_exited.connect(_on_row_focus_exited.bind(key))
	return panel


func _row_is_focused(key: String) -> bool:
	if key == "fpscap" and _fps_cap_input != null:
		return _fps_cap_input.has_focus()
	var row: Dictionary = _rows[key]
	var panel: Control = row["panel"]
	return panel.has_focus()


func _row_is_hovered(key: String) -> bool:
	var row: Dictionary = _rows[key]
	var panel: Control = row["panel"]
	return panel.get_global_rect().has_point(get_global_mouse_position())


func _on_row_mouse_exited(key: String) -> void:
	_tween_row(key, _row_is_focused(key))


func _on_row_focus_exited(key: String) -> void:
	_tween_row(key, _row_is_hovered(key))


func _on_row_gui_input(event: InputEvent, key: String) -> void:
	var mb := event as InputEventMouseButton
	var is_click: bool = mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	if is_click or event.is_action_pressed("ui_accept"):
		_activate_row(key)
		get_viewport().set_input_as_handled()


func _activate_row(key: String) -> void:
	match key:
		"crouch":
			_sw_crouch.set_state(not _sw_crouch.is_on, true)
			if _player != null and "crouch_toggle" in _player:
				_player.set("crouch_toggle", _sw_crouch.is_on)
			_save_settings()
		"fps":
			_sw_fps.set_state(not _sw_fps.is_on, true)
			_show_fps = _sw_fps.is_on
			_update_fps_visibility()
			_save_settings()
		"vsync":
			_sw_vsync.set_state(not _sw_vsync.is_on, true)
			_apply_vsync(_sw_vsync.is_on)
			_save_settings()
		"fpscap":
			if _fps_cap_input != null:
				_fps_cap_input.grab_focus()


# Interpola el fondo, el borde, el margen y el color del texto de la fila.
func _tween_row(key: String, active: bool) -> void:
	if not _rows.has(key):
		return
	var row: Dictionary = _rows[key]
	var old: Tween = row["tween"] as Tween
	if old != null and old.is_valid():
		old.kill()
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var target: float = 1.0 if active else 0.0
	tw.tween_method(_apply_row_t.bind(key), float(row["t"]), target, 0.3 if active else 0.38).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	row["tween"] = tw


func _apply_row_t(t: float, key: String) -> void:
	if not _rows.has(key):
		return
	var row: Dictionary = _rows[key]
	row["t"] = t
	var sb: StyleBoxFlat = row["sb"]
	sb.bg_color = ROW_DARK.lerp(ROW_RED, t)
	sb.border_color = ROW_BORDER.lerp(CRIMSON_ACCENT, t)
	sb.content_margin_left = lerpf(10.0, 14.0, t)


func _style_fps_cap_input() -> void:
	if _fps_cap_input == null:
		return
	var clean_le := StyleBoxFlat.new()
	clean_le.bg_color = Color(0.04, 0.04, 0.05, 0.65)
	clean_le.border_width_left = 2
	clean_le.border_width_top = 1
	clean_le.border_width_right = 1
	clean_le.border_width_bottom = 1
	clean_le.border_color = Color(1.0, 1.0, 1.0, 0.24)
	clean_le.set_corner_radius_all(0)
	clean_le.content_margin_left = 6
	clean_le.content_margin_right = 6
	clean_le.content_margin_top = 1
	clean_le.content_margin_bottom = 1

	var active_le := StyleBoxFlat.new()
	active_le.bg_color = Color(0.22, 0.04, 0.04, 0.80)
	active_le.border_width_left = 3
	active_le.border_width_top = 1
	active_le.border_width_right = 1
	active_le.border_width_bottom = 1
	active_le.border_color = CRIMSON_ACCENT
	active_le.set_corner_radius_all(0)
	active_le.content_margin_left = 6
	active_le.content_margin_right = 6
	active_le.content_margin_top = 1
	active_le.content_margin_bottom = 1

	_fps_cap_input.add_theme_stylebox_override("normal", clean_le)
	_fps_cap_input.add_theme_stylebox_override("hover", active_le)
	_fps_cap_input.add_theme_stylebox_override("focus", active_le)
	_fps_cap_input.add_theme_color_override("font_color", INK_WHITE)
	_fps_cap_input.add_theme_color_override("font_placeholder_color", INK_DIM)
	_fps_cap_input.add_theme_color_override("font_selected_color", INK_WHITE)
	_fps_cap_input.add_theme_color_override("selection_color", CRIMSON_ACCENT)
	_fps_cap_input.add_theme_font_size_override("font_size", 15)


# Texto descriptivo bajo cada preset, indentado para alinearse con el nombre.
func _make_preset_desc(preset_name: String) -> Control:
	var descs: Dictionary = {
		"PATATA": "For very low-end PCs: 50% scale, no directional shadows, SSAO or glow.",
		"LOW": "For older PCs: 65% scale, shadows on, no SSAO or glow.",
		"MEDIUM": "Balanced for mid-range PCs: 2X MSAA, SSAO and glow.",
		"HIGH": "High quality for modern PCs: 4X MSAA + FXAA, SSAO and glow.",
		"ULTRA": "Maximum quality: 8X MSAA, SSR and SDFGI. Requires a powerful GPU."
	}
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_bottom", 4)
	var lbl := Label.new()
	lbl.text = str(descs.get(preset_name, ""))
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_color_override("font_color", INK_DIM)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	lbl.add_theme_font_size_override("font_size", 12)
	margin.add_child(lbl)
	return margin


func _build_graphics_panel() -> void:
	if _graphics_panel != null:
		_graphics_panel.queue_free()

	_graphics_panel = Control.new()
	_graphics_panel.name = "GraphicsPanel"
	_graphics_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_graphics_panel.clip_contents = false
	_graphics_panel.visible = false
	add_child(_graphics_panel)

	_graphics_scroll = ScrollContainer.new()
	_graphics_scroll.name = "ScrollContainer"
	_graphics_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_graphics_scroll.clip_contents = false
	_graphics_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_graphics_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_graphics_panel.add_child(_graphics_scroll)

	var gvbar: VScrollBar = _graphics_scroll.get_v_scroll_bar()
	if gvbar != null:
		gvbar.visible = false
		gvbar.modulate.a = 0.0

	var g_vbox := VBoxContainer.new()
	g_vbox.name = "VBoxContainer"
	g_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	g_vbox.clip_contents = false
	g_vbox.add_theme_constant_override("separation", 6)
	_graphics_scroll.add_child(g_vbox)

	_graphics_header_label = Label.new()
	_graphics_header_label.name = "GraphicsHeaderTag"
	_graphics_header_label.text = "> SYSTEM // GRAPHICS"
	_graphics_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_graphics_header_label.add_theme_color_override("font_color", CRIMSON_ACCENT)
	_graphics_header_label.add_theme_font_size_override("font_size", 12)
	g_vbox.add_child(_graphics_header_label)

	var g_title := Label.new()
	g_title.name = "GraphicsTitle"
	g_title.text = "GRAPHICS"
	g_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g_title.add_theme_color_override("font_color", INK_WHITE)
	g_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	g_title.add_theme_constant_override("shadow_offset_x", 2)
	g_title.add_theme_constant_override("shadow_offset_y", 2)
	g_title.add_theme_font_size_override("font_size", 28)
	g_vbox.add_child(g_title)

	_graphics_preset_label = Label.new()
	_graphics_preset_label.name = "CurrentPresetLabel"
	_graphics_preset_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_graphics_preset_label.add_theme_color_override("font_color", CRIMSON_ACCENT)
	_graphics_preset_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_graphics_preset_label.add_theme_constant_override("shadow_offset_y", 1)
	_graphics_preset_label.add_theme_font_size_override("font_size", 14)
	g_vbox.add_child(_graphics_preset_label)

	_preset_buttons.clear()
	for preset_name in PRESET_ORDER:
		var p_btn := Button.new()
		p_btn.name = "Preset_%s" % preset_name
		p_btn.text = preset_name
		_style_horror_button(p_btn, 18, false, false)
		p_btn.pressed.connect(_on_graphics_preset_selected.bind(preset_name))
		g_vbox.add_child(p_btn)
		g_vbox.add_child(_make_preset_desc(preset_name))
		_preset_buttons[preset_name] = p_btn

	_graphics_info_label = Label.new()
	_graphics_info_label.name = "PresetSpecsLabel"
	_graphics_info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_graphics_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_graphics_info_label.add_theme_color_override("font_color", INK_DIM)
	_graphics_info_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_graphics_info_label.add_theme_constant_override("shadow_offset_y", 1)
	_graphics_info_label.add_theme_font_size_override("font_size", 13)
	g_vbox.add_child(_graphics_info_label)

	_graphics_back_button = Button.new()
	_graphics_back_button.name = "GraphicsBackButton"
	_graphics_back_button.text = "BACK"
	_style_horror_button(_graphics_back_button, 18, false, false)
	_graphics_back_button.pressed.connect(_on_graphics_back_pressed)
	g_vbox.add_child(_graphics_back_button)


func _build_confirm_overlay() -> void:
	if _confirm_overlay != null:
		_confirm_overlay.queue_free()

	_confirm_overlay = Control.new()
	_confirm_overlay.name = "ConfirmActionOverlay"
	_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.visible = false
	add_child(_confirm_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.color = Color(0.0, 0.0, 0.0, 0.85)
	_confirm_overlay.add_child(bg)

	_confirm_panel = PanelContainer.new()
	_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.06, 0.95)
	sb.border_width_left = 3
	sb.border_color = CRIMSON_ACCENT
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	_confirm_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_confirm_overlay.add_child(_confirm_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_confirm_panel.add_child(vbox)

	_confirm_tag_label = Label.new()
	_confirm_tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_tag_label.add_theme_color_override("font_color", CRIMSON_ACCENT)
	_confirm_tag_label.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_confirm_tag_label)

	_confirm_msg_label = Label.new()
	_confirm_msg_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_msg_label.add_theme_color_override("font_color", INK_WHITE)
	_confirm_msg_label.add_theme_font_size_override("font_size", 44)
	vbox.add_child(_confirm_msg_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	vbox.add_child(row)

	_confirm_yes_btn = Button.new()
	_confirm_yes_btn.name = "ConfirmYesButton"
	_confirm_yes_btn.text = "YES"
	_style_horror_button(_confirm_yes_btn, 24, true, false)
	_confirm_yes_btn.custom_minimum_size = Vector2(130.0, 40.0)
	_reconnect_button_pressed(_confirm_yes_btn, _on_confirm_yes)
	row.add_child(_confirm_yes_btn)

	_confirm_no_btn = Button.new()
	_confirm_no_btn.name = "ConfirmNoButton"
	_confirm_no_btn.text = "NO"
	_style_horror_button(_confirm_no_btn, 24, false, false)
	_confirm_no_btn.custom_minimum_size = Vector2(130.0, 40.0)
	_reconnect_button_pressed(_confirm_no_btn, _on_confirm_no)
	row.add_child(_confirm_no_btn)


func _style_confirm_choice_button(btn: Button, is_yes: bool) -> void:
	if btn == null:
		return
	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.08, 0.08, 0.09, 0.88)
	normal_sb.border_width_left = 2
	normal_sb.border_width_top = 1
	normal_sb.border_width_right = 1
	normal_sb.border_width_bottom = 1
	normal_sb.border_color = Color(0.84, 0.14, 0.11, 0.60) if is_yes else Color(1.0, 1.0, 1.0, 0.24)
	normal_sb.set_corner_radius_all(0)

	var active_sb := StyleBoxFlat.new()
	active_sb.bg_color = Color(0.68, 0.08, 0.06, 0.96) if is_yes else Color(0.22, 0.22, 0.25, 0.94)
	active_sb.border_width_left = 3
	active_sb.border_width_top = 1
	active_sb.border_width_right = 1
	active_sb.border_width_bottom = 1
	active_sb.border_color = INK_WHITE
	active_sb.set_corner_radius_all(0)

	btn.flat = false
	btn.disabled = false
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.custom_minimum_size = Vector2(115.0, 38.0)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", active_sb)
	btn.add_theme_stylebox_override("pressed", active_sb)
	btn.add_theme_stylebox_override("focus", active_sb)
	btn.add_theme_color_override("font_color", Color(1.0, 0.34, 0.28, 1.0) if is_yes else INK_WHITE)
	btn.add_theme_color_override("font_hover_color", INK_WHITE)
	btn.add_theme_color_override("font_pressed_color", INK_WHITE)
	btn.add_theme_color_override("font_focus_color", INK_WHITE)
	btn.add_theme_font_size_override("font_size", 16)


func _style_horror_button(btn: Button, font_sz: int, is_danger: bool = false, is_selected: bool = false) -> void:
	if btn == null:
		return

	var normal_sb := StyleBoxFlat.new()
	if is_selected:
		normal_sb.bg_color = CRIMSON_ACTIVE
		normal_sb.border_width_left = 4
		normal_sb.border_color = INK_WHITE
	else:
		normal_sb.bg_color = Color(0.05, 0.05, 0.06, 0.55)
		normal_sb.border_width_left = 2
		normal_sb.border_color = Color(0.72, 0.10, 0.09, 0.45) if is_danger else Color(1.0, 1.0, 1.0, 0.18)
	normal_sb.set_corner_radius_all(0)
	normal_sb.content_margin_left = 14 if is_selected else 12
	normal_sb.content_margin_right = 18
	normal_sb.content_margin_top = 6
	normal_sb.content_margin_bottom = 6

	var active_sb := StyleBoxFlat.new()
	active_sb.bg_color = CRIMSON_ACTIVE if not is_danger else Color(0.68, 0.08, 0.06, 0.92)
	active_sb.border_width_left = 4
	active_sb.border_color = INK_WHITE if not is_danger else Color(1.0, 0.32, 0.26, 1.0)
	active_sb.set_corner_radius_all(0)
	active_sb.content_margin_left = 16
	active_sb.content_margin_right = 18
	active_sb.content_margin_top = 6
	active_sb.content_margin_bottom = 6

	btn.flat = true
	btn.disabled = false
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.custom_minimum_size = Vector2(320.0, 38.0)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", active_sb)
	btn.add_theme_stylebox_override("pressed", active_sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var base_color: Color = INK_WHITE if is_selected else (Color(0.95, 0.25, 0.20, 0.94) if is_danger else INK_DIM)
	btn.add_theme_color_override("font_color", base_color)
	btn.add_theme_color_override("font_hover_color", INK_WHITE)
	btn.add_theme_color_override("font_pressed_color", INK_WHITE)
	btn.add_theme_color_override("font_focus_color", INK_WHITE)
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	btn.add_theme_constant_override("shadow_offset_x", 2)
	btn.add_theme_constant_override("shadow_offset_y", 2)
	btn.add_theme_font_size_override("font_size", font_sz)


func _style_horror_slider(slider: HSlider) -> void:
	if slider == null:
		return
	slider.mouse_filter = Control.MOUSE_FILTER_STOP
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size = Vector2(0.0, 20.0)

	var rail := StyleBoxFlat.new()
	rail.bg_color = Color(1.0, 1.0, 1.0, 0.20)
	rail.set_corner_radius_all(0)
	rail.content_margin_top = 2
	rail.content_margin_bottom = 2

	var fill := StyleBoxFlat.new()
	fill.bg_color = CRIMSON_ACCENT
	fill.set_corner_radius_all(0)

	slider.add_theme_stylebox_override("slider", rail)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)


# Hover de botones: los botones viven en un VBoxContainer, que reubica sus hijos
# en cada layout y anula `position`. Por eso se usa `scale` con pivot en el borde
# izquierdo, y se conserva el alpha para no cancelar el fade de entrada.
func _apply_smooth_hover_progress(ctrl: Control, progress: float, is_button: bool) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	var eased: float = sin(clampf(progress, 0.0, 1.0) * PI * 0.5)
	if is_button:
		ctrl.pivot_offset = Vector2(0.0, ctrl.size.y * 0.5)
		ctrl.scale = Vector2.ONE.lerp(Vector2(1.025, 1.025), eased)
		var btn_tint: Color = Color.WHITE.lerp(Color(1.08, 1.03, 1.03, 1.0), eased)
		ctrl.modulate = Color(btn_tint.r, btn_tint.g, btn_tint.b, ctrl.modulate.a)


func _animate_hover_state(ctrl: Control, active: bool, is_button: bool) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	var key: int = ctrl.get_instance_id()
	if _hover_tweens.has(key):
		var prev: Tween = _hover_tweens[key] as Tween
		if prev != null and prev.is_valid():
			prev.kill()

	var current_p: float = float(_hover_states.get(key, 0.0))
	var target_p: float = 1.0 if active else 0.0
	if is_equal_approx(current_p, target_p):
		return
	var dur: float = 0.22 if active else 0.28

	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(
		func(val: float) -> void:
			_hover_states[key] = val
			_apply_smooth_hover_progress(ctrl, val, is_button),
		current_p,
		target_p,
		dur
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if active else Tween.EASE_IN_OUT)
	_hover_tweens[key] = tw


func _style_horror_interface() -> void:
	if main_panel is PanelContainer:
		(main_panel as PanelContainer).add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	if settings_panel is PanelContainer:
		(settings_panel as PanelContainer).add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	if _main_header_label != null:
		_main_header_label.text = "> SYSTEM // PAUSED"
		_main_header_label.add_theme_color_override("font_color", CRIMSON_ACCENT)
		_main_header_label.add_theme_font_size_override("font_size", 12)

	if _main_title_label != null:
		_main_title_label.text = "PAUSE"
		_main_title_label.add_theme_color_override("font_color", INK_WHITE)
		_main_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
		_main_title_label.add_theme_constant_override("shadow_offset_x", 2)
		_main_title_label.add_theme_constant_override("shadow_offset_y", 2)
		_main_title_label.add_theme_font_size_override("font_size", 32)

	if _settings_header_label != null:
		_settings_header_label.text = "> SYSTEM // OPTIONS"
		_settings_header_label.add_theme_color_override("font_color", CRIMSON_ACCENT)
		_settings_header_label.add_theme_font_size_override("font_size", 12)

	var title_node: Node = _settings_scroll.get_node_or_null("VBoxContainer/SettingsTitle") if _settings_scroll != null else null
	if title_node is Label:
		var lbl := title_node as Label
		lbl.text = "OPTIONS"
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_color_override("font_color", INK_WHITE)
		lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
		lbl.add_theme_constant_override("shadow_offset_x", 2)
		lbl.add_theme_constant_override("shadow_offset_y", 2)
		lbl.add_theme_font_size_override("font_size", 28)

	if resume_button != null:
		resume_button.text = "RESUME"
		_style_horror_button(resume_button, 20, false, false)
	if settings_button != null:
		settings_button.text = "OPTIONS"
		_style_horror_button(settings_button, 20, false, false)
	if _main_menu_button != null:
		_main_menu_button.text = "MAIN MENU"
		_style_horror_button(_main_menu_button, 20, false, false)
	if quit_button != null:
		quit_button.text = "EXIT"
		_style_horror_button(quit_button, 20, true, false)

	_style_fps_cap_input()

	if sens_label != null:
		sens_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sens_label.add_theme_color_override("font_color", INK_DIM)
		sens_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
		sens_label.add_theme_constant_override("shadow_offset_y", 1)
		sens_label.add_theme_font_size_override("font_size", 14)
	if _volume_label != null:
		_volume_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_volume_label.add_theme_color_override("font_color", INK_DIM)
		_volume_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
		_volume_label.add_theme_constant_override("shadow_offset_y", 1)
		_volume_label.add_theme_font_size_override("font_size", 14)

	_style_horror_slider(sens_slider)
	_style_horror_slider(_volume_slider)

	if _graphics_button != null:
		_graphics_button.text = "GRAPHICS"
		_style_horror_button(_graphics_button, 18, false, false)

	if back_button != null:
		back_button.text = "BACK"
		_style_horror_button(back_button, 18, false, false)

	_refresh_graphics_ui()
	_refresh_panel_layouts()
	if not resized.is_connected(_refresh_panel_layouts):
		resized.connect(_refresh_panel_layouts)


func _refresh_panel_layouts() -> void:
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		vp = size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return

	var left_margin: float = clampf(vp.x * 0.08, 44.0, 140.0)
	var top_margin: float = clampf(vp.y * 0.05, 24.0, 110.0)

	if main_panel != null:
		var main_vbox := main_panel.get_node_or_null("VBoxContainer") as Control
		var m_w: float = minf(340.0, vp.x * 0.45)
		var m_h: float = maxf(300.0, vp.y * 0.62)
		if main_vbox != null:
			m_h = maxf(m_h, _layout_pause_buttons(main_vbox, m_w))
		main_panel.size = Vector2(m_w, m_h)
		main_panel.position = Vector2(left_margin, top_margin)

	var panel_w: float = minf(430.0, vp.x * 0.50)
	var panel_h: float = maxf(320.0, vp.y - top_margin - 24.0)

	if _settings_scroll != null:
		var set_vbox := _settings_scroll.get_node_or_null("VBoxContainer") as VBoxContainer
		var s_h: float = panel_h
		if set_vbox != null:
			set_vbox.add_theme_constant_override("separation", 6)
			var req_sh: float = set_vbox.get_combined_minimum_size().y + 20.0
			if req_sh > s_h:
				s_h = req_sh
		_settings_scroll.size = Vector2(panel_w, s_h)
		_settings_scroll.custom_minimum_size = Vector2(panel_w, s_h)
		_settings_scroll.scroll_vertical = 0

	if settings_panel != null:
		var final_sh: float = _settings_scroll.size.y if _settings_scroll != null else panel_h
		settings_panel.size = Vector2(panel_w, final_sh)
		settings_panel.position = Vector2(left_margin, top_margin)

	if _graphics_scroll != null:
		var g_vbox := _graphics_scroll.get_node_or_null("VBoxContainer") as VBoxContainer
		var g_h: float = panel_h
		if g_vbox != null:
			g_vbox.add_theme_constant_override("separation", 6)
			var req_gh: float = g_vbox.get_combined_minimum_size().y + 20.0
			if req_gh > g_h:
				g_h = req_gh
		_graphics_scroll.size = Vector2(panel_w, g_h)
		_graphics_scroll.custom_minimum_size = Vector2(panel_w, g_h)
		_graphics_scroll.scroll_vertical = 0

	if _graphics_panel != null:
		var final_gh: float = _graphics_scroll.size.y if _graphics_scroll != null else panel_h
		_graphics_panel.size = Vector2(panel_w, final_gh)
		_graphics_panel.position = Vector2(left_margin, top_margin)

	if _confirm_panel != null:
		_confirm_panel.reset_size()
		var c_min: Vector2 = _confirm_panel.get_combined_minimum_size()
		_confirm_panel.position = Vector2(
			maxf(32.0, (vp.x - c_min.x) * 0.5),
			maxf(32.0, (vp.y - c_min.y) * 0.5)
		)


func _reconnect_button_pressed(btn: Button, target: Callable) -> void:
	if btn == null:
		return
	for conn in btn.pressed.get_connections():
		var callable_obj: Callable = conn["callable"]
		btn.pressed.disconnect(callable_obj)
	btn.pressed.connect(target)


func _get_hover_buttons() -> Array[Button]:
	var arr: Array[Button] = [
		resume_button,
		settings_button,
		_main_menu_button,
		quit_button,
		_graphics_button,
		back_button,
		_graphics_back_button
	]
	for preset_name in PRESET_ORDER:
		if _preset_buttons.has(preset_name):
			arr.append(_preset_buttons[preset_name] as Button)
	return arr


func _connect_signals() -> void:
	_reconnect_button_pressed(resume_button, _on_resume_pressed)
	_reconnect_button_pressed(settings_button, _on_settings_pressed)
	_reconnect_button_pressed(_main_menu_button, _on_main_menu_pressed)
	_reconnect_button_pressed(quit_button, _on_quit_pressed)
	_reconnect_button_pressed(_graphics_button, _on_graphics_pressed)
	_reconnect_button_pressed(back_button, _on_back_pressed)

	if _fps_cap_input != null:
		if not _fps_cap_input.focus_entered.is_connected(_on_fps_cap_focus_entered):
			_fps_cap_input.focus_entered.connect(_on_fps_cap_focus_entered)
		if not _fps_cap_input.focus_exited.is_connected(_on_fps_cap_focus_exited):
			_fps_cap_input.focus_exited.connect(_on_fps_cap_focus_exited)
		if not _fps_cap_input.mouse_entered.is_connected(_tween_row.bind("fpscap", true)):
			_fps_cap_input.mouse_entered.connect(_tween_row.bind("fpscap", true))
		if not _fps_cap_input.mouse_exited.is_connected(_on_row_mouse_exited.bind("fpscap")):
			_fps_cap_input.mouse_exited.connect(_on_row_mouse_exited.bind("fpscap"))
		if not _fps_cap_input.text_changed.is_connected(_on_fps_cap_text_changed):
			_fps_cap_input.text_changed.connect(_on_fps_cap_text_changed)
		if not _fps_cap_input.text_submitted.is_connected(_on_fps_cap_submitted):
			_fps_cap_input.text_submitted.connect(_on_fps_cap_submitted)

	if sens_slider != null and not sens_slider.value_changed.is_connected(_on_sensitivity_changed):
		sens_slider.value_changed.connect(_on_sensitivity_changed)
	if _volume_slider != null and not _volume_slider.value_changed.is_connected(_on_volume_changed):
		_volume_slider.value_changed.connect(_on_volume_changed)

	for btn in _get_hover_buttons():
		if btn != null:
			if not btn.mouse_entered.is_connected(_on_menu_btn_hover):
				btn.mouse_entered.connect(_on_menu_btn_hover.bind(btn, true))
			if not btn.mouse_exited.is_connected(_on_menu_btn_hover):
				btn.mouse_exited.connect(_on_menu_btn_hover.bind(btn, false))
			if not btn.focus_entered.is_connected(_on_menu_btn_hover):
				btn.focus_entered.connect(_on_menu_btn_hover.bind(btn, true))
			if not btn.focus_exited.is_connected(_on_menu_btn_hover):
				btn.focus_exited.connect(_on_menu_btn_hover.bind(btn, false))


func _strip_prefix(raw: String) -> String:
	if raw.begins_with("> "):
		return raw.substr(2)
	return raw


func _on_menu_btn_hover(btn: Button, active: bool) -> void:
	if btn == null:
		return
	var clean_text: String = _strip_prefix(btn.text)
	btn.text = ("> " + clean_text) if active else clean_text
	_animate_hover_state(btn, active, true)


func _on_fps_cap_focus_entered() -> void:
	_tween_row("fpscap", true)


func _on_fps_cap_focus_exited() -> void:
	_tween_row("fpscap", _row_is_hovered("fpscap"))
	if _syncing_ui or _fps_cap_input == null:
		return
	_commit_fps_cap_from_input(_fps_cap_input.text)


func _reset_hover_visuals() -> void:
	for btn in _get_hover_buttons():
		if btn != null and is_instance_valid(btn):
			btn.text = _strip_prefix(btn.text)
			_animate_hover_state(btn, false, true)
	for key in _rows.keys():
		_tween_row(key, false)


func _hide_all_subpanels() -> void:
	_reset_hover_visuals()
	if main_panel != null:
		main_panel.visible = false
		main_panel.modulate.a = 1.0
	if settings_panel != null:
		settings_panel.visible = false
		settings_panel.modulate.a = 1.0
	if _graphics_panel != null:
		_graphics_panel.visible = false
		_graphics_panel.modulate.a = 1.0


# Transición de paneles: deslizamiento + fade con curva suave.
func _animate_panel_transition(incoming: Control, slide_dir: float, instant: bool = false) -> void:
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()

	_hide_all_subpanels()
	if incoming == null:
		return

	_refresh_panel_layouts()
	incoming.visible = true
	incoming.modulate.a = 1.0

	if instant:
		return

	var base_x: float = incoming.position.x
	incoming.position.x = base_x + slide_dir * 36.0
	incoming.modulate.a = 0.0

	_panel_tween = create_tween()
	_panel_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_panel_tween.set_parallel(true)
	_panel_tween.tween_property(incoming, "position:x", base_x, anim_duration).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_panel_tween.tween_property(incoming, "modulate:a", 1.0, anim_duration * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


# Entrada escalonada genérica: cada hijo visible aparece con un pequeño retraso.
func _stagger_in(root: Node) -> void:
	if root == null:
		return
	var index: int = 0
	for child in root.get_children():
		if not (child is Control) or not (child as Control).visible:
			continue
		var c: Control = child as Control
		c.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(c, "modulate:a", 1.0, 0.28).set_delay(stagger_step * index).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		index += 1


# Entrada escalonada de los botones del menú al abrir la pausa (solo alpha: los
# botones están en un contenedor, así que no se puede mover su position).
func _stagger_menu_buttons_in() -> void:
	if main_panel == null:
		return
	var vbox: Node = main_panel.get_node_or_null("VBoxContainer")
	if vbox == null:
		return
	var index: int = 0
	for child in vbox.get_children():
		if not (child is Button):
			continue
		var btn: Button = child as Button
		btn.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(btn, "modulate:a", 1.0, 0.26).set_delay(stagger_step * index).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		index += 1


func _apply_master_volume(linear_vol: float) -> void:
	_master_volume = clampf(linear_vol, 0.0, 1.0)
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		if _master_volume <= 0.001:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(_master_volume))


func _apply_vsync(enabled: bool) -> void:
	_vsync_enabled = enabled
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	)


func _apply_fps_cap(cap_value: int) -> void:
	_fps_cap = clampi(cap_value, 0, FPS_CAP_MAX)
	Engine.max_fps = _fps_cap


func _commit_fps_cap_from_input(raw_text: String) -> void:
	var digits_only: String = ""
	for i in range(raw_text.length()):
		var ch: String = raw_text.substr(i, 1)
		if ch >= "0" and ch <= "9":
			digits_only += ch

	var parsed_cap: int = 0
	if digits_only != "":
		parsed_cap = clampi(int(digits_only), 0, FPS_CAP_MAX)

	_apply_fps_cap(parsed_cap)

	if _fps_cap_input != null:
		var formatted: String = str(parsed_cap)
		if _fps_cap_input.text != formatted:
			var prev_sync: bool = _syncing_ui
			_syncing_ui = true
			_fps_cap_input.text = formatted
			_syncing_ui = prev_sync

	if not _syncing_ui:
		_save_settings()


func _on_fps_cap_text_changed(new_text: String) -> void:
	if _syncing_ui or _fps_cap_input == null:
		return
	var filtered: String = ""
	for i in range(new_text.length()):
		var ch: String = new_text.substr(i, 1)
		if ch >= "0" and ch <= "9":
			filtered += ch
	if filtered != new_text:
		var caret: int = mini(_fps_cap_input.caret_column, filtered.length())
		_fps_cap_input.text = filtered
		_fps_cap_input.caret_column = caret
	if filtered == "":
		_apply_fps_cap(0)
	else:
		_apply_fps_cap(clampi(int(filtered), 0, FPS_CAP_MAX))
	_save_settings()


func _on_fps_cap_submitted(new_text: String) -> void:
	_commit_fps_cap_from_input(new_text)
	if _fps_cap_input != null:
		_fps_cap_input.release_focus()


func _apply_graphics_preset(preset_name: String) -> void:
	var upper: String = preset_name.strip_edges().to_upper()
	if not PRESET_ORDER.has(upper):
		upper = "HIGH"
	_graphics_preset = upper

	var vp: Viewport = get_viewport()

	var scale_3d: float = 1.0
	var msaa_mode: Viewport.MSAA = Viewport.MSAA_4X
	var screen_aa: Viewport.ScreenSpaceAA = Viewport.SCREEN_SPACE_AA_FXAA
	var dir_shadows: bool = true
	var use_ssao: bool = true
	var use_ssr: bool = false
	var use_sdfgi: bool = false
	var use_glow: bool = true

	match _graphics_preset:
		"PATATA":
			scale_3d = 0.50
			msaa_mode = Viewport.MSAA_DISABLED
			screen_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			dir_shadows = false
			use_ssao = false
			use_ssr = false
			use_sdfgi = false
			use_glow = false
		"LOW":
			scale_3d = 0.65
			msaa_mode = Viewport.MSAA_DISABLED
			screen_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			dir_shadows = true
			use_ssao = false
			use_ssr = false
			use_sdfgi = false
			use_glow = false
		"MEDIUM":
			scale_3d = 0.85
			msaa_mode = Viewport.MSAA_2X
			screen_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			dir_shadows = true
			use_ssao = true
			use_ssr = false
			use_sdfgi = false
			use_glow = true
		"HIGH":
			scale_3d = 1.0
			msaa_mode = Viewport.MSAA_4X
			screen_aa = Viewport.SCREEN_SPACE_AA_FXAA
			dir_shadows = true
			use_ssao = true
			use_ssr = false
			use_sdfgi = false
			use_glow = true
		"ULTRA":
			scale_3d = 1.0
			msaa_mode = Viewport.MSAA_8X
			screen_aa = Viewport.SCREEN_SPACE_AA_FXAA
			dir_shadows = true
			use_ssao = true
			use_ssr = true
			use_sdfgi = true
			use_glow = true

	if vp != null:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = scale_3d
		vp.msaa_3d = msaa_mode
		vp.screen_space_aa = screen_aa
		vp.use_debanding = _graphics_preset in ["MEDIUM", "HIGH", "ULTRA"]

	var scene_root: Node = get_tree().current_scene
	if scene_root != null:
		for light in scene_root.find_children("*", "DirectionalLight3D", true, false):
			if light is DirectionalLight3D:
				(light as DirectionalLight3D).shadow_enabled = dir_shadows

		for world_env in scene_root.find_children("*", "WorldEnvironment", true, false):
			if world_env is WorldEnvironment and (world_env as WorldEnvironment).environment != null:
				var env: Environment = (world_env as WorldEnvironment).environment
				env.ssao_enabled = use_ssao
				env.ssr_enabled = use_ssr
				env.sdfgi_enabled = use_sdfgi
				env.glow_enabled = use_glow

	_refresh_graphics_ui()


func _refresh_graphics_ui() -> void:
	if _graphics_preset_label != null:
		_graphics_preset_label.text = "ACTIVE PRESET: %s" % _graphics_preset

	if _graphics_info_label != null:
		match _graphics_preset:
			"PATATA":
				_graphics_info_label.text = "3D Scale 50% | MSAA OFF | No Dir Shadows/SSAO/Glow (Max FPS)"
			"LOW":
				_graphics_info_label.text = "3D Scale 65% | MSAA OFF | Shadows ON | No SSAO/Glow"
			"MEDIUM":
				_graphics_info_label.text = "3D Scale 85% | MSAA 2X | Shadows ON | SSAO + Glow"
			"HIGH":
				_graphics_info_label.text = "3D Scale 100% | MSAA 4X + FXAA | Shadows ON | SSAO + Glow"
			"ULTRA":
				_graphics_info_label.text = "3D Scale 100% | MSAA 8X + FXAA | Shadows ON | SSAO + SSR + SDFGI + Glow"

	for preset_name in PRESET_ORDER:
		if _preset_buttons.has(preset_name):
			var btn: Button = _preset_buttons[preset_name] as Button
			var is_active: bool = (preset_name == _graphics_preset)
			btn.text = _strip_prefix(btn.text)
			_style_horror_button(btn, 18, false, is_active)


func _load_and_apply_settings() -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0 and not AudioServer.is_bus_mute(bus_idx):
		_master_volume = clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_idx)), 0.0, 1.0)
	_vsync_enabled = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	_fps_cap = clampi(Engine.max_fps, 0, FPS_CAP_MAX)

	var cfg := ConfigFile.new()
	var err: Error = cfg.load(SETTINGS_PATH)
	if err != OK:
		_apply_master_volume(_master_volume)
		_apply_vsync(_vsync_enabled)
		_apply_fps_cap(_fps_cap)
		_apply_graphics_preset(_graphics_preset)
		_save_settings()
		return

	if _player != null and "crouch_toggle" in _player:
		var saved_crouch: bool = bool(cfg.get_value(SECTION_GAMEPLAY, "crouch_toggle", _player.get("crouch_toggle")))
		_player.set("crouch_toggle", saved_crouch)

	if _player != null and "mouse_sensitivity" in _player:
		var saved_sens: float = float(cfg.get_value(SECTION_GAMEPLAY, "mouse_sensitivity", _player.get("mouse_sensitivity")))
		_player.set("mouse_sensitivity", saved_sens)

	_show_fps = bool(cfg.get_value(SECTION_GAMEPLAY, "show_fps", true))
	_master_volume = clampf(float(cfg.get_value(SECTION_AUDIO, "master_volume", _master_volume)), 0.0, 1.0)
	_vsync_enabled = bool(cfg.get_value(SECTION_VIDEO, "vsync", _vsync_enabled))
	_fps_cap = clampi(int(cfg.get_value(SECTION_VIDEO, "fps_cap", _fps_cap)), 0, FPS_CAP_MAX)
	_graphics_preset = str(cfg.get_value(SECTION_VIDEO, "graphics_preset", "HIGH")).to_upper()

	_apply_master_volume(_master_volume)
	_apply_vsync(_vsync_enabled)
	_apply_fps_cap(_fps_cap)
	_apply_graphics_preset(_graphics_preset)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)

	if _player != null and "crouch_toggle" in _player:
		cfg.set_value(SECTION_GAMEPLAY, "crouch_toggle", bool(_player.get("crouch_toggle")))
	elif _sw_crouch != null:
		cfg.set_value(SECTION_GAMEPLAY, "crouch_toggle", _sw_crouch.is_on)

	if _player != null and "mouse_sensitivity" in _player:
		cfg.set_value(SECTION_GAMEPLAY, "mouse_sensitivity", float(_player.get("mouse_sensitivity")))
	elif sens_slider != null:
		cfg.set_value(SECTION_GAMEPLAY, "mouse_sensitivity", float(sens_slider.value))

	cfg.set_value(SECTION_GAMEPLAY, "show_fps", _show_fps)
	cfg.set_value(SECTION_AUDIO, "master_volume", _master_volume)
	cfg.set_value(SECTION_VIDEO, "vsync", _vsync_enabled)
	cfg.set_value(SECTION_VIDEO, "fps_cap", _fps_cap)
	cfg.set_value(SECTION_VIDEO, "graphics_preset", _graphics_preset)

	var save_err: Error = cfg.save(SETTINGS_PATH)
	if save_err != OK:
		var fallback_path: String = OS.get_user_data_dir().path_join("settings.cfg")
		DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
		cfg.save(fallback_path)


func _sync_ui_from_targets() -> void:
	_syncing_ui = true

	var crouch_value: bool = true
	if _player != null:
		if "crouch_toggle" in _player:
			crouch_value = bool(_player.get("crouch_toggle"))
		if "mouse_sensitivity" in _player:
			var sens: float = float(_player.get("mouse_sensitivity"))
			if sens_slider != null:
				sens_slider.value = sens
			_update_sens_label(sens)
	elif sens_slider != null:
		_update_sens_label(float(sens_slider.value))

	if _sw_crouch != null:
		_sw_crouch.set_state(crouch_value, false)
	if _sw_fps != null:
		_sw_fps.set_state(_show_fps, false)
	if _sw_vsync != null:
		_sw_vsync.set_state(_vsync_enabled, false)
	if _fps_cap_input != null:
		_fps_cap_input.text = str(_fps_cap)
	if _volume_slider != null:
		_volume_slider.value = _master_volume
	_update_volume_label(_master_volume)
	_refresh_graphics_ui()

	_syncing_ui = false


func _update_fps_visibility() -> void:
	if _fps_label != null:
		_fps_label.visible = _show_fps and not _is_open and not _external_settings_mode


func _process(_delta: float) -> void:
	_update_fps_visibility()
	if _fps_label != null and _fps_label.visible:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()


# Diagnóstico (no consume el evento): al hacer clic con el menú abierto, imprime
# qué controles están bajo el cursor. Si MAIN MENU o EXIT no reciben el clic,
# aquí aparecerá el control que se lo queda.
func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or not _is_open:
		return
	var hits: Array[String] = []
	_collect_hits(self, mb.global_position, hits)
	print("PauseMenu clic en ", mb.global_position, " -> bajo el cursor: ", hits)


func _collect_hits(node: Node, pos: Vector2, out: Array[String]) -> void:
	for child in node.get_children():
		if child is Control:
			var c := child as Control
			if c.is_visible_in_tree() and c.mouse_filter != Control.MOUSE_FILTER_IGNORE and c.get_global_rect().has_point(pos):
				out.append("%s(filter=%d)" % [c.get_path(), c.mouse_filter])
		_collect_hits(child, pos, out)


func _gui_input(event: InputEvent) -> void:
	if not _is_open and not _external_settings_mode:
		return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		var scroll_target: ScrollContainer = null
		if _graphics_panel != null and _graphics_panel.visible:
			scroll_target = _graphics_scroll
		elif settings_panel != null and settings_panel.visible:
			scroll_target = _settings_scroll
		if scroll_target != null:
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				scroll_target.scroll_vertical += 36
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				scroll_target.scroll_vertical = maxi(0, scroll_target.scroll_vertical - 36)
				accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if _is_exiting:
		get_viewport().set_input_as_handled()
		return
	if _external_settings_mode:
		return
	if event.is_action_pressed("ui_cancel"):
		if _pending_action != "":
			_on_confirm_no()
		elif _is_open and _graphics_panel != null and _graphics_panel.visible:
			_show_settings_panel()
		elif _is_open and settings_panel != null and settings_panel.visible:
			_show_main_panel()
		elif _is_open:
			_set_menu_open(false)
		elif _play_screen == null or not _play_screen.visible:
			_set_menu_open(true)
		get_viewport().set_input_as_handled()


func _set_blur(val: float) -> void:
	if _blur_mat != null:
		_blur_mat.set_shader_parameter("blur_amount", val)


func _set_menu_open(open: bool, instant: bool = false) -> void:
	if _is_exiting:
		return
	_is_open = open
	_pending_action = ""
	if _confirm_overlay != null:
		_confirm_overlay.visible = false

	mouse_filter = Control.MOUSE_FILTER_STOP if open else Control.MOUSE_FILTER_IGNORE
	get_tree().paused = open
	_update_fps_visibility()

	if _menu_tween != null and _menu_tween.is_valid():
		_menu_tween.kill()

	if open:
		visible = true
		modulate.a = 1.0 if instant else 0.0
		_set_blur(max_blur if instant else 0.0)
		_sync_ui_from_targets()
		_show_main_panel(instant)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

		if not instant:
			_menu_tween = create_tween()
			_menu_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_menu_tween.set_parallel(true)
			_menu_tween.tween_property(self, "modulate:a", 1.0, anim_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			if _blur_mat != null:
				_menu_tween.tween_method(_set_blur, 0.0, max_blur, anim_duration * 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_save_settings()
		if _play_screen == null or not _play_screen.visible:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if instant:
			_set_blur(0.0)
			_hide_all_subpanels()
			visible = false
		else:
			var current_blur: float = float(_blur_mat.get_shader_parameter("blur_amount")) if _blur_mat != null else max_blur
			_menu_tween = create_tween()
			_menu_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_menu_tween.set_parallel(true)
			_menu_tween.tween_property(self, "modulate:a", 0.0, anim_duration * 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			if _blur_mat != null:
				_menu_tween.tween_method(_set_blur, current_blur, 0.0, anim_duration * 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			_menu_tween.chain().tween_callback(func() -> void:
				if not _is_open and not _external_settings_mode and not _is_exiting:
					_hide_all_subpanels()
					visible = false
			)


func open_external_settings() -> void:
	_external_settings_mode = true
	_is_open = false
	_pending_action = ""
	if _confirm_overlay != null:
		_confirm_overlay.visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = true
	modulate.a = 1.0
	if dimmer != null:
		dimmer.visible = false
	_sync_ui_from_targets()
	_animate_panel_transition(settings_panel, 0.0, false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_external_settings() -> void:
	if not _external_settings_mode:
		return
	_external_settings_mode = false
	_save_settings()
	_hide_all_subpanels()
	if dimmer != null:
		dimmer.visible = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	external_settings_closed.emit()


func _show_main_panel(instant: bool = false) -> void:
	var coming_back: bool = settings_panel != null and settings_panel.visible
	_animate_panel_transition(main_panel, -1.0 if coming_back else 0.0, instant)
	if not instant:
		_stagger_menu_buttons_in()


func _show_settings_panel(instant: bool = false) -> void:
	var coming_from_graphics: bool = _graphics_panel != null and _graphics_panel.visible
	if _settings_scroll != null:
		_settings_scroll.scroll_vertical = 0
	_animate_panel_transition(settings_panel, -1.0 if coming_from_graphics else 1.0, instant)
	if not instant and _settings_scroll != null:
		_stagger_in(_settings_scroll.get_node_or_null("VBoxContainer"))


func _show_graphics_panel(instant: bool = false) -> void:
	_refresh_graphics_ui()
	if _graphics_scroll != null:
		_graphics_scroll.scroll_vertical = 0
	_animate_panel_transition(_graphics_panel, 1.0, instant)
	if not instant and _graphics_scroll != null:
		_stagger_in(_graphics_scroll.get_node_or_null("VBoxContainer"))


# Diálogo de confirmación con fade + zoom suave.
func _open_confirmation(action: String, tag_text: String, message_text: String) -> void:
	if _confirm_overlay == null or _confirm_panel == null or _is_exiting:
		return
	_pending_action = action
	if _confirm_tag_label != null:
		_confirm_tag_label.visible = false
		_confirm_tag_label.text = tag_text
	if _confirm_msg_label != null:
		_confirm_msg_label.text = message_text
		# Fuente del Inspector (confirm_font); si está vacía, la de título de PlayScreen
		var brush: Font = confirm_font
		if brush == null and _play_screen != null:
			brush = _play_screen.get("title_font") as Font
		if brush != null:
			_confirm_msg_label.add_theme_font_override("font", brush)

	move_child(_confirm_overlay, get_child_count() - 1)
	_confirm_overlay.visible = true
	_refresh_panel_layouts()

	if _confirm_tween != null and _confirm_tween.is_valid():
		_confirm_tween.kill()
	_confirm_panel.pivot_offset = _confirm_panel.size * 0.5
	_confirm_panel.scale = Vector2(0.94, 0.94)
	_confirm_overlay.modulate.a = 0.0

	_confirm_tween = create_tween()
	_confirm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_confirm_tween.set_parallel(true)
	_confirm_tween.tween_property(_confirm_overlay, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	_confirm_tween.tween_property(_confirm_panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_resume_pressed() -> void:
	_set_menu_open(false)


func _on_settings_pressed() -> void:
	print("PauseMenu: OPTIONS pulsado")
	_show_settings_panel()


func _on_graphics_pressed() -> void:
	_show_graphics_panel()


func _on_graphics_preset_selected(preset_name: String) -> void:
	_apply_graphics_preset(preset_name)
	if not _syncing_ui:
		_save_settings()


func _on_graphics_back_pressed() -> void:
	_save_settings()
	_show_settings_panel()


func _on_main_menu_pressed() -> void:
	print("PauseMenu: MAIN MENU pulsado")
	_open_confirmation("main_menu", "", "ARE YOU SURE?")


func _on_quit_pressed() -> void:
	print("PauseMenu: EXIT pulsado")
	_open_confirmation("exit", "", "ARE YOU SURE?")


func _on_confirm_no() -> void:
	if _is_exiting:
		return
	_pending_action = ""
	if _confirm_overlay != null:
		_confirm_overlay.visible = false


func _on_confirm_yes() -> void:
	if _is_exiting:
		return
	var chosen: String = _pending_action
	_pending_action = ""
	if _confirm_overlay != null:
		_confirm_overlay.visible = false
	_save_settings()

	print("PauseMenu: confirmado -> ", chosen)
	if chosen == "main_menu":
		_main_menu_transition()
	elif chosen == "exit":
		_quit_game()


# Vuelve a la pantalla de inicio: despausa, oculta la pausa y reactiva PlayScreen.
# Si PlayScreen no expone return_to_main_menu(), se recarga la escena como respaldo.
func _return_to_main_menu() -> void:
	_is_open = false
	_external_settings_mode = false
	_pending_action = ""
	_hide_all_subpanels()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if _flash_rect != null:
		_flash_rect.modulate.a = 0.0
	if _play_screen != null and is_instance_valid(_play_screen) and _play_screen.has_method("return_to_main_menu"):
		_play_screen.visible = true
		_play_screen.modulate.a = 1.0
		_play_screen.call("return_to_main_menu")
	else:
		print("PauseMenu: PlayScreen sin return_to_main_menu(); recargando escena.")
		get_tree().reload_current_scene()


# Salida: sonido de disparo, espera breve (corre aunque el árbol esté pausado) y cierre.
func _quit_game() -> void:
	_is_exiting = true
	if _confirm_yes_btn != null:
		_confirm_yes_btn.disabled = true
	if _confirm_no_btn != null:
		_confirm_no_btn.disabled = true

	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, false)
		if AudioServer.get_bus_volume_db(bus_idx) < -20.0:
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(maxf(_master_volume, 0.7)))

	if _gunshot_player != null and _gunshot_player.stream != null:
		_gunshot_player.play()
	_play_shot_flash(maxf(exit_delay_seconds, 0.1))

	var timer: SceneTreeTimer = get_tree().create_timer(maxf(exit_delay_seconds, 0.1) + 0.15, true)
	await timer.timeout
	get_tree().paused = false
	get_tree().quit()


func _on_back_pressed() -> void:
	_save_settings()
	if _external_settings_mode:
		close_external_settings()
	else:
		_show_main_panel()


func _on_sensitivity_changed(value: float) -> void:
	var sens: float = float(value)
	if _player != null and "mouse_sensitivity" in _player:
		_player.set("mouse_sensitivity", sens)
	_update_sens_label(sens)
	if not _syncing_ui:
		_save_settings()


func _on_volume_changed(value: float) -> void:
	_apply_master_volume(float(value))
	_update_volume_label(_master_volume)
	if not _syncing_ui:
		_save_settings()


func _update_sens_label(sens: float) -> void:
	if sens_label != null:
		sens_label.text = "Sensitivity: %.4f" % sens


func _update_volume_label(vol: float) -> void:
	if _volume_label != null:
		_volume_label.text = "Volume: %d%%" % int(round(vol * 100.0))
