extends Control

@export var game_version: String = "0.0.9"
@export var release_stage: String = "ALPHA"
@export var background_image: Texture2D
@export var title_font: FontFile

@export var chapter_1_title: String = "CHAPTER 1: THE INVESTIGATION"
@export var chapter_1_location: String = "Whitby, UK - 10/07/2016"
@export_multiline var chapter_1_briefing: String = (
	"You are a spy heading to an abandoned school to investigate "
	+ "a murder that happened 2 years ago on November 23."
)

@export var chapter_2_title: String = "CHAPTER 2: THE ARCHIVES"
@export var chapter_2_location: String = "North York Moors, UK - 14/07/2016"
@export_multiline var chapter_2_briefing: String = (
	"Following a lead from the abandoned school's basement, you infiltrate "
	+ "a secluded archive facility to uncover who covered up the November 23 murder."
)

@export var chapter_3_title: String = "CHAPTER 3: RECKONING"
@export var chapter_3_location: String = "Whitby Coast, UK - 19/07/2016"
@export_multiline var chapter_3_briefing: String = (
	"With the final evidence in hand, you return to the old coastal grounds "
	+ "where it all began—knowing someone else is already waiting in the dark."
)

@export_multiline var changelog_body: String = (
	"• Improved game performance for low-end PCs, and maps now weigh under 100MB.\n"
	+ "• Added the PlayScreen main menu and blackout narrative transition.\n"
	+ "• Refined spatial audio cues, footsteps, and flashlight falloff in dark corridors.\n"
	+ "• Fixed camera wall-clipping issues and improved mouse/controller responsiveness."
)

@export var blackout_duration: float = 2.0
@export var player_path: NodePath
@export var pause_menu_path: NodePath
@export var base_ambience_path: String = "res://sounds/ambiente.wav"
@export var base_ambience_db: float = -10.0
@export var menu_ambience_sfx: AudioStream
@export var menu_ambience_db: float = -14.0
@export var intro_sfx: AudioStream
@export var intro_sfx_db: float = -4.0
@export var gunshot_sfx: AudioStream
@export var gunshot_sfx_db: float = 0.0
@export var mfl_logo: Texture2D
@export var splash_ps2_filter: bool = false

@onready var _dark_backdrop: ColorRect = get_node_or_null("DarkBackdrop") as ColorRect
@onready var _menu_box: VBoxContainer = get_node_or_null("MenuButtonsBox") as VBoxContainer
@onready var _play_button: Button = get_node_or_null("MenuButtonsBox/PlayButton") as Button
@onready var _settings_button: Button = get_node_or_null("MenuButtonsBox/SettingsButton") as Button
@onready var _quit_button: Button = get_node_or_null("MenuButtonsBox/QuitButton") as Button
@onready var _blackout: Control = get_node_or_null("BlackoutScreen") as Control
@onready var _black_rect: ColorRect = get_node_or_null("BlackoutScreen/BlackRect") as ColorRect
@onready var _center_box: VBoxContainer = get_node_or_null("BlackoutScreen/CenterTextBox") as VBoxContainer
@onready var _location_label: Label = get_node_or_null("BlackoutScreen/CenterTextBox/LocationLabel") as Label
@onready var _briefing_label: Label = get_node_or_null("BlackoutScreen/CenterTextBox/BriefingLabel") as Label

var _player: Node3D = null
var _pause_menu: Node = null
var _base_ambience_player: AudioStreamPlayer = null
var _ambience_player: AudioStreamPlayer = null
var _sfx_player: AudioStreamPlayer = null
var _gunshot_player: AudioStreamPlayer = null

var _bg_texture_rect: TextureRect = null
var _left_gradient_rect: ColorRect = null
var _left_grad_material: ShaderMaterial = null
var _menu_stack: VBoxContainer = null
var _header_group: VBoxContainer = null
var _dossier_tag: Label = null
var _title_label: Label = null
var _studio_label: Label = null
var _version_label: Label = null
var _changelog_button: Button = null
var _resolved_title_font: Font = null

var _load_bar_track: ColorRect = null
var _load_bar_fill: ColorRect = null

var _chapter_select_overlay: Control = null
var _chapter_select_box: VBoxContainer = null
var _chapter_1_button: Button = null
var _chapter_2_button: Button = null
var _chapter_3_button: Button = null
var _chapter_back_button: Button = null

var _chapter_detail_overlay: Control = null
var _chapter_detail_panel: PanelContainer = null
var _chapter_detail_title_label: Label = null
var _chapter_detail_location_label: Label = null
var _chapter_detail_briefing_label: Label = null
var _chapter_detail_play_button: Button = null
var _chapter_detail_dev_label: Label = null
var _chapter_detail_back_button: Button = null
var _selected_chapter: int = 1

var _changelog_overlay: Control = null
var _changelog_panel: PanelContainer = null
var _changelog_header_label: Label = null
var _changelog_body_label: Label = null
var _changelog_close_button: Button = null
var _changelog_tween: Tween = null
var _changelog_btn_tween: Tween = null
var _changelog_scroll: ScrollContainer = null

var _quit_prompt_overlay: Control = null
var _quit_flash_rect: ColorRect = null
var _quit_prompt_box: VBoxContainer = null
var _quit_prompt_label: Label = null
var _quit_yes_button: Button = null
var _quit_no_button: Button = null

var _muted_world_players: Array[AudioStreamPlayer] = []
var _muted_world_players_3d: Array[AudioStreamPlayer3D] = []
var _muted_world_players_2d: Array[AudioStreamPlayer2D] = []

var _button_tweens: Dictionary = {}
var _button_base_x: Dictionary = {}
var _hovered_button: Button = null
var _panel_tweens: Dictionary = {}
var _menu_intro_tween: Tween = null
var _title_tween: Tween = null
var _title_intro_played: bool = false
var _blackout_tween: Tween = null
var _skip_button: Button = null
var _skip_tween: Tween = null
var _skip_used: bool = false
var _splash_layer: ColorRect = null
var _splash_logo: Control = null
var _splash_loading_box: VBoxContainer = null
var _splash_loading_label: Label = null
var _splash_bar_track: ColorRect = null
var _splash_bar_fill: ColorRect = null
var _splash_percent_label: Label = null
var _splash_done: bool = false
var _splash_status_label: Label = null
var _splash_status_index: int = -1
var _quit_tween: Tween = null
var _ambience_fade_tween: Tween = null
var _parallax: Vector2 = Vector2.ZERO

var _game_started: bool = false
var _in_settings: bool = false
var _in_chapter_select: bool = false
var _in_chapter_detail: bool = false
var _in_quit_confirm: bool = false
var _in_changelogs: bool = false
var _quitting_sequence: bool = false
var _menu_elapsed: float = 0.0
var _suspense_elapsed: float = 0.0

const GAME_TITLE: String = "SUBJECT K"
const DOSSIER_TAG: String = "FILE NOV  //  WHITBY"
const STUDIO_CREDIT: String = "Developed by MFL STUDIOS"
const QUIT_CONFIRM_TEXT: String = "Are you sure?"
const DEV_STATUS_TEXT: String = "IN DEVELOPMENT"

const LEFT_FADE_SHADER: String = """
shader_type canvas_item;

uniform float left_strength : hint_range(0.0, 1.0) = 0.78;
uniform float bottom_strength : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	float left_mask = pow(clamp(1.0 - UV.x * 1.65, 0.0, 1.0), 1.45) * left_strength;
	float bottom_mask = pow(clamp((UV.y - 0.65) / 0.35, 0.0, 1.0), 1.6) * bottom_strength;
	float a = clamp(max(left_mask, bottom_mask), 0.0, 0.90);
	COLOR = vec4(0.01, 0.011, 0.014, a);
}
"""


func _ready() -> void:
	randomize()
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = true
	modulate.a = 1.0

	resized.connect(_reposition_menu_stack)

	_resolve_references()
	_resolved_title_font = _find_title_font()
	_setup_audio()
	_mute_other_world_audio()
	_ensure_base_ambience_playing()
	_setup_background()
	_build_menu_layout()
	_build_chapter_select_ui()
	_build_chapter_detail_ui()
	_build_changelog_ui()
	_build_quit_confirmation_ui()
	_configure_blackout_labels()
	_build_skip_button()
	_setup_buttons()
	_reposition_menu_stack()
	_configure_initial_world_state()
	_force_cursor_visible()
	_begin_splash()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and not _game_started and not _quitting_sequence:
		_force_cursor_visible()
		_mute_other_world_audio()
		_ensure_base_ambience_playing()


func _find_title_font() -> Font:
	if title_font != null:
		return title_font
	var candidates: PackedStringArray = _scan_font_files("res://")
	if candidates.size() > 0:
		var loaded: Resource = load(candidates[0])
		if loaded is Font:
			return loaded as Font
	return null


func _scan_font_files(dir_path: String) -> PackedStringArray:
	var found := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if not entry.begins_with("."):
			var full_path: String = dir_path.path_join(entry)
			if dir.current_is_dir():
				for sub in _scan_font_files(full_path):
					found.append(sub)
			else:
				var lower: String = entry.to_lower()
				if lower.ends_with(".ttf") or lower.ends_with(".otf"):
					found.append(full_path)
		entry = dir.get_next()
	return found


func _resolve_references() -> void:
	if not player_path.is_empty():
		_player = get_node_or_null(player_path) as Node3D
	if _player == null and get_tree().current_scene != null:
		_player = get_tree().current_scene.find_child("Player", true, false) as Node3D

	if not pause_menu_path.is_empty():
		_pause_menu = get_node_or_null(pause_menu_path)
	if _pause_menu == null and get_tree().current_scene != null:
		_pause_menu = get_tree().current_scene.find_child("PauseMenu", true, false)

	if _pause_menu != null and _pause_menu.has_signal("external_settings_closed"):
		if not _pause_menu.is_connected("external_settings_closed", _on_external_settings_closed):
			_pause_menu.connect("external_settings_closed", _on_external_settings_closed)


func _is_own_menu_audio(node: Node) -> bool:
	return (
		node == _base_ambience_player
		or node == _ambience_player
		or node == _sfx_player
		or node == _gunshot_player
	)


func _stream_matches_base_ambience(stream: AudioStream) -> bool:
	if stream == null or base_ambience_path.strip_edges().is_empty():
		return false
	return stream.resource_path == base_ambience_path.strip_edges()


func _ensure_base_ambience_playing() -> void:
	if _base_ambience_player == null:
		return
	var target_path: String = base_ambience_path.strip_edges()
	if target_path.is_empty():
		return
	if _base_ambience_player.stream == null and ResourceLoader.exists(target_path):
		var loaded: Resource = load(target_path)
		if loaded is AudioStream:
			_base_ambience_player.stream = loaded as AudioStream
	if _base_ambience_player.stream != null:
		_base_ambience_player.stream_paused = false
		_base_ambience_player.volume_db = base_ambience_db
		if not _base_ambience_player.playing:
			_base_ambience_player.play()


