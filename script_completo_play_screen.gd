extends Control

@export var game_version: String = "0.0.7"
@export var release_stage: String = "APLHA"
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
var _menu_intro_tween: Tween = null
var _blackout_tween: Tween = null
var _quit_tween: Tween = null
var _ambience_fade_tween: Tween = null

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
	_setup_buttons()
	_reposition_menu_stack()
	_configure_initial_world_state()
	_force_cursor_visible()
	_play_menu_entrance_animation()
	_start_menu_ambience()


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

	_changelog_body_label = Label.new()
	_changelog_body_label.name = "ChangelogBody"
	_changelog_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_changelog_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_changelog_body_label.custom_minimum_size = Vector2(500.0, 0.0)
	_changelog_body_label.remove_theme_font_override("font")
	_changelog_body_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.88))
	_changelog_body_label.add_theme_font_size_override("font_size", 15)
	vbox.add_child(_changelog_body_label)

	_refresh_changelog_content()

	_changelog_close_button = Button.new()
	_changelog_close_button.name = "ChangelogCloseButton"
	_changelog_close_button.text = "CLOSE"
	_apply_clean_white_button(_changelog_close_button, 15)
	_changelog_close_button.custom_minimum_size = Vector2(96.0, 32.0)
	_changelog_close_button.pressed.connect(_on_changelog_close_pressed)
	vbox.add_child(_changelog_close_button)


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
	if _chapter_select_overlay != null:
		_chapter_select_overlay.visible = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	_refresh_changelog_content()
	if _menu_stack != null:
		_menu_stack.visible = false
	if _changelog_overlay != null and _changelog_panel != null:
		_changelog_overlay.visible = true
		_changelog_overlay.modulate.a = 0.0
		_changelog_panel.pivot_offset = _changelog_panel.size * 0.5
		_changelog_panel.scale = Vector2(0.95, 0.95)
		if _changelog_tween != null and _changelog_tween.is_valid():
			_changelog_tween.kill()
		_changelog_tween = create_tween()
		_changelog_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_changelog_tween.set_parallel(true)
		_changelog_tween.tween_property(_changelog_overlay, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_changelog_tween.tween_property(_changelog_panel, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_force_cursor_visible()


func _on_changelog_close_pressed() -> void:
	if not _in_changelogs:
		return
	_in_changelogs = false
	if _changelog_overlay != null:
		_changelog_overlay.visible = false
	if _menu_stack != null:
		_menu_stack.visible = true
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


func _setup_buttons() -> void:
	var buttons: Array[Button] = [_play_button, _settings_button, _quit_button]
	for btn in buttons:
		if btn != null:
			_apply_button_style(btn)
			btn.mouse_filter = Control.MOUSE_FILTER_STOP
			btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)
			_button_base_x[btn.get_instance_id()] = btn.position.x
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
		if not _button_base_x.has(btn.get_instance_id()):
			_button_base_x[btn.get_instance_id()] = btn.position.x


func _on_button_hover(btn: Button, entered: bool) -> void:
	if btn == null or _game_started or _quitting_sequence:
		return
	var key: int = btn.get_instance_id()
	if _button_tweens.has(key):
		var prev: Tween = _button_tweens[key] as Tween
		if prev != null and prev.is_valid():
			prev.kill()

	var base_x: float = float(_button_base_x.get(key, btn.position.x))
	var target_x: float = (base_x + 8.0) if entered else base_x

	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(btn, "position:x", target_x, 0.14).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_button_tweens[key] = tw


func _pulse_button(btn: Button) -> void:
	if btn == null:
		return
	var key: int = btn.get_instance_id()
	if _button_tweens.has(key):
		var prev: Tween = _button_tweens[key] as Tween
		if prev != null and prev.is_valid():
			prev.kill()

	var base_x: float = float(_button_base_x.get(key, btn.position.x))
	btn.pivot_offset = Vector2(0.0, btn.size.y * 0.5)
	btn.scale = Vector2(0.97, 0.97)

	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "position:x", base_x, 0.16).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_button_tweens[key] = tw