func _mute_other_world_audio() -> void:
	_muted_world_players.clear()
	_muted_world_players_3d.clear()
	_muted_world_players_2d.clear()

	var root: Node = get_tree().current_scene
	if root == null:
		root = get_tree().root
	if root == null:
		return

	_collect_and_mute_recursive(root)


func _collect_and_mute_recursive(node: Node) -> void:
	if not _is_own_menu_audio(node):
		if node is AudioStreamPlayer:
			var asp := node as AudioStreamPlayer
			if _stream_matches_base_ambience(asp.stream):
				if _base_ambience_player == null:
					_base_ambience_player = asp
				asp.stream_paused = false
				if not asp.playing:
					asp.play()
			else:
				asp.stop()
				asp.stream_paused = true
				_muted_world_players.append(asp)
		elif node is AudioStreamPlayer3D:
			var asp3d := node as AudioStreamPlayer3D
			if _stream_matches_base_ambience(asp3d.stream):
				asp3d.stream_paused = false
				if not asp3d.playing:
					asp3d.play()
			else:
				asp3d.stop()
				asp3d.stream_paused = true
				_muted_world_players_3d.append(asp3d)
		elif node is AudioStreamPlayer2D:
			var asp2d := node as AudioStreamPlayer2D
			if _stream_matches_base_ambience(asp2d.stream):
				asp2d.stream_paused = false
				if not asp2d.playing:
					asp2d.play()
			else:
				asp2d.stop()
				asp2d.stream_paused = true
				_muted_world_players_2d.append(asp2d)

	for child in node.get_children():
		_collect_and_mute_recursive(child)


func _unmute_other_world_audio() -> void:
	for asp in _muted_world_players:
		if is_instance_valid(asp):
			asp.stream_paused = false
	for asp3d in _muted_world_players_3d:
		if is_instance_valid(asp3d):
			asp3d.stream_paused = false
	for asp2d in _muted_world_players_2d:
		if is_instance_valid(asp2d):
			asp2d.stream_paused = false

	_muted_world_players.clear()
	_muted_world_players_3d.clear()
	_muted_world_players_2d.clear()


func _setup_audio() -> void:
	var target_path: String = base_ambience_path.strip_edges()
	if not target_path.is_empty() and ResourceLoader.exists(target_path):
		var loaded_base: Resource = load(target_path)
		if loaded_base is AudioStream:
			_base_ambience_player = AudioStreamPlayer.new()
			_base_ambience_player.name = "BaseWorldAmbiencePlayer"
			_base_ambience_player.process_mode = Node.PROCESS_MODE_ALWAYS
			_base_ambience_player.volume_db = base_ambience_db
			_base_ambience_player.stream = loaded_base as AudioStream
			_base_ambience_player.finished.connect(func() -> void:
				if not _quitting_sequence and _base_ambience_player != null and _base_ambience_player.stream != null:
					_base_ambience_player.play()
			)
			add_child(_base_ambience_player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "MenuAmbiencePlayer"
	_ambience_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_ambience_player.volume_db = menu_ambience_db
	if menu_ambience_sfx != null:
		_ambience_player.stream = menu_ambience_sfx
		if not _ambience_player.finished.is_connected(_on_ambience_finished):
			_ambience_player.finished.connect(_on_ambience_finished)
	add_child(_ambience_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "PlayScreenSfxPlayer"
	_sfx_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_sfx_player.volume_db = intro_sfx_db
	if intro_sfx != null:
		_sfx_player.stream = intro_sfx
	add_child(_sfx_player)

	_gunshot_player = AudioStreamPlayer.new()
	_gunshot_player.name = "QuitGunshotPlayer"
	_gunshot_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_gunshot_player.volume_db = gunshot_sfx_db
	if gunshot_sfx != null:
		_gunshot_player.stream = gunshot_sfx
	add_child(_gunshot_player)


func _on_ambience_finished() -> void:
	if _game_started or _quitting_sequence or _in_settings:
		return
	if _ambience_player != null and _ambience_player.stream != null:
		_ambience_player.play()


func _start_menu_ambience() -> void:
	if _ambience_player == null:
		return
	if menu_ambience_sfx != null and _ambience_player.stream != menu_ambience_sfx:
		_ambience_player.stream = menu_ambience_sfx
	if _ambience_player.stream == null:
		return
	if _ambience_fade_tween != null and _ambience_fade_tween.is_valid():
		_ambience_fade_tween.kill()
	_ambience_player.volume_db = menu_ambience_db - 18.0
	if not _ambience_player.playing:
		_ambience_player.play()
	_ambience_fade_tween = create_tween()
	_ambience_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_ambience_fade_tween.tween_property(_ambience_player, "volume_db", menu_ambience_db, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _stop_menu_ambience(fade_sec: float = 0.25) -> void:
	if _ambience_player == null:
		return
	if _ambience_fade_tween != null and _ambience_fade_tween.is_valid():
		_ambience_fade_tween.kill()
	if not _ambience_player.playing:
		return
	if fade_sec <= 0.02:
		_ambience_player.stop()
		return
	_ambience_fade_tween = create_tween()
	_ambience_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_ambience_fade_tween.tween_property(_ambience_player, "volume_db", -50.0, fade_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_ambience_fade_tween.chain().tween_callback(func() -> void:
		if _ambience_player != null:
			_ambience_player.stop()
	)


func _setup_background() -> void:
	for old_name in ["ViewportBlurCopy", "BackgroundBlurRect", "BackgroundShade", "AtmosphereOverlay"]:
		var old_node: Node = get_node_or_null(old_name)
		if old_node != null:
			old_node.queue_free()

	if _dark_backdrop != null:
		_dark_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dark_backdrop.visible = false

	_bg_texture_rect = get_node_or_null("StaticBackground") as TextureRect
	if _bg_texture_rect == null:
		_bg_texture_rect = TextureRect.new()
		_bg_texture_rect.name = "StaticBackground"
		add_child(_bg_texture_rect)
	move_child(_bg_texture_rect, 0)

	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0:
		vp = size

	_bg_texture_rect.anchor_left = 0.0
	_bg_texture_rect.anchor_top = 0.0
	_bg_texture_rect.anchor_right = 0.0
	_bg_texture_rect.anchor_bottom = 0.0
	_bg_texture_rect.position = Vector2.ZERO
	_bg_texture_rect.size = vp
	_bg_texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_texture_rect.texture = background_image
	_bg_texture_rect.visible = background_image != null
	_bg_texture_rect.pivot_offset = vp * 0.5
	_bg_texture_rect.scale = Vector2(1.12, 1.12)

	_left_gradient_rect = get_node_or_null("LeftGradient") as ColorRect
	if _left_gradient_rect == null:
		_left_gradient_rect = ColorRect.new()
		_left_gradient_rect.name = "LeftGradient"
		add_child(_left_gradient_rect)
	move_child(_left_gradient_rect, 1)

	_left_gradient_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_left_gradient_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sh := Shader.new()
	sh.code = LEFT_FADE_SHADER
	_left_grad_material = ShaderMaterial.new()
	_left_grad_material.shader = sh
	_left_grad_material.set_shader_parameter("left_strength", 0.78 if background_image != null else 0.45)
	_left_grad_material.set_shader_parameter("bottom_strength", 0.35 if background_image != null else 0.15)
	_left_gradient_rect.material = _left_grad_material


func _build_menu_layout() -> void:
	for old_name in ["LeftMenuGroup", "ProMenuStack", "CleanMenuStack", "EditorialMenuStack", "MenuStack"]:
		var old_node: Node = get_node_or_null(old_name)
		if old_node != null:
			if _menu_box != null and _menu_box.get_parent() == old_node:
				_menu_box.reparent(self)
			old_node.queue_free()

	_menu_stack = VBoxContainer.new()
	_menu_stack.name = "MenuStack"
	add_child(_menu_stack)
	_menu_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_stack.add_theme_constant_override("separation", 24)

	_header_group = VBoxContainer.new()
	_header_group.name = "DossierHeaderGroup"
	_menu_stack.add_child(_header_group)
	_header_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header_group.add_theme_constant_override("separation", 6)

	_dossier_tag = Label.new()
	_dossier_tag.name = "DossierTagLabel"
	_header_group.add_child(_dossier_tag)
	_dossier_tag.text = DOSSIER_TAG
	_dossier_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dossier_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_dossier_tag.add_theme_color_override("font_color", Color(0.76, 0.25, 0.20, 0.92))
	_dossier_tag.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.96))
	_dossier_tag.add_theme_constant_override("shadow_offset_y", 2)
	if _resolved_title_font != null:
		_dossier_tag.add_theme_font_override("font", _resolved_title_font)
	_dossier_tag.add_theme_font_size_override("font_size", 18)

	_title_label = Label.new()
	_title_label.name = "GameTitleLabel"
	_header_group.add_child(_title_label)
	_title_label.text = GAME_TITLE
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.96))
	_title_label.add_theme_constant_override("shadow_offset_x", 0)
	_title_label.add_theme_constant_override("shadow_offset_y", 4)
	if _resolved_title_font != null:
		_title_label.add_theme_font_override("font", _resolved_title_font)
	_title_label.add_theme_font_size_override("font_size", 74)

	if _menu_box != null:
		if _menu_box.get_parent() != _menu_stack:
			_menu_box.reparent(_menu_stack)
		_menu_box.visible = true
		_menu_box.modulate.a = 1.0
		_menu_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_menu_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_menu_box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		_menu_box.add_theme_constant_override("separation", 6)

	_studio_label = get_node_or_null("StudioCreditLabel") as Label
	if _studio_label == null:
		_studio_label = Label.new()
		_studio_label.name = "StudioCreditLabel"
		add_child(_studio_label)

	_studio_label.text = STUDIO_CREDIT
	_studio_label.visible = true
	_studio_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_studio_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_studio_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_studio_label.anchor_left = 0.0
	_studio_label.anchor_top = 1.0
	_studio_label.anchor_right = 0.0
	_studio_label.anchor_bottom = 1.0
	_studio_label.offset_left = 28.0
	_studio_label.offset_top = -38.0
	_studio_label.offset_right = 320.0
	_studio_label.offset_bottom = -16.0
	_studio_label.remove_theme_font_override("font")
	_studio_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.72))
	_studio_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_studio_label.add_theme_constant_override("shadow_offset_y", 2)
	_studio_label.add_theme_font_size_override("font_size", 13)

	_version_label = get_node_or_null("VersionLabel") as Label
	if _version_label == null:
		_version_label = Label.new()
		_version_label.name = "VersionLabel"
		add_child(_version_label)

	var tag_text: String = release_stage.strip_edges()
	var ver_text: String = ("%s %s" % [game_version.strip_edges(), tag_text]).strip_edges()
	_version_label.text = ver_text
	_version_label.visible = true
	_version_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_version_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_version_label.anchor_left = 1.0
	_version_label.anchor_top = 1.0
	_version_label.anchor_right = 1.0
	_version_label.anchor_bottom = 1.0
	_version_label.offset_left = -260.0
	_version_label.offset_top = -58.0
	_version_label.offset_right = -28.0
	_version_label.offset_bottom = -36.0
	_version_label.remove_theme_font_override("font")
	_version_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.85))
	_version_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_version_label.add_theme_constant_override("shadow_offset_y", 2)
	_version_label.add_theme_font_size_override("font_size", 14)

	_changelog_button = get_node_or_null("ChangelogsButton") as Button
	if _changelog_button == null:
		_changelog_button = Button.new()
		_changelog_button.name = "ChangelogsButton"
		add_child(_changelog_button)

	var empty_sb := StyleBoxEmpty.new()
	empty_sb.content_margin_left = 6
	empty_sb.content_margin_right = 0
	empty_sb.content_margin_top = 2
	empty_sb.content_margin_bottom = 2

	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	hover_sb.set_corner_radius_all(2)
	hover_sb.content_margin_left = 6
	hover_sb.content_margin_right = 0
	hover_sb.content_margin_top = 2
	hover_sb.content_margin_bottom = 2

	_changelog_button.text = "changelogs"
	_changelog_button.visible = true
	_changelog_button.flat = true
	_changelog_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_changelog_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_changelog_button.anchor_left = 1.0
	_changelog_button.anchor_top = 1.0
	_changelog_button.anchor_right = 1.0
	_changelog_button.anchor_bottom = 1.0
	_changelog_button.offset_left = -160.0
	_changelog_button.offset_top = -36.0
	_changelog_button.offset_right = -28.0
	_changelog_button.offset_bottom = -14.0
	_changelog_button.remove_theme_font_override("font")
	_changelog_button.add_theme_stylebox_override("normal", empty_sb)
	_changelog_button.add_theme_stylebox_override("hover", hover_sb)
	_changelog_button.add_theme_stylebox_override("pressed", hover_sb)
	_changelog_button.add_theme_stylebox_override("focus", hover_sb)
	_changelog_button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.65))
	_changelog_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	_changelog_button.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	_changelog_button.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	_changelog_button.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_changelog_button.add_theme_constant_override("shadow_offset_y", 2)
	_changelog_button.add_theme_font_size_override("font_size", 12)
	_changelog_button.mouse_entered.connect(_on_changelog_button_hover.bind(true))
	_changelog_button.mouse_exited.connect(_on_changelog_button_hover.bind(false))
	_changelog_button.pressed.connect(_on_changelog_button_pressed)


func _build_chapter_select_ui() -> void:
	if _chapter_select_overlay != null:
		_chapter_select_overlay.queue_free()

	_chapter_select_overlay = Control.new()
	_chapter_select_overlay.name = "ChapterSelectOverlay"
	_chapter_select_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chapter_select_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_select_overlay.visible = false
	add_child(_chapter_select_overlay)

	_chapter_select_box = VBoxContainer.new()
	_chapter_select_box.name = "ChapterSelectBox"
	_chapter_select_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_select_box.add_theme_constant_override("separation", 10)
	_chapter_select_overlay.add_child(_chapter_select_box)

	var title_lbl := Label.new()
	title_lbl.name = "ChaptersHeaderLabel"
	title_lbl.text = "SELECT CHAPTER"
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_lbl.add_theme_color_override("font_color", Color(0.76, 0.25, 0.20, 0.92))
	title_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.96))
	title_lbl.add_theme_constant_override("shadow_offset_y", 2)
	if _resolved_title_font != null:
		title_lbl.add_theme_font_override("font", _resolved_title_font)
	title_lbl.add_theme_font_size_override("font_size", 22)
	_chapter_select_box.add_child(title_lbl)

	_chapter_1_button = Button.new()
	_chapter_1_button.name = "Chapter1Button"
	_chapter_1_button.text = "CHAPTER 1"
	_apply_clean_white_button(_chapter_1_button, 22)
	_chapter_1_button.custom_minimum_size = Vector2(240.0, 42.0)
	_chapter_1_button.pressed.connect(_on_chapter_selected.bind(1))
	_chapter_select_box.add_child(_chapter_1_button)

	_chapter_2_button = Button.new()
	_chapter_2_button.name = "Chapter2Button"
	_chapter_2_button.text = "CHAPTER 2"
	_apply_clean_white_button(_chapter_2_button, 22)
	_chapter_2_button.custom_minimum_size = Vector2(240.0, 42.0)
	_chapter_2_button.pressed.connect(_on_chapter_selected.bind(2))
	_chapter_select_box.add_child(_chapter_2_button)

	_chapter_3_button = Button.new()
	_chapter_3_button.name = "Chapter3Button"
	_chapter_3_button.text = "CHAPTER 3"
	_apply_clean_white_button(_chapter_3_button, 22)
	_chapter_3_button.custom_minimum_size = Vector2(240.0, 42.0)
	_chapter_3_button.pressed.connect(_on_chapter_selected.bind(3))
	_chapter_select_box.add_child(_chapter_3_button)

	_chapter_back_button = Button.new()
	_chapter_back_button.name = "ChapterBackButton"
	_chapter_back_button.text = "BACK"
	_apply_clean_white_button(_chapter_back_button, 16)
	_chapter_back_button.custom_minimum_size = Vector2(140.0, 36.0)
	_chapter_back_button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.62))
	_chapter_back_button.pressed.connect(_on_chapter_back_pressed)
	_chapter_select_box.add_child(_chapter_back_button)

	for cb in [_chapter_1_button, _chapter_2_button, _chapter_3_button, _chapter_back_button]:
		cb.mouse_entered.connect(_on_button_hover.bind(cb, true))
		cb.mouse_exited.connect(_on_button_hover.bind(cb, false))


func _position_chapter_select() -> void:
	if _chapter_select_box == null:
		return
	_chapter_select_box.reset_size()
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.y <= 0.0:
		vp_size = size
	_chapter_select_box.position = Vector2(72.0, maxf(36.0, (vp_size.y - _chapter_select_box.size.y) * 0.46))


func _build_chapter_detail_ui() -> void:
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.queue_free()

	_chapter_detail_overlay = Control.new()
	_chapter_detail_overlay.name = "ChapterDetailOverlay"
	_chapter_detail_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chapter_detail_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_chapter_detail_overlay.visible = false
	add_child(_chapter_detail_overlay)

	var dim := ColorRect.new()
	dim.name = "ChapterDetailDim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.0, 0.0, 0.0, 0.78)
	_chapter_detail_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.name = "ChapterDetailCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_detail_overlay.add_child(center)

	_chapter_detail_panel = PanelContainer.new()
	_chapter_detail_panel.name = "ChapterDetailPanel"
	_chapter_detail_panel.custom_minimum_size = Vector2(580.0, 0.0)
	_chapter_detail_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(_chapter_detail_panel)

	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.03, 0.032, 0.038, 0.96)
	panel_sb.border_width_left = 1
	panel_sb.border_width_top = 1
	panel_sb.border_width_right = 1
	panel_sb.border_width_bottom = 1
	panel_sb.border_color = Color(1.0, 1.0, 1.0, 0.16)
	panel_sb.set_corner_radius_all(3)
	panel_sb.content_margin_left = 28
	panel_sb.content_margin_right = 28
	panel_sb.content_margin_top = 24
	panel_sb.content_margin_bottom = 22
	_chapter_detail_panel.add_theme_stylebox_override("panel", panel_sb)

	var vbox := VBoxContainer.new()
	vbox.name = "ChapterDetailVBox"
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 12)
	_chapter_detail_panel.add_child(vbox)

	_chapter_detail_title_label = Label.new()
	_chapter_detail_title_label.name = "ChapterDetailTitle"
	_chapter_detail_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_detail_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_detail_title_label.remove_theme_font_override("font")
	if _resolved_title_font != null:
		_chapter_detail_title_label.add_theme_font_override("font", _resolved_title_font)
	_chapter_detail_title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	_chapter_detail_title_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(_chapter_detail_title_label)

	_chapter_detail_location_label = Label.new()
	_chapter_detail_location_label.name = "ChapterDetailLocation"
	_chapter_detail_location_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_detail_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_detail_location_label.remove_theme_font_override("font")
	_chapter_detail_location_label.add_theme_color_override("font_color", Color(0.82, 0.30, 0.24, 0.95))
	_chapter_detail_location_label.add_theme_font_size_override("font_size", 16)
	vbox.add_child(_chapter_detail_location_label)

	_chapter_detail_briefing_label = Label.new()
	_chapter_detail_briefing_label.name = "ChapterDetailBriefing"
	_chapter_detail_briefing_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_detail_briefing_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_detail_briefing_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_chapter_detail_briefing_label.custom_minimum_size = Vector2(520.0, 0.0)
	_chapter_detail_briefing_label.remove_theme_font_override("font")
	_chapter_detail_briefing_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.90))
	_chapter_detail_briefing_label.add_theme_font_size_override("font_size", 16)
	vbox.add_child(_chapter_detail_briefing_label)

	var actions_row := HBoxContainer.new()
	actions_row.name = "ChapterDetailActions"
	actions_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actions_row.alignment = BoxContainer.ALIGNMENT_CENTER
	actions_row.add_theme_constant_override("separation", 18)
	vbox.add_child(actions_row)

	_chapter_detail_back_button = Button.new()
	_chapter_detail_back_button.name = "ChapterDetailBackButton"
	_chapter_detail_back_button.text = "BACK"
	_apply_clean_white_button(_chapter_detail_back_button, 16)
	_chapter_detail_back_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_detail_back_button.custom_minimum_size = Vector2(130.0, 36.0)
	_chapter_detail_back_button.pressed.connect(_on_chapter_detail_back_pressed)
	actions_row.add_child(_chapter_detail_back_button)

	_chapter_detail_play_button = Button.new()
	_chapter_detail_play_button.name = "ChapterDetailPlayButton"
	_chapter_detail_play_button.text = "PLAY"
	_apply_clean_white_button(_chapter_detail_play_button, 16)
	_chapter_detail_play_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_detail_play_button.custom_minimum_size = Vector2(130.0, 36.0)
	_chapter_detail_play_button.pressed.connect(_on_chapter_detail_play_pressed)
	actions_row.add_child(_chapter_detail_play_button)

	_chapter_detail_dev_label = Label.new()
	_chapter_detail_dev_label.name = "ChapterDetailDevStatus"
	_chapter_detail_dev_label.text = DEV_STATUS_TEXT
	_chapter_detail_dev_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_detail_dev_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_detail_dev_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_chapter_detail_dev_label.custom_minimum_size = Vector2(180.0, 36.0)
	_chapter_detail_dev_label.remove_theme_font_override("font")
	_chapter_detail_dev_label.add_theme_color_override("font_color", Color(0.88, 0.25, 0.20, 0.95))
	_chapter_detail_dev_label.add_theme_font_size_override("font_size", 15)
	actions_row.add_child(_chapter_detail_dev_label)