func _play_menu_entrance_animation() -> void:
	_reposition_menu_stack()

	if _menu_intro_tween != null and _menu_intro_tween.is_valid():
		_menu_intro_tween.kill()

	_menu_intro_tween = create_tween()
	_menu_intro_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_menu_intro_tween.set_parallel(true)

	if _dossier_tag != null:
		_dossier_tag.modulate.a = 0.0
		_menu_intro_tween.tween_property(_dossier_tag, "modulate:a", 1.0, 0.45).set_delay(0.04).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if _title_label != null:
		_title_label.modulate.a = 0.0
		_menu_intro_tween.tween_property(_title_label, "modulate:a", 1.0, 0.50).set_delay(0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if _studio_label != null:
		_studio_label.modulate.a = 0.0
		_menu_intro_tween.tween_property(_studio_label, "modulate:a", 0.72, 0.45).set_delay(0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if _version_label != null:
		_version_label.modulate.a = 0.0
		_menu_intro_tween.tween_property(_version_label, "modulate:a", 1.0, 0.45).set_delay(0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if _changelog_button != null:
		_changelog_button.modulate.a = 0.0
		_menu_intro_tween.tween_property(_changelog_button, "modulate:a", 0.65, 0.45).set_delay(0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var buttons: Array[Button] = [_play_button, _settings_button, _quit_button]
	var idx: int = 0
	for btn in buttons:
		if btn != null:
			var key: int = btn.get_instance_id()
			var base_x: float = float(_button_base_x.get(key, btn.position.x))
			btn.modulate.a = 0.0
			btn.position.x = base_x - 14.0
			var delay: float = 0.14 + float(idx) * 0.06
			_menu_intro_tween.tween_property(btn, "modulate:a", 1.0, 0.26).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_menu_intro_tween.tween_property(btn, "position:x", base_x, 0.32).set_delay(delay).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
			idx += 1


func _configure_initial_world_state() -> void:
	_set_player_active(false)
	_set_pause_menu_blocked(true)


func _force_cursor_visible() -> void:
	if _game_started or _quitting_sequence:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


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

	if _bg_texture_rect != null:
		_bg_texture_rect.texture = background_image
		_bg_texture_rect.visible = background_image != null
		if _bg_texture_rect.visible and not _quitting_sequence:
			var vp: Vector2 = get_viewport_rect().size
			if vp.x <= 0.0:
				vp = size
			var wave_x: float = sin(_menu_elapsed * 0.24) * 0.70 + cos(_menu_elapsed * 0.11 + 0.8) * 0.30
			var wave_y: float = cos(_menu_elapsed * 0.19) * 0.70 + sin(_menu_elapsed * 0.09 + 1.9) * 0.30
			var breath_scale: float = 1.12 + sin(_menu_elapsed * 0.28) * 0.015
			_bg_texture_rect.size = vp
			_bg_texture_rect.pivot_offset = vp * 0.5
			_bg_texture_rect.scale = Vector2(breath_scale, breath_scale)
			_bg_texture_rect.rotation = sin(_menu_elapsed * 0.13) * 0.006
			_bg_texture_rect.position = Vector2(
				wave_x * (vp.x * 0.028),
				wave_y * (vp.y * 0.022)
			)


func _on_play_pressed() -> void:
	if _game_started or _quitting_sequence or _in_chapter_select:
		return
	_pulse_button(_play_button)
	_in_chapter_select = true
	_in_chapter_detail = false
	_in_changelogs = false
	_in_quit_confirm = false
	if _changelog_overlay != null:
		_changelog_overlay.visible = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	if _quit_prompt_overlay != null:
		_quit_prompt_overlay.visible = false
	if _menu_stack != null:
		_menu_stack.visible = false
	if _chapter_select_overlay != null:
		_position_chapter_select()
		_chapter_select_overlay.visible = true
		_chapter_select_overlay.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_chapter_select_overlay, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_force_cursor_visible()


func _on_chapter_back_pressed() -> void:
	if _game_started or _quitting_sequence:
		return
	_in_chapter_select = false
	_in_chapter_detail = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	if _chapter_select_overlay != null:
		_chapter_select_overlay.visible = false
	if _menu_stack != null:
		_menu_stack.visible = true
	_play_menu_entrance_animation()
	_force_cursor_visible()


func _on_chapter_selected(chapter_num: int) -> void:
	if _game_started or _quitting_sequence:
		return
	_in_chapter_detail = true
	_populate_chapter_detail(chapter_num)
	if _chapter_detail_overlay != null and _chapter_detail_panel != null:
		_chapter_detail_overlay.visible = true
		_chapter_detail_overlay.modulate.a = 0.0
		_chapter_detail_panel.pivot_offset = _chapter_detail_panel.size * 0.5
		_chapter_detail_panel.scale = Vector2(0.95, 0.95)
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.set_parallel(true)
		tw.tween_property(_chapter_detail_overlay, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(_chapter_detail_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_force_cursor_visible()


func _on_chapter_detail_back_pressed() -> void:
	if not _in_chapter_detail:
		return
	_in_chapter_detail = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	_force_cursor_visible()


func _on_chapter_detail_play_pressed() -> void:
	if _selected_chapter != 1:
		return
	_start_chapter_1()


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
		if _menu_stack != null:
			_menu_stack.visible = false
		_pause_menu.call("open_external_settings")
		_force_cursor_visible()


func _on_external_settings_closed() -> void:
	if _game_started or _quitting_sequence:
		return
	_in_settings = false
	if _menu_stack != null:
		_menu_stack.visible = true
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
	if _changelog_overlay != null:
		_changelog_overlay.visible = false
	if _chapter_select_overlay != null:
		_chapter_select_overlay.visible = false
	if _chapter_detail_overlay != null:
		_chapter_detail_overlay.visible = false
	if _menu_stack != null:
		_menu_stack.visible = false
	if _quit_prompt_overlay != null:
		_position_quit_prompt()
		_quit_prompt_overlay.visible = true
		_quit_prompt_overlay.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_quit_prompt_overlay, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_force_cursor_visible()


func _on_quit_no_pressed() -> void:
	if _quitting_sequence:
		return
	_in_quit_confirm = false
	if _quit_prompt_overlay != null:
		_quit_prompt_overlay.visible = false
	if _menu_stack != null:
		_menu_stack.visible = true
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
	if _menu_stack != null:
		_menu_stack.visible = false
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

	if _menu_stack != null:
		_menu_stack.visible = false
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
		_briefing_label.modulate.a = 0.0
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
		_blackout_tween.tween_property(_briefing_label, "modulate:a", 1.0, 0.80).set_delay(0.60).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _load_bar_track != null:
		_blackout_tween.tween_property(_load_bar_track, "modulate:a", 1.0, 0.50).set_delay(0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _load_bar_fill != null and _load_bar_track != null:
		var bar_dur: float = maxf(4.5, random_load_time - 0.75)
		_blackout_tween.tween_property(_load_bar_fill, "size:x", _load_bar_track.size.x, bar_dur).set_delay(0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_blackout_tween.chain().tween_callback(_enter_gameplay)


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
	_pause_menu.set_process_input(not blocked)