func _populate_chapter_detail(chapter_num: int) -> void:
	_selected_chapter = chapter_num
	var ch_title: String = chapter_1_title
	var ch_loc: String = chapter_1_location
	var ch_brief: String = chapter_1_briefing

	if chapter_num == 2:
		ch_title = chapter_2_title
		ch_loc = chapter_2_location
		ch_brief = chapter_2_briefing
	elif chapter_num == 3:
		ch_title = chapter_3_title
		ch_loc = chapter_3_location
		ch_brief = chapter_3_briefing

	if _chapter_detail_title_label != null:
		_chapter_detail_title_label.text = ch_title
	if _chapter_detail_location_label != null:
		_chapter_detail_location_label.text = ch_loc
	if _chapter_detail_briefing_label != null:
		_chapter_detail_briefing_label.text = ch_brief

	var playable: bool = chapter_num == 1
	if _chapter_detail_play_button != null:
		_chapter_detail_play_button.visible = playable
	if _chapter_detail_dev_label != null:
		_chapter_detail_dev_label.visible = not playable


func _refresh_changelog_content() -> void:
	if _changelog_header_label != null:
		_changelog_header_label.text = "CHANGELOGS  //  %s %s" % [game_version.strip_edges(), release_stage.strip_edges()]
	if _changelog_body_label != null:
		_changelog_body_label.text = changelog_body


# ---------------------------------------------------------------------------
# CHANGELOG (el texto va en un ScrollContainer: el panel ya no se sale de pantalla)
# ---------------------------------------------------------------------------
func _build_changelog_ui() -> void:
	if _changelog_overlay != null:
		_changelog_overlay.queue_free()

	_changelog_overlay = Control.new()
	_changelog_overlay.name = "ChangelogsOverlay"
	_changelog_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_changelog_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_changelog_overlay.visible = false
	add_child(_changelog_overlay)

	var dim := ColorRect.new()
	dim.name = "ChangelogDim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.0, 0.0, 0.0, 0.78)
	_changelog_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.name = "ChangelogCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_changelog_overlay.add_child(center)

	_changelog_panel = PanelContainer.new()
	_changelog_panel.name = "ChangelogPanel"
	_changelog_panel.custom_minimum_size = Vector2(560.0, 0.0)
	_changelog_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_changelog_panel.resized.connect(_on_changelog_panel_resized)
	center.add_child(_changelog_panel)

	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.03, 0.032, 0.038, 0.95)
	panel_sb.border_width_left = 1
	panel_sb.border_width_top = 1
	panel_sb.border_width_right = 1
	panel_sb.border_width_bottom = 1
	panel_sb.border_color = Color(1.0, 1.0, 1.0, 0.16)
	panel_sb.set_corner_radius_all(3)
	panel_sb.content_margin_left = 26
	panel_sb.content_margin_right = 26
	panel_sb.content_margin_top = 22
	panel_sb.content_margin_bottom = 20
	_changelog_panel.add_theme_stylebox_override("panel", panel_sb)

	var vbox := VBoxContainer.new()
	vbox.name = "ChangelogVBox"
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 14)
	_changelog_panel.add_child(vbox)

	_changelog_header_label = Label.new()
	_changelog_header_label.name = "ChangelogHeader"
	_changelog_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_changelog_header_label.remove_theme_font_override("font")
	_changelog_header_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	_changelog_header_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(_changelog_header_label)

	_changelog_scroll = ScrollContainer.new()
	_changelog_scroll.name = "ChangelogScroll"
	_changelog_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_changelog_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_changelog_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_changelog_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_changelog_scroll.custom_minimum_size = Vector2(500.0, 240.0)
	_style_changelog_scrollbar(_changelog_scroll)
	vbox.add_child(_changelog_scroll)

	var pad := MarginContainer.new()
	pad.name = "ChangelogPad"
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 12)
	_changelog_scroll.add_child(pad)

	_changelog_body_label = Label.new()
	_changelog_body_label.name = "ChangelogBody"
	_changelog_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_changelog_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_changelog_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_changelog_body_label.remove_theme_font_override("font")
	_changelog_body_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.88))
	_changelog_body_label.add_theme_font_size_override("font_size", 15)
	pad.add_child(_changelog_body_label)

	_refresh_changelog_content()
	_fit_changelog_height()

	_changelog_close_button = Button.new()
	_changelog_close_button.name = "ChangelogCloseButton"
	_changelog_close_button.text = "CLOSE"
	_apply_clean_white_button(_changelog_close_button, 15)
	_changelog_close_button.custom_minimum_size = Vector2(96.0, 32.0)
	_changelog_close_button.pressed.connect(_on_changelog_close_pressed)
	vbox.add_child(_changelog_close_button)


func _style_changelog_scrollbar(sc: ScrollContainer) -> void:
	var vsb: VScrollBar = sc.get_v_scroll_bar()
	vsb.custom_minimum_size = Vector2(6.0, 0.0)
	var track := StyleBoxEmpty.new()
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color(0.76, 0.25, 0.20, 0.55)
	grab.set_corner_radius_all(3)
	var grab_hi := StyleBoxFlat.new()
	grab_hi.bg_color = Color(0.86, 0.30, 0.25, 0.90)
	grab_hi.set_corner_radius_all(3)
	vsb.add_theme_stylebox_override("scroll", track)
	vsb.add_theme_stylebox_override("scroll_focus", track)
	vsb.add_theme_stylebox_override("grabber", grab)
	vsb.add_theme_stylebox_override("grabber_highlight", grab_hi)
	vsb.add_theme_stylebox_override("grabber_pressed", grab_hi)


func _fit_changelog_height() -> void:
	if _changelog_scroll == null:
		return
	var vp_h: float = get_viewport_rect().size.y
	if vp_h <= 0.0:
		vp_h = size.y
	# Cabecera, botón y márgenes ocupan ~160 px; el resto es para el texto
	_changelog_scroll.custom_minimum_size.y = clampf(vp_h * 0.56, 200.0, 520.0)


func _on_changelog_panel_resized() -> void:
	if _changelog_panel != null:
		_changelog_panel.pivot_offset = _changelog_panel.size * 0.5


func _on_changelog_button_hover(entered: bool) -> void:
	if _changelog_button == null or _game_started or _quitting_sequence:
		return
	if _changelog_btn_tween != null and _changelog_btn_tween.is_valid():
		_changelog_btn_tween.kill()

	var target_right: float = -33.0 if entered else -28.0
	var target_alpha: float = 1.0 if entered else 0.65
	_changelog_btn_tween = create_tween()
	_changelog_btn_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_changelog_btn_tween.set_parallel(true)
	_changelog_btn_tween.tween_property(_changelog_button, "offset_right", target_right, 0.16).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_changelog_btn_tween.tween_property(_changelog_button, "modulate:a", target_alpha, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_changelog_button_pressed() -> void:
	if _game_started or _quitting_sequence or _in_changelogs:
		return
	_in_changelogs = true
	_in_chapter_select = false
	_in_chapter_detail = false
	_fade_hide(_chapter_select_overlay)
	_fade_hide(_chapter_detail_overlay)
	_hide_menu_stack()
	_refresh_changelog_content()
	_fit_changelog_height()
	if _changelog_scroll != null:
		_changelog_scroll.scroll_vertical = 0
	if _changelog_overlay != null and _changelog_panel != null:
		_fade_show(_changelog_overlay, 0.2)
		_changelog_panel.scale = Vector2(0.95, 0.95)
		if _changelog_tween != null and _changelog_tween.is_valid():
			_changelog_tween.kill()
		_changelog_tween = create_tween()
		_changelog_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_changelog_tween.tween_property(_changelog_panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_force_cursor_visible()


func _on_changelog_close_pressed() -> void:
	if not _in_changelogs:
		return
	_in_changelogs = false
	_fade_hide(_changelog_overlay)
	_show_menu_stack()
	_play_menu_entrance_animation()
	_force_cursor_visible()


func _build_quit_confirmation_ui() -> void:
	if _quit_prompt_overlay != null:
		_quit_prompt_overlay.queue_free()

	_quit_prompt_overlay = Control.new()
	_quit_prompt_overlay.name = "QuitConfirmOverlay"
	_quit_prompt_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quit_prompt_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_quit_prompt_overlay.visible = false
	add_child(_quit_prompt_overlay)

	var dim := ColorRect.new()
	dim.name = "QuitDim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.0, 0.0, 0.0, 0.82)
	_quit_prompt_overlay.add_child(dim)

	_quit_prompt_box = VBoxContainer.new()
	_quit_prompt_box.name = "QuitPromptBox"
	_quit_prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_prompt_box.add_theme_constant_override("separation", 18)
	_quit_prompt_overlay.add_child(_quit_prompt_box)

	_quit_prompt_label = Label.new()
	_quit_prompt_label.name = "QuitPromptLabel"
	_quit_prompt_label.text = QUIT_CONFIRM_TEXT
	_quit_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_quit_prompt_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	_quit_prompt_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.98))
	_quit_prompt_label.add_theme_constant_override("shadow_offset_y", 3)
	if _resolved_title_font != null:
		_quit_prompt_label.add_theme_font_override("font", _resolved_title_font)
	_quit_prompt_label.add_theme_font_size_override("font_size", 46)
	_quit_prompt_box.add_child(_quit_prompt_label)

	var choices := HBoxContainer.new()
	choices.name = "QuitChoices"
	choices.mouse_filter = Control.MOUSE_FILTER_IGNORE
	choices.add_theme_constant_override("separation", 28)
	_quit_prompt_box.add_child(choices)

	_quit_yes_button = Button.new()
	_quit_yes_button.name = "QuitYesButton"
	_quit_yes_button.text = "YES"
	_apply_clean_white_button(_quit_yes_button, 22)
	_apply_red_yes_button(_quit_yes_button)
	_quit_yes_button.pressed.connect(_on_quit_yes_pressed)
	choices.add_child(_quit_yes_button)

	_quit_no_button = Button.new()
	_quit_no_button.name = "QuitNoButton"
	_quit_no_button.text = "NO"
	_apply_clean_white_button(_quit_no_button, 22)
	_quit_no_button.pressed.connect(_on_quit_no_pressed)
	choices.add_child(_quit_no_button)

	_quit_flash_rect = ColorRect.new()
	_quit_flash_rect.name = "QuitDramaticFlash"
	_quit_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quit_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_flash_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_quit_flash_rect.modulate.a = 0.0
	_quit_flash_rect.visible = false
	add_child(_quit_flash_rect)

	if _blackout != null:
		move_child(_blackout, get_child_count() - 1)


func _apply_red_yes_button(btn: Button) -> void:
	if btn == null:
		return
	var hover_red_sb := StyleBoxFlat.new()
	hover_red_sb.bg_color = Color(0.85, 0.16, 0.14, 0.14)
	hover_red_sb.set_corner_radius_all(2)
	hover_red_sb.content_margin_left = 4
	hover_red_sb.content_margin_right = 14
	hover_red_sb.content_margin_top = 6
	hover_red_sb.content_margin_bottom = 6

	btn.add_theme_stylebox_override("hover", hover_red_sb)
	btn.add_theme_stylebox_override("pressed", hover_red_sb)
	btn.add_theme_stylebox_override("focus", hover_red_sb)
	btn.add_theme_color_override("font_color", Color(0.92, 0.22, 0.18, 0.95))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.30, 0.25, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.35, 0.30, 1.0))
	btn.add_theme_color_override("font_focus_color", Color(1.0, 0.30, 0.25, 1.0))


func _position_quit_prompt() -> void:
	if _quit_prompt_box == null:
		return
	_quit_prompt_box.reset_size()
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.y <= 0.0:
		vp_size = size
	_quit_prompt_box.position = Vector2(72.0, maxf(36.0, (vp_size.y - _quit_prompt_box.size.y) * 0.46))


func _apply_clean_white_button(btn: Button, font_sz: int) -> void:
	if btn == null:
		return
	var empty_sb := StyleBoxEmpty.new()
	empty_sb.content_margin_left = 4
	empty_sb.content_margin_right = 14
	empty_sb.content_margin_top = 6
	empty_sb.content_margin_bottom = 6

	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	hover_sb.set_corner_radius_all(2)
	hover_sb.content_margin_left = 4
	hover_sb.content_margin_right = 14
	hover_sb.content_margin_top = 6
	hover_sb.content_margin_bottom = 6

	btn.flat = true
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.remove_theme_font_override("font")
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)
	btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.82))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	btn.add_theme_constant_override("shadow_offset_y", 2)
	btn.custom_minimum_size = Vector2(110.0, 38.0)
	btn.add_theme_font_size_override("font_size", font_sz)


func _reposition_menu_stack() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.y <= 0.0:
		vp_size = size
	if _bg_texture_rect != null and vp_size.x > 0.0 and vp_size.y > 0.0:
		_bg_texture_rect.size = vp_size
		_bg_texture_rect.pivot_offset = vp_size * 0.5
	if _menu_stack != null:
		_menu_stack.reset_size()
		var stack_h: float = _menu_stack.size.y
		var target_y: float = maxf(36.0, (vp_size.y - stack_h) * 0.46)
		_menu_stack.position = Vector2(72.0, target_y)
		_menu_stack.pivot_offset = _menu_stack.size * 0.5
	_fit_changelog_height()
	_position_chapter_select()
	_position_quit_prompt()


func _configure_blackout_labels() -> void:
	if _blackout != null:
		_blackout.visible = false
		_blackout.modulate.a = 1.0
		_blackout.mouse_filter = Control.MOUSE_FILTER_STOP

	if _black_rect != null:
		_black_rect.visible = true
		_black_rect.color = Color(0.0, 0.0, 0.0, 1.0)
		_black_rect.modulate.a = 1.0

	if _location_label != null:
		_location_label.text = chapter_1_location
		_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_location_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		_location_label.remove_theme_font_override("font")
		_location_label.add_theme_font_size_override("font_size", 22)
		_location_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		_location_label.modulate.a = 0.0

	if _briefing_label != null:
		_briefing_label.text = chapter_1_briefing
		_briefing_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_briefing_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		_briefing_label.remove_theme_font_override("font")
		_briefing_label.add_theme_font_size_override("font_size", 17)
		_briefing_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.92))
		if _briefing_label.custom_minimum_size.x < 720.0:
			_briefing_label.custom_minimum_size.x = 760.0
		_briefing_label.modulate.a = 0.0

	if _center_box != null:
		_center_box.add_theme_constant_override("separation", 12)
		_center_box.pivot_offset = _center_box.size * 0.5
		_center_box.resized.connect(_on_center_box_resized)
		_center_box.modulate.a = 1.0
		_center_box.scale = Vector2(0.96, 0.96)

		var bar_holder := _center_box.get_node_or_null("LoadBarHolder") as Control
		if bar_holder == null:
			bar_holder = Control.new()
			bar_holder.name = "LoadBarHolder"
			bar_holder.custom_minimum_size = Vector2(340.0, 14.0)
			bar_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_center_box.add_child(bar_holder)

		_load_bar_track = bar_holder.get_node_or_null("LoadBarTrack") as ColorRect
		if _load_bar_track == null:
			_load_bar_track = ColorRect.new()
			_load_bar_track.name = "LoadBarTrack"
			bar_holder.add_child(_load_bar_track)
		_load_bar_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_load_bar_track.position = Vector2(0.0, 6.0)
		_load_bar_track.size = Vector2(340.0, 2.0)
		_load_bar_track.color = Color(1.0, 1.0, 1.0, 0.16)

		_load_bar_fill = _load_bar_track.get_node_or_null("LoadBarFill") as ColorRect
		if _load_bar_fill == null:
			_load_bar_fill = ColorRect.new()
			_load_bar_fill.name = "LoadBarFill"
			_load_bar_track.add_child(_load_bar_fill)
		_load_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_load_bar_fill.position = Vector2(0.0, 0.0)
		_load_bar_fill.size = Vector2(0.0, 2.0)
		_load_bar_fill.color = Color(1.0, 1.0, 1.0, 0.95)


func _on_center_box_resized() -> void:
	if _center_box != null:
		_center_box.pivot_offset = _center_box.size * 0.5


func _apply_button_style(btn: Button) -> void:
	if btn == null:
		return

	var empty_sb := StyleBoxEmpty.new()
	empty_sb.content_margin_left = 4
	empty_sb.content_margin_right = 16
	empty_sb.content_margin_top = 8
	empty_sb.content_margin_bottom = 8

	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = Color(1.0, 1.0, 1.0, 0.05)
	hover_sb.set_corner_radius_all(3)
	hover_sb.content_margin_left = 4
	hover_sb.content_margin_right = 16
	hover_sb.content_margin_top = 8
	hover_sb.content_margin_bottom = 8

	var pressed_sb := StyleBoxFlat.new()
	pressed_sb.bg_color = Color(1.0, 1.0, 1.0, 0.09)
	pressed_sb.set_corner_radius_all(3)
	pressed_sb.content_margin_left = 4
	pressed_sb.content_margin_right = 16
	pressed_sb.content_margin_top = 8
	pressed_sb.content_margin_bottom = 8

	btn.visible = true
	btn.flat = true
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.remove_theme_font_override("font")
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)

	btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.80))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	btn.add_theme_constant_override("shadow_offset_y", 2)

	btn.custom_minimum_size = Vector2(220.0, 40.0)
	btn.add_theme_font_size_override("font_size", 20)


# ---------------------------------------------------------------------------
# TRANSICIONES DE PANELES
# ---------------------------------------------------------------------------
func _kill_panel_tween(node: Control) -> void:
	var key: int = node.get_instance_id()
	if _panel_tweens.has(key):
		var prev: Tween = _panel_tweens[key] as Tween
		if prev != null and prev.is_valid():
			prev.kill()
		_panel_tweens.erase(key)


func _fade_show(node: Control, dur: float = 0.2, zoom: bool = false) -> void:
	if node == null:
		return
	_kill_panel_tween(node)
	node.visible = true
	node.modulate.a = 0.0
	node.pivot_offset = node.size * 0.5
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(node, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if zoom:
		node.scale = Vector2(0.985, 0.985)
		tw.tween_property(node, "scale", Vector2.ONE, dur + 0.06).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	else:
		node.scale = Vector2.ONE
	_panel_tweens[node.get_instance_id()] = tw


func _fade_hide(node: Control) -> void:
	if node == null or not node.visible:
		return
	_kill_panel_tween(node)
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(node, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(_finish_hide.bind(node))
	_panel_tweens[node.get_instance_id()] = tw


func _finish_hide(node: Control) -> void:
	if is_instance_valid(node):
		node.visible = false
		node.modulate.a = 1.0


func _show_menu_stack() -> void:
	_fade_show(_menu_stack, 0.24, true)


func _hide_menu_stack() -> void:
	_fade_hide(_menu_stack)


func _stagger_reveal(items: Array, base_delay: float = 0.0, step: float = 0.05) -> void:
	var idx: int = 0
	for item in items:
		var c: Control = item as Control
		if c == null:
			continue
		_kill_button_tween(c.get_instance_id())
		c.pivot_offset = c.size * 0.5
		c.modulate.a = 0.0
		c.scale = Vector2(0.94, 0.94)
		var d: float = base_delay + float(idx) * step
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.set_parallel(true)
		tw.tween_property(c, "modulate:a", 1.0, 0.26).set_delay(d).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "scale", Vector2.ONE, 0.36).set_delay(d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		idx += 1


# ---------------------------------------------------------------------------
# BOTONES DEL MENÚ (hover con scale + barra roja; nunca position en hijos de VBox)
# ---------------------------------------------------------------------------
func _kill_button_tween(key: int) -> void:
	if _button_tweens.has(key):
		var prev: Tween = _button_tweens[key] as Tween
		if prev != null and prev.is_valid():
			prev.kill()
		_button_tweens.erase(key)


func _ensure_button_accent(btn: Button) -> void:
	var accent: ColorRect = btn.get_node_or_null("HoverAccent") as ColorRect
	if accent == null:
		accent = ColorRect.new()
		accent.name = "HoverAccent"
		btn.add_child(accent)
	accent.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	accent.offset_right = 0.0
	accent.color = Color(0.76, 0.25, 0.20, 0.95)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _setup_buttons() -> void:
	var buttons: Array[Button] = [_play_button, _settings_button, _quit_button]
	for btn in buttons:
		if btn != null:
			_apply_button_style(btn)
			btn.mouse_filter = Control.MOUSE_FILTER_STOP
			btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)
			btn.resized.connect(_on_button_resized.bind(btn))
			btn.mouse_entered.connect(_on_button_hover.bind(btn, true))
			btn.mouse_exited.connect(_on_button_hover.bind(btn, false))

	if _play_button != null:
		_play_button.text = "PLAY"
		_play_button.pressed.connect(_on_play_pressed)
	if _settings_button != null:
		_settings_button.text = "SETTINGS"
		_settings_button.pressed.connect(_on_settings_pressed)
	if _quit_button != null:
		_quit_button.text = "QUIT"
		_quit_button.pressed.connect(_on_quit_pressed)


func _on_button_resized(btn: Button) -> void:
	if btn != null:
		btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)


func _on_button_hover(btn: Button, entered: bool) -> void:
	if btn == null or _game_started or _quitting_sequence:
		return
	if entered:
		_hovered_button = btn
	elif _hovered_button == btn:
		_hovered_button = null

	var key: int = btn.get_instance_id()
	_kill_button_tween(key)
	btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)

	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var target_scale: Vector2 = Vector2(1.035, 1.035) if entered else Vector2.ONE
	tw.tween_property(btn, "scale", target_scale, 0.24 if entered else 0.30).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_button_tweens[key] = tw


func _pulse_button(btn: Button) -> void:
	if btn == null:
		return
	var key: int = btn.get_instance_id()
	_kill_button_tween(key)
	btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)
	btn.scale = Vector2(0.94, 0.94)
	var rest: Vector2 = Vector2(1.035, 1.035) if _hovered_button == btn else Vector2.ONE
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(btn, "scale", rest, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_button_tweens[key] = tw


func _play_menu_entrance_animation() -> void:
	_reposition_menu_stack()

	if _menu_intro_tween != null and _menu_intro_tween.is_valid():
		_menu_intro_tween.kill()

	_menu_intro_tween = create_tween()
	_menu_intro_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_menu_intro_tween.set_parallel(true)

	# Etiqueta del expediente: se escribe letra a letra
	if _dossier_tag != null:
		_dossier_tag.modulate.a = 1.0
		_dossier_tag.visible_characters = 0
		var total_chars: int = _dossier_tag.text.length()
		_menu_intro_tween.tween_property(_dossier_tag, "visible_characters", total_chars, 0.55).set_delay(0.05).set_trans(Tween.TRANS_LINEAR)

	# Título: la primera vez parpadea como una grabación vieja; después solo se desvanece
	if _title_label != null:
		_title_label.pivot_offset = Vector2(0.0, _title_label.size.y * 0.5)
		_title_label.scale = Vector2(1.02, 1.02)
		_menu_intro_tween.tween_property(_title_label, "scale", Vector2.ONE, 0.9).set_delay(0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		if not _title_intro_played:
			_title_intro_played = true
			_title_label.modulate.a = 0.0
			if _title_tween != null and _title_tween.is_valid():
				_title_tween.kill()
			_title_tween = create_tween()
			_title_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_title_tween.tween_interval(0.12)
			_title_tween.tween_property(_title_label, "modulate:a", 0.40, 0.05)
			_title_tween.tween_property(_title_label, "modulate:a", 0.06, 0.08)
			_title_tween.tween_property(_title_label, "modulate:a", 0.85, 0.05)
			_title_tween.tween_property(_title_label, "modulate:a", 0.20, 0.06)
			_title_tween.tween_property(_title_label, "modulate:a", 1.0, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			_title_label.modulate.a = 0.0
			_menu_intro_tween.tween_property(_title_label, "modulate:a", 1.0, 0.50).set_delay(0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if _studio_label != null:
		_studio_label.modulate.a = 0.0
		_menu_intro_tween.tween_property(_studio_label, "modulate:a", 0.72, 0.45).set_delay(0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if _version_label != null:
		_version_label.modulate.a = 0.0
		_menu_intro_tween.tween_property(_version_label, "modulate:a", 1.0, 0.45).set_delay(0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if _changelog_button != null:
		_changelog_button.modulate.a = 0.0
		_menu_intro_tween.tween_property(_changelog_button, "modulate:a", 0.65, 0.45).set_delay(0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var buttons: Array[Button] = [_play_button, _settings_button, _quit_button]
	var idx: int = 0
	for btn in buttons:
		if btn == null:
			continue
		_kill_button_tween(btn.get_instance_id())
		btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)
		btn.modulate.a = 0.0
		btn.scale = Vector2(0.90, 1.0)
		var delay: float = 0.18 + float(idx) * 0.08
		_menu_intro_tween.tween_property(btn, "modulate:a", 1.0, 0.28).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_menu_intro_tween.tween_property(btn, "scale", Vector2.ONE, 0.42).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		idx += 1


# ---------------------------------------------------------------------------
# SPLASH: logo MFL sobre negro, carga de ~4 s y luego entra el menú
# ---------------------------------------------------------------------------
func _begin_splash() -> void:
	_splash_done = false

	_splash_layer = ColorRect.new()
	_splash_layer.name = "SplashLayer"
	_splash_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_splash_layer.color = Color(0.0, 0.0, 0.0, 1.0)
	_splash_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_splash_layer)

	var box := VBoxContainer.new()
	box.name = "SplashBox"
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 34)
	box.offset_bottom = -30.0
	_splash_layer.add_child(box)

	# Logo: el que pongas en el Inspector (mfl_logo). Si está vacío, muestra texto.
	if mfl_logo != null:
		var tr := TextureRect.new()
		tr.name = "SplashLogo"
		tr.texture = mfl_logo
		tr.custom_minimum_size = Vector2(820.0, 470.0)
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if splash_ps2_filter:
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var sheen_sh := Shader.new()
		sheen_sh.code = """
shader_type canvas_item;
uniform float sweep : hint_range(-0.5, 1.5) = -0.5;
uniform float intensity : hint_range(0.0, 1.0) = 0.55;
uniform float reveal : hint_range(-0.1, 1.1) = 1.0;
void fragment() {
	vec4 cen = texture(TEXTURE, UV);
	vec4 nb = (texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)) + texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)) + texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)) + texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y))) * 0.25;
	vec4 sharp = cen + (cen - nb) * 0.7;
	sharp.rgb = clamp(sharp.rgb, 0.0, 1.0);
	sharp.a = cen.a;
	vec4 c = sharp * COLOR;
	float band = 1.0 - smoothstep(0.0, 0.10, abs(UV.x + UV.y * 0.35 - sweep));
	float m = 1.0 - smoothstep(reveal - 0.01, reveal + 0.01, UV.x);
	c.a *= m;
	c.rgb += band * intensity * c.a;
	COLOR = c;
}
"""
		var sheen_mat := ShaderMaterial.new()
		sheen_mat.shader = sheen_sh
		sheen_mat.set_shader_parameter("sweep", -0.5)
		sheen_mat.set_shader_parameter("reveal", -0.02)
		var rev_tw: Tween = create_tween()
		rev_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		rev_tw.tween_interval(0.2)
		rev_tw.tween_method(func(v: float) -> void: sheen_mat.set_shader_parameter("reveal", v), -0.02, 1.02, 1.3).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tr.material = sheen_mat
		var sheen_tw: Tween = create_tween()
		sheen_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		sheen_tw.tween_interval(1.3)
		sheen_tw.tween_method(func(v: float) -> void: sheen_mat.set_shader_parameter("sweep", v), -0.5, 1.5, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_splash_logo = tr
	else:
		var lbl := Label.new()
		lbl.name = "SplashLogoFallback"
		lbl.text = "MFL STUDIOS"
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _resolved_title_font != null:
			lbl.add_theme_font_override("font", _resolved_title_font)
		lbl.add_theme_font_size_override("font_size", 84)
		lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		_splash_logo = lbl
	box.add_child(_splash_logo)
	_splash_logo.pivot_offset = Vector2(410.0, 235.0)
	_splash_logo.modulate.a = 0.0
	_splash_logo.scale = Vector2(0.86, 0.86)



	# Bloque de carga (aparece después del logo)
	_splash_loading_box = VBoxContainer.new()
	_splash_loading_box.name = "SplashLoading"
	_splash_loading_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_splash_loading_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_loading_box.add_theme_constant_override("separation", 12)
	_splash_loading_box.modulate.a = 0.0
	_splash_layer.add_child(_splash_loading_box)
	_splash_loading_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_splash_loading_box.offset_left = -220.0
	_splash_loading_box.offset_right = 220.0
	_splash_loading_box.offset_top = -150.0
	_splash_loading_box.offset_bottom = -40.0

	_splash_loading_label = Label.new()
	_splash_loading_label.name = "SplashLoadingLabel"
	_splash_loading_label.text = "LOADING"
	_splash_loading_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_splash_loading_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_loading_label.remove_theme_font_override("font")
	_splash_loading_label.add_theme_font_size_override("font_size", 15)
	_splash_loading_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.85))
	_splash_loading_box.add_child(_splash_loading_label)

	_splash_status_label = Label.new()
	_splash_status_label.name = "SplashStatus"
	_splash_status_label.text = "Initializing"
	_splash_status_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_splash_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_status_label.remove_theme_font_override("font")
	_splash_status_label.add_theme_font_size_override("font_size", 13)
	_splash_status_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.6))
	_splash_loading_box.add_child(_splash_status_label)
	_splash_status_index = 0

	_splash_bar_track = ColorRect.new()
	_splash_bar_track.name = "SplashBarTrack"
	_splash_bar_track.custom_minimum_size = Vector2(420.0, 2.0)
	_splash_bar_track.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_splash_bar_track.color = Color(1.0, 1.0, 1.0, 0.16)
	_splash_bar_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_loading_box.add_child(_splash_bar_track)

	_splash_bar_fill = ColorRect.new()
	_splash_bar_fill.name = "SplashBarFill"
	_splash_bar_fill.position = Vector2.ZERO
	_splash_bar_fill.size = Vector2(0.0, 2.0)
	_splash_bar_fill.color = Color(1.0, 1.0, 1.0, 0.95)
	_splash_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_bar_track.add_child(_splash_bar_fill)

	_splash_percent_label = Label.new()
	_splash_percent_label.name = "SplashPercent"
	_splash_percent_label.text = "0%"
	_splash_percent_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_splash_percent_label.custom_minimum_size = Vector2(70.0, 0.0)
	_splash_percent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_splash_percent_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_percent_label.remove_theme_font_override("font")
	_splash_percent_label.add_theme_font_size_override("font_size", 14)
	_splash_percent_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.55))
	_splash_loading_box.add_child(_splash_percent_label)

	# Pie de marca discreto, aparece al final
	var footer := Label.new()
	footer.name = "SplashFooter"
	footer.text = "© MFL STUDIOS"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	footer.offset_left = -200.0
	footer.offset_right = 200.0
	footer.offset_top = -36.0
	footer.offset_bottom = -16.0
	footer.remove_theme_font_override("font")
	footer.add_theme_font_size_override("font_size", 13)
	footer.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.45))
	footer.modulate.a = 0.0
	_splash_layer.add_child(footer)
	var ftw: Tween = create_tween()
	ftw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	ftw.tween_interval(1.5)
	ftw.tween_property(footer, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Grano de película muy sutil (casi imperceptible sobre el negro)
	var grain := ColorRect.new()
	grain.name = "SplashGrain"
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grain_sh := Shader.new()
	grain_sh.code = """
shader_type canvas_item;
uniform float amount : hint_range(0.0, 0.1) = 0.035;
float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}
void fragment() {
	float n = rnd(floor(UV * vec2(900.0, 500.0)) + vec2(floor(TIME * 24.0) * 3.1, 0.0));
	float scan = 0.75 + 0.25 * sin(UV.y * 900.0);
	COLOR = vec4(vec3(n), amount * scan);
}
"""
	var grain_mat := ShaderMaterial.new()
	grain_mat.shader = grain_sh
	grain.material = grain_mat
	_splash_layer.add_child(grain)

	# Filtro tipo PS2 opcional: baja resolución, colores cuantizados y líneas de escaneo
	if splash_ps2_filter:
		var ps2 := ColorRect.new()
		ps2.name = "SplashPS2Filter"
		ps2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ps2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ps2_sh := Shader.new()
		ps2_sh.code = """
shader_type canvas_item;
uniform float line_alpha : hint_range(0.0, 1.0) = 0.22;
void fragment() {
	float scan = step(0.5, fract(SCREEN_UV.y * 270.0));
	COLOR = vec4(0.0, 0.0, 0.0, scan * line_alpha);
}
"""
		var ps2_mat := ShaderMaterial.new()
		ps2_mat.shader = ps2_sh
		ps2.material = ps2_mat
		_splash_layer.add_child(ps2)

	# Secuencia del logo: entra, destello, se queda, sale
	var st: Tween = create_tween()
	st.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if mfl_logo == null:
		st.tween_property(_splash_logo, "modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_splash_logo.modulate.a = 1.0
	st.parallel().tween_property(_splash_logo, "scale", Vector2.ONE, 1.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	st.tween_property(_splash_logo, "scale", Vector2(1.025, 1.025), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	st.tween_property(_splash_logo, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	st.tween_property(_splash_logo, "modulate", Color(1.35, 1.35, 1.35, 1.0), 0.16).set_trans(Tween.TRANS_SINE)
	st.tween_property(_splash_logo, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.40).set_trans(Tween.TRANS_SINE)
	st.tween_interval(0.2)

	# El bloque de carga entra mientras el logo sale
	var lt: Tween = create_tween()
	lt.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	lt.tween_interval(2.6)
	lt.tween_property(_splash_loading_box, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	lt.tween_callback(_start_splash_progress)


func _start_splash_progress() -> void:
	# Pulso del texto LOADING
	var pulse: Tween = create_tween()
	pulse.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	pulse.set_loops()
	pulse.tween_property(_splash_loading_label, "modulate:a", 0.4, 0.7).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(_splash_loading_label, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)

	# Progreso en tramos con pausas irregulares, como una carga real (~4.4 s)
	var pt: Tween = create_tween()
	pt.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	pt.tween_method(_set_splash_progress, 0.0, 0.30, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	pt.tween_interval(0.12)
	pt.tween_method(_set_splash_progress, 0.30, 0.62, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pt.tween_interval(0.18)
	pt.tween_method(_set_splash_progress, 0.62, 0.90, 0.9).set_trans(Tween.TRANS_SINE)
	pt.tween_interval(0.10)
	pt.tween_method(_set_splash_progress, 0.90, 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pt.tween_interval(0.2)
	pt.tween_callback(_on_splash_loaded)


func _set_splash_progress(v: float) -> void:
	if _splash_bar_fill != null and _splash_bar_track != null:
		_splash_bar_fill.size.x = _splash_bar_track.size.x * v
	if _splash_percent_label != null:
		_splash_percent_label.text = "%d%%" % int(round(v * 100.0))
	if _splash_status_label != null:
		var lines: Array[String] = ["Initializing", "Loading files", "Calibrating audio", "Preparing scene", "Ready"]
		var idx: int = 0
		if v >= 0.999:
			idx = 4
		elif v >= 0.9:
			idx = 3
		elif v >= 0.62:
			idx = 2
		elif v >= 0.3:
			idx = 1
		if idx != _splash_status_index:
			_splash_status_index = idx
			_splash_status_label.text = lines[idx]
			_splash_status_label.modulate.a = 0.0
			var stw: Tween = create_tween()
			stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			stw.tween_property(_splash_status_label, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_splash_loaded() -> void:
	if _splash_done or _splash_layer == null:
		return
	_splash_done = true
	if _splash_bar_fill != null:
		_splash_bar_fill.color = Color(1.0, 1.0, 1.0, 1.0)

	# Se funde el negro y el menú entra por debajo
	var ft: Tween = create_tween()
	ft.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	ft.tween_interval(0.25)
	ft.tween_callback(_finish_splash)
	ft.tween_property(_splash_layer, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	ft.tween_callback(_free_splash)


func _finish_splash() -> void:
	_play_menu_entrance_animation()
	_start_menu_ambience()


func _free_splash() -> void:
	if is_instance_valid(_splash_layer):
		_splash_layer.queue_free()
	_splash_layer = null


func _configure_initial_world_state() -> void:
	_set_player_active(false)
	_set_pause_menu_blocked(true)


func _force_cursor_visible() -> void:
	if _game_started or _quitting_sequence:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# ---------------------------------------------------------------------------
# FONDO ANIMADO: deriva orgánica, parallax suave y respiración de brillo
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	if _game_started:
		if _blackout != null and _blackout.visible:
			_suspense_elapsed += delta
			var breath: float = 1.0 + sin(_suspense_elapsed * 4.2) * 0.009
			if _center_box != null:
				_center_box.scale = Vector2(breath, breath)
		return

	_force_cursor_visible()
	_menu_elapsed += delta
	if _bg_texture_rect == null or not _bg_texture_rect.visible or _quitting_sequence:
		return

	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return

	# Parallax suave: el fondo responde lentamente al mouse
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var norm: Vector2 = (mouse_pos / vp - Vector2(0.5, 0.5)) * 2.0
	norm = norm.clamp(Vector2(-1.0, -1.0), Vector2(1.0, 1.0))
	_parallax = _parallax.lerp(norm, minf(1.0, delta * 2.0))

	# Deriva orgánica: suma de senos con frecuencias no múltiplas entre sí
	var t: float = _menu_elapsed
	var drift: Vector2 = Vector2(
		sin(t * 0.21) * 0.6 + sin(t * 0.077 + 1.3) * 0.4,
		cos(t * 0.17) * 0.6 + sin(t * 0.093 + 0.7) * 0.4
	)
	var drift_px: Vector2 = Vector2(drift.x * vp.x * 0.022, drift.y * vp.y * 0.018)
	var parallax_px: Vector2 = Vector2(_parallax.x * vp.x * 0.012, _parallax.y * vp.y * 0.010)
	_bg_texture_rect.position = drift_px - parallax_px

	var breath_scale: float = 1.12 + sin(t * 0.25) * 0.012
	_bg_texture_rect.scale = Vector2(breath_scale, breath_scale)
	_bg_texture_rect.rotation = sin(t * 0.13) * 0.005

	# Brillo que respira muy despacio
	var light: float = 0.93 + sin(t * 0.4) * 0.04
	_bg_texture_rect.modulate = Color(light, light, light, 1.0)


# ---------------------------------------------------------------------------
# NAVEGACIÓN
# ---------------------------------------------------------------------------
func _on_play_pressed() -> void:
	if _game_started or _quitting_sequence or _in_chapter_select:
		return
	_pulse_button(_play_button)
	_in_chapter_select = true
	_in_chapter_detail = false
	_in_changelogs = false
	_in_quit_confirm = false
	_fade_hide(_changelog_overlay)
	_fade_hide(_chapter_detail_overlay)
	_fade_hide(_quit_prompt_overlay)
	_hide_menu_stack()
	if _chapter_select_overlay != null:
		_position_chapter_select()
		_fade_show(_chapter_select_overlay, 0.16)
		_stagger_reveal([_chapter_1_button, _chapter_2_button, _chapter_3_button, _chapter_back_button], 0.08, 0.06)
	_force_cursor_visible()


func _on_chapter_back_pressed() -> void:
	if _game_started or _quitting_sequence:
		return
	_in_chapter_select = false
	_in_chapter_detail = false
	_fade_hide(_chapter_detail_overlay)
	_fade_hide(_chapter_select_overlay)
	_show_menu_stack()
	_play_menu_entrance_animation()
	_force_cursor_visible()


func _on_chapter_selected(chapter_num: int) -> void:
	if _game_started or _quitting_sequence:
		return
	_in_chapter_detail = true
	_populate_chapter_detail(chapter_num)
	if _chapter_detail_overlay != null and _chapter_detail_panel != null:
		_fade_show(_chapter_detail_overlay, 0.18)
		_chapter_detail_panel.pivot_offset = _chapter_detail_panel.size * 0.5
		_chapter_detail_panel.scale = Vector2(0.94, 0.94)
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_chapter_detail_panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_stagger_reveal([_chapter_detail_title_label, _chapter_detail_location_label, _chapter_detail_briefing_label, _chapter_detail_back_button, _chapter_detail_play_button, _chapter_detail_dev_label], 0.12, 0.07)
	_force_cursor_visible()


func _on_chapter_detail_back_pressed() -> void:
	if not _in_chapter_detail:
		return
	_in_chapter_detail = false
	_fade_hide(_chapter_detail_overlay)
	_force_cursor_visible()


func _on_chapter_detail_play_pressed() -> void:
	if _selected_chapter != 1 or not _in_chapter_detail or _game_started or _quitting_sequence:
		return
	_in_chapter_detail = false
	_pulse_button(_chapter_detail_play_button)
	if _chapter_detail_panel == null or _chapter_detail_overlay == null:
		_start_chapter_1()
		return
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_chapter_detail_panel, "scale", Vector2(0.96, 0.96), 0.30).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
	tw.tween_property(_chapter_detail_overlay, "modulate:a", 0.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(_start_chapter_1)


func _on_settings_pressed() -> void:
	if _game_started or _quitting_sequence:
		return
	_pulse_button(_settings_button)
	_in_chapter_select = false
	_in_chapter_detail = false
	if _chapter_select_overlay != null:
		_chapter_select_overlay.visible = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	if _pause_menu == null and get_tree().current_scene != null:
		_pause_menu = get_tree().current_scene.find_child("PauseMenu", true, false)
	if _pause_menu != null and _pause_menu.has_method("open_external_settings"):
		_in_settings = true
		_hide_menu_stack()
		_pause_menu.call("open_external_settings")
		_force_cursor_visible()


func _on_external_settings_closed() -> void:
	if _game_started or _quitting_sequence:
		return
	_in_settings = false
	_show_menu_stack()
	_play_menu_entrance_animation()
	_force_cursor_visible()


func _on_quit_pressed() -> void:
	if _game_started or _quitting_sequence or _in_quit_confirm:
		return
	_pulse_button(_quit_button)
	_in_quit_confirm = true
	_in_changelogs = false
	_in_chapter_select = false
	_in_chapter_detail = false
	_fade_hide(_changelog_overlay)
	_fade_hide(_chapter_select_overlay)
	_fade_hide(_chapter_detail_overlay)
	_hide_menu_stack()
	if _quit_prompt_overlay != null:
		_position_quit_prompt()
		_fade_show(_quit_prompt_overlay, 0.2)
		_stagger_reveal([_quit_yes_button, _quit_no_button], 0.10, 0.08)
	_force_cursor_visible()


func _on_quit_no_pressed() -> void:
	if _quitting_sequence:
		return
	_in_quit_confirm = false
	_fade_hide(_quit_prompt_overlay)
	_show_menu_stack()
	_play_menu_entrance_animation()
	_force_cursor_visible()


func _on_quit_yes_pressed() -> void:
	if _quitting_sequence:
		return
	_quitting_sequence = true
	_in_quit_confirm = false
	_in_changelogs = false
	_in_chapter_select = false
	_in_chapter_detail = false
	_stop_menu_ambience(0.08)

	if _changelog_overlay != null:
		_changelog_overlay.visible = false
	if _chapter_select_overlay != null:
		_chapter_select_overlay.visible = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	if _quit_prompt_overlay != null:
		_quit_prompt_overlay.visible = false
	_hide_menu_stack()
	if _studio_label != null:
		_studio_label.visible = false
	if _version_label != null:
		_version_label.visible = false
	if _changelog_button != null:
		_changelog_button.visible = false

	if _gunshot_player != null:
		if gunshot_sfx != null and _gunshot_player.stream != gunshot_sfx:
			_gunshot_player.stream = gunshot_sfx
		if _gunshot_player.stream != null:
			_gunshot_player.play()

	if _quit_tween != null and _quit_tween.is_valid():
		_quit_tween.kill()

	var base_pos: Vector2 = position
	if _quit_flash_rect != null:
		_quit_flash_rect.visible = true
		_quit_flash_rect.color = Color(1.0, 0.96, 0.94, 1.0)
		_quit_flash_rect.modulate.a = 0.95

	_quit_tween = create_tween()
	_quit_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	_quit_tween.tween_property(self, "position", base_pos + Vector2(-14.0, 7.0), 0.04)
	_quit_tween.tween_property(self, "position", base_pos + Vector2(12.0, -8.0), 0.04)
	_quit_tween.tween_property(self, "position", base_pos + Vector2(-6.0, 4.0), 0.04)
	_quit_tween.tween_property(self, "position", base_pos, 0.04)

	if _quit_flash_rect != null:
		_quit_tween.parallel().tween_callback(func() -> void:
			_quit_flash_rect.color = Color(0.0, 0.0, 0.0, 1.0)
			_quit_flash_rect.modulate.a = 1.0
		).set_delay(0.08)

	_quit_tween.tween_interval(0.84)
	_quit_tween.tween_callback(func() -> void:
		get_tree().quit()
	)


func _start_chapter_1() -> void:
	if _game_started or _quitting_sequence:
		return
	_game_started = true
	_in_settings = false
	_in_chapter_select = false
	_in_chapter_detail = false
	_in_quit_confirm = false
	_in_changelogs = false
	_suspense_elapsed = 0.0

	if _location_label != null:
		_location_label.text = chapter_1_location
	if _briefing_label != null:
		_briefing_label.text = chapter_1_briefing

	_stop_menu_ambience(0.30)
	_unmute_other_world_audio()
	_ensure_base_ambience_playing()

	if _menu_intro_tween != null and _menu_intro_tween.is_valid():
		_menu_intro_tween.kill()

	_hide_menu_stack()
	if _chapter_select_overlay != null:
		_chapter_select_overlay.visible = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	if _studio_label != null:
		_studio_label.visible = false
	if _version_label != null:
		_version_label.visible = false
	if _changelog_button != null:
		_changelog_button.visible = false
	if _changelog_overlay != null:
		_changelog_overlay.visible = false
	if _quit_prompt_overlay != null:
		_quit_prompt_overlay.visible = false

	if _pause_menu != null and _pause_menu.has_method("close_external_settings"):
		_pause_menu.call("close_external_settings")

	if _player != null:
		var head_cam: Camera3D = _player.get_node_or_null("Head/Camera3D") as Camera3D
		if head_cam != null:
			head_cam.current = true

	if _sfx_player != null and _sfx_player.stream != null:
		_sfx_player.play()

	_schedule_skip_button()
	var random_load_time: float = randf_range(6.0, 12.0)

	if _blackout != null:
		_blackout.visible = true
		_blackout.modulate.a = 1.0
	if _black_rect != null:
		_black_rect.visible = true
		_black_rect.color = Color(0.0, 0.0, 0.0, 1.0)
		_black_rect.modulate.a = 0.0
	if _center_box != null:
		_center_box.visible = true
		_center_box.pivot_offset = _center_box.size * 0.5
		_center_box.scale = Vector2(0.96, 0.96)
	if _location_label != null:
		_location_label.modulate.a = 0.0
	if _briefing_label != null:
		_briefing_label.modulate.a = 1.0
		_briefing_label.visible_characters = 0
	if _load_bar_track != null:
		_load_bar_track.modulate.a = 0.0
	if _load_bar_fill != null:
		_load_bar_fill.size.x = 0.0

	if _blackout_tween != null and _blackout_tween.is_valid():
		_blackout_tween.kill()

	_blackout_tween = create_tween()
	_blackout_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_blackout_tween.set_parallel(true)

	if _black_rect != null:
		_blackout_tween.tween_property(_black_rect, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _location_label != null:
		_blackout_tween.tween_property(_location_label, "modulate:a", 1.0, 0.65).set_delay(0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _briefing_label != null:
		_blackout_tween.tween_property(_briefing_label, "visible_characters", _briefing_label.text.length(), 2.4).set_delay(0.60).set_trans(Tween.TRANS_LINEAR)
	if _load_bar_track != null:
		_blackout_tween.tween_property(_load_bar_track, "modulate:a", 1.0, 0.50).set_delay(0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _load_bar_fill != null and _load_bar_track != null:
		var bar_dur: float = maxf(4.5, random_load_time - 0.75)
		_blackout_tween.tween_property(_load_bar_fill, "size:x", _load_bar_track.size.x, bar_dur).set_delay(0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_blackout_tween.chain().tween_callback(_enter_gameplay)


func _build_skip_button() -> void:
	if _blackout == null:
		return
	_skip_button = Button.new()
	_skip_button.name = "SkipLoadButton"
	_skip_button.text = "SKIP"
	_skip_button.visible = false
	_skip_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_skip_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_skip_button.offset_left = -90.0
	_skip_button.offset_right = 90.0
	_skip_button.offset_top = 84.0
	_skip_button.offset_bottom = 128.0
	_skip_button.flat = false
	_skip_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skip_button.custom_minimum_size = Vector2(180.0, 44.0)
	_skip_button.remove_theme_font_override("font")
	_skip_button.add_theme_font_size_override("font_size", 18)
	_skip_button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.9))
	_skip_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	_skip_button.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	_skip_button.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	_skip_button.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_skip_button.add_theme_constant_override("shadow_offset_y", 2)

	var skip_normal := StyleBoxFlat.new()
	skip_normal.bg_color = Color(0.03, 0.032, 0.038, 0.55)
	skip_normal.border_width_left = 1
	skip_normal.border_width_top = 1
	skip_normal.border_width_right = 1
	skip_normal.border_width_bottom = 1
	skip_normal.border_color = Color(1.0, 1.0, 1.0, 0.55)
	skip_normal.set_corner_radius_all(3)
	skip_normal.content_margin_left = 12
	skip_normal.content_margin_right = 12
	skip_normal.content_margin_top = 8
	skip_normal.content_margin_bottom = 8

	var skip_hover := skip_normal.duplicate() as StyleBoxFlat
	skip_hover.bg_color = Color(1.0, 1.0, 1.0, 0.10)
	skip_hover.border_color = Color(1.0, 1.0, 1.0, 0.95)

	_skip_button.add_theme_stylebox_override("normal", skip_normal)
	_skip_button.add_theme_stylebox_override("hover", skip_hover)
	_skip_button.add_theme_stylebox_override("pressed", skip_hover)
	_skip_button.add_theme_stylebox_override("focus", skip_hover)
	_skip_button.pressed.connect(_on_skip_pressed)
	_skip_button.mouse_entered.connect(_on_skip_hover.bind(true))
	_skip_button.mouse_exited.connect(_on_skip_hover.bind(false))
	_blackout.add_child(_skip_button)


func _schedule_skip_button() -> void:
	if _skip_button == null:
		return
	_skip_used = false
	if _skip_tween != null and _skip_tween.is_valid():
		_skip_tween.kill()
	_skip_button.visible = false
	_skip_button.modulate.a = 0.0
	_skip_tween = create_tween()
	_skip_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_skip_tween.tween_interval(1.5)
	_skip_tween.tween_callback(func() -> void:
		_skip_button.visible = true
	)
	_skip_tween.tween_property(_skip_button, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_skip_hover(entered: bool) -> void:
	if _skip_button == null or not _skip_button.visible:
		return
	_skip_button.pivot_offset = _skip_button.size * 0.5
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if entered:
		tw.tween_property(_skip_button, "scale", Vector2(1.08, 1.08), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(_skip_button, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)


func _on_skip_pressed() -> void:
	if _skip_used or not _game_started or _quitting_sequence:
		return
	_skip_used = true
	_skip_loading()


# Corta la carga: mata el tween del blackout y entra al juego de inmediato
func _skip_loading() -> void:
	if _blackout_tween != null and _blackout_tween.is_valid():
		_blackout_tween.kill()
	if _skip_tween != null and _skip_tween.is_valid():
		_skip_tween.kill()
	if _skip_button != null:
		_skip_button.visible = false
	if _black_rect != null:
		_black_rect.modulate.a = 1.0
	if _location_label != null:
		_location_label.modulate.a = 1.0
	if _briefing_label != null:
		_briefing_label.modulate.a = 1.0
		_briefing_label.visible_characters = -1
	if _load_bar_track != null:
		_load_bar_track.modulate.a = 1.0
	if _load_bar_fill != null and _load_bar_track != null:
		_load_bar_fill.size.x = _load_bar_track.size.x
	_enter_gameplay()


func _enter_gameplay() -> void:
	_set_player_active(true)
	_set_pause_menu_blocked(false)

	var fade_out: Tween = create_tween()
	fade_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_out.tween_property(self, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fade_out.chain().tween_callback(_finish_intro_ui)


func _finish_intro_ui() -> void:
	if _blackout != null:
		_blackout.visible = false
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _set_player_active(active: bool) -> void:
	if _player == null:
		return
	_player.set_physics_process(active)
	_player.set_process_unhandled_input(active)
	var head_cam: Camera3D = _player.get_node_or_null("Head/Camera3D") as Camera3D
	if head_cam != null:
		head_cam.current = active


func _set_pause_menu_blocked(blocked: bool) -> void:
	if _pause_menu == null:
		return
	var ctrl: Control = _pause_menu as Control
	if ctrl != null and not blocked:
		ctrl.visible = false
	_pause_menu.set_process_unhandled_input(not blocked)
