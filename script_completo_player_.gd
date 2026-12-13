extends CharacterBody3D

@export_group("Movimiento")
@export var walk_speed := 2.6
@export var sprint_speed := 4.8
@export var crouch_speed := 1.6
@export var acceleration := 7.5
@export var air_acceleration := 2.0
@export var jump_velocity := 2.8
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.1

@export_group("Estamina y fatiga")
@export var sprint_max_duration := 5.0
@export var stamina_recovery_rate := 0.24
@export var stamina_recovery_delay := 0.85
@export var sprint_min_resume_ratio := 0.25
@export var fatigue_recovery_rate := 0.18
@export var exhausted_breath_freq_mult := 1.55
@export var exhausted_breath_amp_mult := 3.4
@export var exhausted_pitch_mult := 3.2
@export var exhausted_roll_mult := 2.8

@export_group("Agacharse")
@export var crouch_toggle := true
@export var stand_height := 1.8
@export var crouch_height := 1.1
@export var stand_eye := 1.6
@export var crouch_eye := 0.95
@export var crouch_transition := 10.0

@export_group("Deslizamiento táctico")
@export var slide_enabled := true
@export var slide_duration := 0.65
@export var slide_walk_speed := 3.4
@export var slide_friction := 2.6
@export var slide_min_speed := 3.0
@export var slide_roll := 0.065
@export var slide_pitch := -0.02
@export var slide_exertion_gain := 0.32

@export_group("Cámara")
@export var mouse_sensitivity := 0.0025
@export var base_fov := 88.0
@export var sprint_fov_boost := 4.5
@export var sway_amount := 0.55
@export var sway_max := 0.11
@export var sway_return := 6.5
@export var roll_amount := 0.02

@export_group("Control de consola (Gamepad)")
@export var gamepad_enabled := true
@export var gamepad_device := 0
@export var gamepad_look_sensitivity := 2.4
@export var gamepad_deadzone := 0.16
@export var gamepad_invert_y := false
@export var gamepad_vibration_enabled := true
@export var fire_rumble_weak := 0.25
@export var fire_rumble_strong := 0.65
@export var fire_rumble_duration := 0.075

@export_group("Apuntar (Clic derecho)")
@export var aim_enabled := true
@export var aim_fov := 72.0
@export var aim_speed := 16.0
@export var aim_sway_mult := 0.15
@export var aim_bob_mult := 0.15
@export var aim_pos_offset := Vector3(-0.010, -0.025, 0.06)
@export var aim_rot_offset := Vector3(0.0, 0.0, 0.0)

@export_group("Postura al correr (Sprint)")
@export var sprint_pose_speed := 12.0
@export var sprint_drop_y := 0.065
@export var sprint_pullback_z := 0.03
@export var sprint_side_x := -0.015
@export var sprint_pitch_down := 0.24
@export var sprint_roll_tilt := -0.1

@export_group("Disparo y recoil realista")
@export var fire_enabled := true
@export var fire_cooldown := 0.16
@export var fire_auto := false
@export var fire_anim_name: StringName = &"Armature|FPS_Pistol_Fire"
@export var fire_sounds: Array[AudioStream] = []
@export var fire_audio_player: AudioStreamPlayer
@export var fire_pitch_jitter := 0.04
@export var recoil_kick_z := 0.135
@export var recoil_kick_y := 0.038
@export var recoil_kick_pitch := 0.18
@export var recoil_kick_roll := 0.075
@export var recoil_cam_pitch := 0.042
@export var recoil_cam_yaw_spread := 0.014
@export var recoil_climb_pitch_per_shot := 0.025
@export var recoil_climb_yaw_per_shot := 0.008
@export var recoil_climb_max_pitch := 0.2
@export var recoil_climb_max_yaw := 0.08
@export var recoil_climb_decay := 3.2
@export var recoil_return_speed := 19.0
@export var fire_shake_pos := 0.016
@export var fire_shake_rot := 0.022
@export var fire_shake_decay := 20.0
@export var fire_fov_kick := 1.8
@export var fire_blur_impulse := 0.95
@export var fire_blur_decay := 4.5
@export var muzzle_light: Light3D
@export var muzzle_flash_duration := 0.045
@export var muzzle_light_energy := 2.2
@export var muzzle_light_range := 2.6
@export var muzzle_light_color := Color(1.0, 0.74, 0.42, 1.0)

@export_group("Impacto de bala (Marca y rastro)")
@export var bullet_impact_enabled := true
@export var bullet_max_distance := 120.0
@export var bullet_collision_mask: int = 0xFFFFFFFF
@export var bullet_hole_size := 0.065
@export var bullet_hole_color := Color(0.03, 0.03, 0.035, 0.92)
@export var bullet_hole_lifetime := 6.0
@export var max_bullet_holes := 48
@export var bullet_spark_enabled := true
@export var bullet_spark_color := Color(1.0, 0.72, 0.35, 1.0)
@export var bullet_spark_duration := 0.06
@export var bullet_tracer_enabled := true
@export var bullet_tracer_color := Color(1.0, 0.82, 0.52, 0.55)
@export var bullet_tracer_duration := 0.045
@export var bullet_smoke_enabled := true
@export var bullet_smoke_color := Color(0.62, 0.62, 0.6, 0.38)
@export var bullet_smoke_duration := 0.9
@export var bullet_smoke_max_radius := 0.09
@export_group("Optimización")
## Distancia (m) a partir de la cual los MeshInstance3D del mapa dejan de dibujarse.
@export var cull_distance := 220.0
## Margen (m) extra antes de ocultar, para evitar parpadeo en el borde.
@export var cull_margin := 12.0
## Color de la niebla de distancia (Minecraft-style).
@export var fog_color := Color(0.62, 0.66, 0.72)
## Fracción de cull_distance donde empieza a notarse la niebla.
@export_range(0.0, 1.0) var fog_start_ratio := 0.55
@export_group("Humo de boca (Muzzle smoke)")
@export var muzzle_smoke_enabled := true
@export var muzzle_smoke_puffs := 3
@export var muzzle_smoke_color := Color(0.42, 0.42, 0.42, 0.2)
@export var muzzle_smoke_lifetime := 1.1
@export var muzzle_smoke_max_size := 0.2
@export var muzzle_smoke_speed := 0.35

@export_group("Casquillos (Shells)")
@export var shell_drop_sound: AudioStream
@export var shell_audio_player: AudioStreamPlayer
@export var shell_drop_delay := 0.36
@export var shell_pitch_jitter := 0.08

@export_group("Pasos y sonidos de movimiento")
@export var walk_step_sounds: Array[AudioStream] = []
@export var run_step_sounds: Array[AudioStream] = []
@export var step_audio_player: AudioStreamPlayer
@export var walk_step_freq_mult := 1.05
@export var run_step_freq_mult := 1.0
@export var walk_step_volume_db := -4.0
@export var run_step_volume_db := -1.5
@export var crouch_step_volume_offset_db := -6.0
@export var step_pitch_jitter := 0.11
@export var step_volume_jitter_db := 1.8

@export_group("Sonido ambiental")
@export var ambient_sound: AudioStream
@export var ambient_audio_player: AudioStreamPlayer
@export var ambient_volume_db := -10.0
@export var ambient_autoplay := true
@export var ambient_loop := true
@export var ambient_loop_length := 510.0

@export_group("Sonido de linterna")
@export var flashlight_on_sound: AudioStream
@export var flashlight_off_sound: AudioStream
@export var flashlight_audio_player: AudioStreamPlayer
@export var flashlight_sound_volume_db := -2.0
@export var flashlight_pitch_jitter := 0.04

@export_group("Recarga (Tecla R)")
@export var reload_enabled := true
@export var mag_size := 15
@export var ammo_in_mag := 15
@export var reload_duration := 1.35
@export var auto_reload_on_empty := true
@export var reload_sound: AudioStream
@export var reload_audio_player: AudioStreamPlayer
@export var reload_pitch_jitter := 0.03
@export var reload_anim_name: StringName = &"Armature|FPS_Pistol_Reload"
@export var reload_anim_speed_scale := 1.0
@export var reload_drop_y := 0.075
@export var reload_tilt_roll := 0.24
@export var reload_tilt_pitch := -0.14

@export_group("Head bob")
@export var bob_freq := 2.15
@export var sprint_bob_freq_mult := 1.18
@export var bob_vertical := 0.016
@export var bob_side := 0.009
@export var bob_roll := 0.0065
@export var bob_pitch := 0.0038
@export var sprint_bob_mult := 1.25
@export var crouch_bob_mult := 0.55

@export_group("Idle y respiración")
@export var breath_freq := 1.85
@export var breath_vertical := 0.0075
@export var breath_side := 0.003
@export var breath_pitch := 0.0045
@export var breath_roll := 0.0035
@export var exertion_recovery_rate := 0.22

@export_group("Salto y aterrizaje")
@export var landing_strength := 0.18
@export var spring_stiffness := 135.0
@export var spring_damping := 11.5
@export var jump_viewmodel_drop := 0.025
@export var land_viewmodel_mult := 0.55

@export_group("Inclinación Q/E")
@export var lean_angle := 0.24
@export var lean_side_offset := 0.16
@export var lean_drop_offset := 0.045
@export var lean_speed := 9.5
@export var lean_overshoot := 0.12
@export var lean_wall_margin := 0.18
@export var lean_min_peek_ratio := 0.15
@export var lean_wall_bump_strength := 1.85
@export var invert_lean_sign := false

@export_group("Bodycam shader")
@export var bodycam_material: ShaderMaterial
@export var motion_smooth_speed := 12.0

@export_group("PS2 filter")
@export var ps2_filter_enabled := true
@export var ps2_low_res := Vector2(537.6, 403.2)
@export var ps2_color_levels := 12.0
@export var ps2_dither := 0.6

@export_group("Linterna")
@export var flashlight_enabled_default := true
@export var flashlight_follow_speed := 14.0
@export var flashlight_rot_follow_speed := 16.0
@export var flashlight_sway_lag := 0.55
@export var flashlight_bob_mult := 1.35
@export var flashlight_bump_pitch := -0.18
@export var flashlight_bump_roll := 0.22

@export_group("Viewmodel 3D")
@export var viewmodel_node_path: NodePath = ^"Head/Camera3D/Sketchfab_Scene"
@export var viewmodel_anim_player_path: NodePath = ^"Head/Camera3D/Sketchfab_Scene/AnimationPlayer"
@export var idle_anim_name: StringName = &"Armature|FPS_Pistol_Idle"
@export var walk_anim_name: StringName = &"Armature|FPS_Pistol_Walk"
@export var walk_anim_speed_scale := 0.85
@export var crouch_anim_speed_scale := 0.7
@export var viewmodel_sway_x := 0.022
@export var viewmodel_sway_y := 0.018
@export var viewmodel_bob_x := 0.007
@export var viewmodel_bob_y := 0.007
@export var viewmodel_follow_speed := 22.0
@export var viewmodel_wall_check_dist := 0.85
@export var viewmodel_wall_pullback_z := 0.52
@export var viewmodel_wall_drop_y := 0.34

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var col: CollisionShape3D = $CollisionShape3D
@onready var flashlight: SpotLight3D = $Head/Flashlight

var viewmodel_root: Node3D
var viewmodel_anim_player: AnimationPlayer

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var capsule: CapsuleShape3D
var cam_base_pos: Vector3
var cur_height := 1.8

var sway := Vector2.ZERO
var bob_time := 0.0
var _step_phase := 0.0
var _last_step_half_cycle: int = 0
var _was_moving_for_step: bool = false
var _last_walk_step_idx: int = -1
var _last_run_step_idx: int = -1
var _step_foot_alt: float = 1.0
var _ambient_elapsed: float = 0.0
var breath_phase := 0.0
var move_factor := 0.0
var extra_pitch := 0.0
var exertion := 0.0
var _motion_intensity := 0.0

var stamina_ratio: float = 1.0
var fatigue_level: float = 0.0
var breath_pulse: float = 0.0
var _stamina_regen_timer: float = 0.0
var _sprint_exhausted_lock: bool = false

var land_offset := 0.0
var land_vel := 0.0
var _jump_vm_dip := 0.0

var crouching := false
var sprinting := false
var _sprint_blend: float = 0.0
var aiming := false
var _aim_blend: float = 0.0
var reloading := false
var _reload_timer: float = 0.0
var _reload_active_duration: float = 1.35
var _reload_blend: float = 0.0
var sliding := false
var slide_timer: float = 0.0
var slide_dir: Vector3 = Vector3.ZERO
var _slide_blend: float = 0.0
var was_on_floor := true
var coyote_timer := 0.0
var jump_buffer_timer := 0.0

var _fire_timer: float = 0.0
var _fire_anim_timer: float = 0.0
var _last_fire_sound_idx: int = -1
var _pending_shell_timers: Array[float] = []
var _recoil_pos := Vector3.ZERO
var _recoil_rot := Vector3.ZERO
var _recoil_cam_pitch: float = 0.0
var _recoil_cam_yaw: float = 0.0
var _recoil_climb_pitch: float = 0.0
var _recoil_climb_yaw: float = 0.0
var _recoil_climb_dir: float = 1.0
var _cam_shake_strength: float = 0.0
var _cam_shake_pos := Vector3.ZERO
var _cam_shake_rot := Vector3.ZERO
var _fire_fov_offset: float = 0.0
var _fire_blur: float = 0.0
var _muzzle_flash_timer: float = 0.0

var _bullet_hole_mesh: QuadMesh = null
var _bullet_hole_material: StandardMaterial3D = null
var _spawned_bullet_holes: Array[Node3D] = []
var _smoke_tex: GradientTexture2D = null
var _smoke_quad: QuadMesh = null

var lean_factor: float = 0.0
var lean_vel: float = 0.0
var _lean_side_offset: Vector3 = Vector3.ZERO
var _effective_lean: float = 0.0
var _prev_wall_blocked: bool = false
var _lean_bump: float = 0.0
var _lean_bump_vel: float = 0.0


var flashlight_on: bool = true
var _flashlight_base_pos: Vector3 = Vector3.ZERO
var _flashlight_pos_offset: Vector3 = Vector3.ZERO
var _flashlight_rot_offset: Vector2 = Vector2.ZERO

var _vm_base_pos: Vector3 = Vector3.ZERO
var _vm_base_rot: Vector3 = Vector3.ZERO
var _vm_base_scale: Vector3 = Vector3.ONE
var _vm_pos_offset: Vector3 = Vector3.ZERO
var _vm_rot_offset: Vector3 = Vector3.ZERO
var _vm_wall_prox: float = 0.0
var _vm_bob_phase: float = 0.0
var _fl_base_energy: float = 1.0
var _fl_warmup: float = 1.0
var _fl_flicker_time: float = 0.0
var _fl_jolt: float = 0.0
var _ammo_root: CanvasLayer = null
var _ammo_ctrl: Control = null
var _ammo_number: Label = null
var _ammo_max: Label = null
var _ammo_prev_count: int = -1
var _ammo_punch_tween: Tween = null


func _lean_sign() -> float:
	return -1.0 if invert_lean_sign else 1.0


func _active_joypad_device() -> int:
	var connected := Input.get_connected_joypads()
	if connected.is_empty():
		return gamepad_device
	if connected.has(gamepad_device):
		return gamepad_device
	return connected[0]


func _rumble(weak_mag: float, strong_mag: float, duration: float) -> void:
	if not gamepad_vibration_enabled or not gamepad_enabled:
		return
	var dev := _active_joypad_device()
	if Input.get_connected_joypads().has(dev):
		Input.start_joy_vibration(dev, clampf(weak_mag, 0.0, 1.0), clampf(strong_mag, 0.0, 1.0), duration)


func _apply_look_delta(dx: float, dy: float) -> void:
	var aim_sens_mult: float = lerpf(1.0, 0.65, _aim_blend)
	rotate_y(-dx * aim_sens_mult)
	head.rotation.x = clamp(head.rotation.x - dy * aim_sens_mult, deg_to_rad(-85), deg_to_rad(85))
	var sway_scale: float = lerpf(1.0, aim_sway_mult, _aim_blend)
	sway.x = clamp(sway.x + dx * sway_amount * sway_scale, -sway_max, sway_max)
	sway.y = clamp(sway.y + dy * sway_amount * sway_scale, -sway_max, sway_max)


func _process_gamepad_look(delta: float) -> void:
	if not gamepad_enabled or get_tree().paused:
		return
	var connected := Input.get_connected_joypads()
	if connected.is_empty():
		return
	var dev := _active_joypad_device()
	var raw_x := Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X)
	var raw_y := Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y)
	var stick := Vector2(raw_x, raw_y)
	var dz := clampf(gamepad_deadzone, 0.01, 0.85)
	if stick.length() <= dz:
		return
	var scaled_mag := clampf((stick.length() - dz) / (1.0 - dz), 0.0, 1.0)
	var curved_mag := pow(scaled_mag, 1.25)
	var dir := stick.normalized() * curved_mag
	var y_sign := -1.0 if gamepad_invert_y else 1.0
	var dx := dir.x * gamepad_look_sensitivity * delta
	var dy := dir.y * gamepad_look_sensitivity * y_sign * delta
	_apply_look_delta(dx, dy)


func _configure_stream_loop(stream: AudioStream, enable_loop: bool) -> void:
	if stream == null:
		return
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if enable_loop else AudioStreamWAV.LOOP_DISABLED
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = enable_loop
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = enable_loop


func _on_ambient_finished() -> void:
	if get_tree().paused:
		return
	if ambient_loop and ambient_autoplay and ambient_sound != null and ambient_audio_player != null:
		_ambient_elapsed = 0.0
		ambient_audio_player.play()


func _setup_audio_players() -> void:
	if fire_audio_player == null:
		var fp := AudioStreamPlayer.new()
		fp.name = "FireAudioPlayer"
		fp.max_polyphony = 4
		add_child(fp)
		fire_audio_player = fp

	if shell_audio_player == null:
		var sp := AudioStreamPlayer.new()
		sp.name = "ShellAudioPlayer"
		sp.max_polyphony = 6
		add_child(sp)
		shell_audio_player = sp

	if step_audio_player == null:
		var stp := AudioStreamPlayer.new()
		stp.name = "StepAudioPlayer"
		stp.max_polyphony = 4
		add_child(stp)
		step_audio_player = stp

	if reload_audio_player == null:
		var rp := AudioStreamPlayer.new()
		rp.name = "ReloadAudioPlayer"
		rp.max_polyphony = 2
		add_child(rp)
		reload_audio_player = rp

	if flashlight_audio_player == null:
		var flp := AudioStreamPlayer.new()
		flp.name = "FlashlightAudioPlayer"
		flp.max_polyphony = 2
		flp.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(flp)
		flashlight_audio_player = flp
	else:
		flashlight_audio_player.process_mode = Node.PROCESS_MODE_PAUSABLE

	if ambient_audio_player == null:
		var ap := AudioStreamPlayer.new()
		ap.name = "AmbientAudioPlayer"
		ap.max_polyphony = 1
		ap.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(ap)
		ambient_audio_player = ap
	else:
		ambient_audio_player.process_mode = Node.PROCESS_MODE_PAUSABLE

	if not ambient_audio_player.finished.is_connected(_on_ambient_finished):
		ambient_audio_player.finished.connect(_on_ambient_finished)

	if ambient_sound != null:
		_configure_stream_loop(ambient_sound, ambient_loop)
		ambient_audio_player.stream = ambient_sound
		ambient_audio_player.volume_db = ambient_volume_db
		_ambient_elapsed = 0.0
		if ambient_autoplay and not ambient_audio_player.playing:
			ambient_audio_player.play()


func _play_flashlight_sound(turned_on: bool) -> void:
	if flashlight_audio_player == null:
		return
	var stream := flashlight_on_sound if turned_on else flashlight_off_sound
	if stream == null:
		stream = flashlight_off_sound if turned_on else flashlight_on_sound
	if stream == null:
		return
	flashlight_audio_player.stream = stream
	flashlight_audio_player.volume_db = flashlight_sound_volume_db
	flashlight_audio_player.pitch_scale = clampf(
		1.0 + randf_range(-flashlight_pitch_jitter, flashlight_pitch_jitter),
		0.7,
		1.4
	)
	flashlight_audio_player.play()


func _pick_non_repeating_index(count: int, last_idx: int) -> int:
	if count <= 1:
		return 0
	if count == 2:
		if last_idx == 0:
			return 1
		if last_idx == 1:
			return 0
		return randi() % 2
	var idx := randi() % count
	if idx == last_idx:
		idx = (idx + 1 + (randi() % (count - 1))) % count
	return idx


func _play_fire_sound() -> void:
	if fire_audio_player == null:
		return
	var valid_streams: Array[AudioStream] = []
	for stream in fire_sounds:
		if stream != null:
			valid_streams.append(stream)
	if valid_streams.is_empty():
		return

	var chosen_idx := _pick_non_repeating_index(valid_streams.size(), _last_fire_sound_idx)
	_last_fire_sound_idx = chosen_idx
	fire_audio_player.stream = valid_streams[chosen_idx]
	fire_audio_player.pitch_scale = 1.0 + randf_range(-fire_pitch_jitter, fire_pitch_jitter)
	fire_audio_player.play()


func _play_shell_drop_sound() -> void:
	if shell_drop_sound == null or shell_audio_player == null:
		return
	shell_audio_player.stream = shell_drop_sound
	shell_audio_player.pitch_scale = 1.0 + randf_range(-shell_pitch_jitter, shell_pitch_jitter)
	shell_audio_player.play()


func _collect_valid_streams(list: Array[AudioStream]) -> Array[AudioStream]:
	var result: Array[AudioStream] = []
	for s in list:
		if s != null:
			result.append(s)
	return result


func _play_step_sound(is_running: bool) -> void:
	if step_audio_player == null:
		return
	var walk_list := _collect_valid_streams(walk_step_sounds)
	var run_list := _collect_valid_streams(run_step_sounds)

	var use_run_list := is_running and not run_list.is_empty()
	var active_list := run_list if use_run_list else walk_list
	if active_list.is_empty():
		return

	var chosen_idx := 0
	if use_run_list:
		chosen_idx = _pick_non_repeating_index(active_list.size(), _last_run_step_idx)
		_last_run_step_idx = chosen_idx
	else:
		chosen_idx = _pick_non_repeating_index(active_list.size(), _last_walk_step_idx)
		_last_walk_step_idx = chosen_idx

	_step_foot_alt = -_step_foot_alt
	var foot_pitch_bias: float = _step_foot_alt * (step_pitch_jitter * 0.35)
	var base_vol: float = run_step_volume_db if is_running else walk_step_volume_db
	if crouching and not is_running:
		base_vol += crouch_step_volume_offset_db

	step_audio_player.stream = active_list[chosen_idx]
	step_audio_player.volume_db = base_vol + randf_range(-step_volume_jitter_db, step_volume_jitter_db)
	step_audio_player.pitch_scale = clampf(
		1.0 + foot_pitch_bias + randf_range(-step_pitch_jitter, step_pitch_jitter),
		0.65,
		1.45
	)
	step_audio_player.play()


func _process_camera_bob_steps(delta: float, moving: bool, speed_h: float, active_bob_freq: float, is_running: bool) -> void:
	if not moving:
		_was_moving_for_step = false
		return
	var rate_mult: float = run_step_freq_mult if is_running else walk_step_freq_mult
	_step_phase += delta * speed_h * active_bob_freq * rate_mult
	var current_half_cycle: int = int(floor((_step_phase + PI * 0.5) / PI))
	if not _was_moving_for_step:
		_was_moving_for_step = true
		_last_step_half_cycle = current_half_cycle
		_play_step_sound(is_running)
		return
	if current_half_cycle != _last_step_half_cycle:
		_last_step_half_cycle = current_half_cycle
		_play_step_sound(is_running)


func _play_reload_sound() -> void:
	if reload_sound == null or reload_audio_player == null:
		return
	reload_audio_player.stream = reload_sound
	reload_audio_player.pitch_scale = 1.0 + randf_range(-reload_pitch_jitter, reload_pitch_jitter)
	reload_audio_player.play()


func _process_shell_timers(delta: float) -> void:
	if _pending_shell_timers.is_empty():
		return
	var i := _pending_shell_timers.size() - 1
	while i >= 0:
		var t: float = _pending_shell_timers[i] - delta
		if t <= 0.0:
			_pending_shell_timers.remove_at(i)
			_play_shell_drop_sound()
		else:
			_pending_shell_timers[i] = t
		i -= 1


func _setup_muzzle_light() -> void:
	if muzzle_light == null:
		var omni := OmniLight3D.new()
		omni.name = "MuzzleFlashLight"
		omni.position = Vector3(0.08, -0.06, -0.55)
		omni.light_color = muzzle_light_color
		omni.light_energy = muzzle_light_energy
		omni.omni_range = muzzle_light_range
		omni.omni_attenuation = 1.4
		omni.shadow_enabled = false
		camera.add_child(omni)
		muzzle_light = omni
	else:
		muzzle_light.light_color = muzzle_light_color
		if muzzle_light is OmniLight3D:
			(muzzle_light as OmniLight3D).omni_range = muzzle_light_range
	muzzle_light.visible = false


func _setup_bullet_impact_resources() -> void:
	_bullet_hole_mesh = QuadMesh.new()
	_bullet_hole_mesh.size = Vector2(bullet_hole_size, bullet_hole_size)

	_bullet_hole_material = StandardMaterial3D.new()
	_bullet_hole_material.albedo_color = bullet_hole_color
	_bullet_hole_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_bullet_hole_material.roughness = 0.95
	_bullet_hole_material.metallic = 0.0
	_bullet_hole_material.cull_mode = BaseMaterial3D.CULL_DISABLED

	var hole_grad := Gradient.new()
	hole_grad.set_color(0, Color(1, 1, 1, 1))
	hole_grad.set_color(1, Color(1, 1, 1, 0))
	hole_grad.add_point(0.8, Color(1, 1, 1, 1))
	var hole_tex := GradientTexture2D.new()
	hole_tex.gradient = hole_grad
	hole_tex.fill = GradientTexture2D.FILL_RADIAL
	hole_tex.fill_from = Vector2(0.5, 0.5)
	hole_tex.fill_to = Vector2(1.0, 0.5)
	hole_tex.width = 64
	hole_tex.height = 64
	_bullet_hole_material.albedo_texture = hole_tex


func _register_bullet_hole(hole_node: Node3D) -> void:
	while _spawned_bullet_holes.size() >= maxi(max_bullet_holes, 1):
		var oldest: Node3D = _spawned_bullet_holes.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()
	_spawned_bullet_holes.append(hole_node)


func _schedule_bullet_hole_cleanup(hole_inst: MeshInstance3D, hole_mat: StandardMaterial3D) -> void:
	var total_life: float = maxf(bullet_hole_lifetime, 0.25)
	var fade_dur: float = minf(0.45, total_life * 0.35)
	var wait_dur: float = maxf(total_life - fade_dur, 0.05)

	var tween := hole_inst.create_tween()
	tween.tween_interval(wait_dur)
	tween.tween_property(hole_mat, "albedo_color:a", 0.0, fade_dur)
	tween.tween_callback(func() -> void:
		if is_instance_valid(hole_inst):
			_spawned_bullet_holes.erase(hole_inst)
			hole_inst.queue_free()
	)


func _spawn_bullet_impact(hit_pos: Vector3, hit_normal: Vector3, ray_origin: Vector3) -> void:
	var world_root: Node = get_tree().current_scene
	if world_root == null:
		world_root = get_parent()
	if world_root == null:
		return

	var n: Vector3 = hit_normal.normalized()
	if n.length_squared() < 0.0001:
		n = (ray_origin - hit_pos).normalized()

	if bullet_tracer_enabled and camera != null:
		var muzzle_world: Vector3 = muzzle_light.global_position if muzzle_light != null else camera.to_global(Vector3(0.08, -0.06, -0.55))
		var dist: float = muzzle_world.distance_to(hit_pos)
		if dist > 0.15:
			var tracer_inst := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.004
			cyl.bottom_radius = 0.004
			cyl.height = dist
			cyl.radial_segments = 6
			tracer_inst.mesh = cyl

			var tracer_mat := StandardMaterial3D.new()
			tracer_mat.albedo_color = bullet_tracer_color
			tracer_mat.emission_enabled = true
			tracer_mat.emission = Color(bullet_tracer_color.r, bullet_tracer_color.g, bullet_tracer_color.b, 1.0)
			tracer_mat.emission_energy_multiplier = 3.5
			tracer_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			tracer_inst.material_override = tracer_mat

			world_root.add_child(tracer_inst)
			var mid: Vector3 = muzzle_world.lerp(hit_pos, 0.5)
			tracer_inst.global_position = mid
			var dir: Vector3 = (hit_pos - muzzle_world).normalized()
			var up_ref: Vector3 = Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
			var t_right: Vector3 = up_ref.cross(dir).normalized()
			var t_up: Vector3 = dir.cross(t_right).normalized()
			tracer_inst.global_transform.basis = Basis(t_right, dir, t_up)

			var tr_tween := tracer_inst.create_tween()
			tr_tween.tween_interval(maxf(bullet_tracer_duration, 0.015))
			tr_tween.tween_callback(func() -> void:
				if is_instance_valid(tracer_inst):
					tracer_inst.queue_free()
			)

	if _bullet_hole_mesh != null and _bullet_hole_material != null:
		var hole_inst := MeshInstance3D.new()
		hole_inst.mesh = _bullet_hole_mesh
		var hole_mat := _bullet_hole_material.duplicate() as StandardMaterial3D
		hole_mat.albedo_color = bullet_hole_color
		hole_inst.material_override = hole_mat
		hole_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(hole_inst)
		hole_inst.global_position = hit_pos + n * 0.004

		var up_vec: Vector3 = Vector3.UP if absf(n.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
		var tangent_x: Vector3 = up_vec.cross(n).normalized()
		var tangent_y: Vector3 = n.cross(tangent_x).normalized()
		var basis_m := Basis(tangent_x, tangent_y, n).rotated(n, randf_range(0.0, TAU))
		hole_inst.global_transform.basis = basis_m
		_register_bullet_hole(hole_inst)
		_schedule_bullet_hole_cleanup(hole_inst, hole_mat)

	if bullet_spark_enabled:
		var spark_inst := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.022
		sphere.height = 0.044
		sphere.radial_segments = 8
		sphere.rings = 6
		spark_inst.mesh = sphere

		var spark_mat := StandardMaterial3D.new()
		spark_mat.albedo_color = bullet_spark_color
		spark_mat.emission_enabled = true
		spark_mat.emission = Color(bullet_spark_color.r, bullet_spark_color.g, bullet_spark_color.b, 1.0)
		spark_mat.emission_energy_multiplier = 6.0
		spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		spark_inst.material_override = spark_mat

		world_root.add_child(spark_inst)
		spark_inst.global_position = hit_pos + n * 0.015

		var spark_light := OmniLight3D.new()
		spark_light.light_color = bullet_spark_color
		spark_light.light_energy = 2.4
		spark_light.omni_range = 1.6
		spark_light.shadow_enabled = false
		spark_inst.add_child(spark_light)

		var sp_tween := spark_inst.create_tween()
		sp_tween.tween_interval(maxf(bullet_spark_duration, 0.02))
		sp_tween.tween_callback(func() -> void:
			if is_instance_valid(spark_inst):
				spark_inst.queue_free()
		)

	if bullet_smoke_enabled:
		_spawn_bullet_smoke(hit_pos, n, world_root)


func _get_smoke_texture() -> GradientTexture2D:
	if _smoke_tex != null:
		return _smoke_tex
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.9))
	g.set_color(1, Color(1, 1, 1, 0.0))
	g.add_point(0.35, Color(1, 1, 1, 0.65))
	g.add_point(0.7, Color(1, 1, 1, 0.2))
	_smoke_tex = GradientTexture2D.new()
	_smoke_tex.gradient = g
	_smoke_tex.fill = GradientTexture2D.FILL_RADIAL
	_smoke_tex.fill_from = Vector2(0.5, 0.5)
	_smoke_tex.fill_to = Vector2(1.0, 0.5)
	_smoke_tex.width = 128
	_smoke_tex.height = 128
	return _smoke_tex


# One soft, camera-facing puff that grows, drifts, and fades.
func _get_smoke_quad() -> QuadMesh:
	if _smoke_quad == null:
		_smoke_quad = QuadMesh.new()
		_smoke_quad.size = Vector2.ONE
	return _smoke_quad


# Unshaded so the muzzle light cannot blow the smoke out to white.
func _make_smoke_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.albedo_texture = _get_smoke_texture()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_write = true
	return mat


# Builds shared resources and compiles the shaders used by firing effects
# before the first shot, so the first trigger pull does not hitch.
# Distance culling for static map meshes. Frustum culling is already automatic
# in Godot; this adds a far cutoff with a margin. Meshes that already have a
# visibility range set in the editor are left untouched.
func _setup_distance_culling() -> void:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		return
	var map_root: Node = scene_root.find_child("MapaBlender", true, false)
	if map_root == null:
		map_root = scene_root
	var stack: Array[Node] = [map_root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == self:
			continue
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_begin = 0.0
				mi.visibility_range_end = cull_distance
				mi.visibility_range_end_margin = cull_margin
				mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		for child in n.get_children():
			stack.push_back(child)


# Linear depth fog that becomes fully opaque just before chunks get culled,
# so distant map pop-in is hidden. Edits the scene's WorldEnvironment.
func _setup_fog() -> void:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		return
	var we := scene_root.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if we == null or we.environment == null:
		return
	var env: Environment = we.environment
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = fog_color
	env.fog_depth_end = maxf(cull_distance - cull_margin, 1.0)
	env.fog_depth_begin = env.fog_depth_end * fog_start_ratio


func _prewarm_firing_effects() -> void:
	if camera == null:
		return
	_get_smoke_texture()
	var root := Node3D.new()
	camera.add_child(root)
	root.position = Vector3(0.0, 0.0, -0.3)
	var probes: Array = [
		_get_smoke_quad(),
		SphereMesh.new(),
		CylinderMesh.new(),
	]
	for m in probes:
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.scale = Vector3.ONE * 0.0001
		mi.material_override = _make_smoke_material(Color(1, 1, 1, 0.01))
		root.add_child(mi)
	var bright := StandardMaterial3D.new()
	bright.emission_enabled = true
	bright.emission = Color(1, 1, 1)
	bright.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bright.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var bi := MeshInstance3D.new()
	bi.mesh = SphereMesh.new()
	bi.scale = Vector3.ONE * 0.0001
	bi.material_override = bright
	root.add_child(bi)
	var probe_light := OmniLight3D.new()
	probe_light.light_energy = 0.001
	probe_light.omni_range = 0.1
	probe_light.shadow_enabled = false
	root.add_child(probe_light)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(root):
		root.queue_free()


func _spawn_smoke_puff(world_root: Node, pos: Vector3, drift: Vector3, start_size: float, end_size: float, life: float, color: Color, delay: float) -> void:
	var puff := MeshInstance3D.new()
	puff.mesh = _get_smoke_quad()
	var mat := _make_smoke_material(color)
	puff.material_override = mat
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	world_root.add_child(puff)
	puff.global_position = pos
	puff.scale = Vector3.ONE * maxf(start_size, 0.005)

	var dur: float = maxf(life, 0.1)
	var tw := puff.create_tween()
	tw.set_parallel(true)
	var s := tw.tween_property(puff, "scale", Vector3.ONE * maxf(end_size, start_size), dur)
	s.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	s.set_delay(delay)
	var m := tw.tween_property(puff, "global_position", pos + drift, dur)
	m.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	m.set_delay(delay)
	var a := tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	a.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	a.set_delay(delay)

	get_tree().create_timer(dur + delay + 0.05).timeout.connect(func() -> void:
		if is_instance_valid(puff):
			puff.queue_free()
	)


func _spawn_bullet_smoke(hit_pos: Vector3, n: Vector3, world_root: Node) -> void:
	var dur: float = maxf(bullet_smoke_duration, 0.1)
	var base: Vector3 = hit_pos + n * 0.03
	var wobble := Vector3(randf_range(-0.01, 0.01), randf_range(0.0, 0.01), randf_range(-0.01, 0.01))
	_spawn_smoke_puff(world_root, base, n * 0.1 + Vector3(0, 0.03, 0) + wobble,
		0.03, bullet_smoke_max_radius * 2.0, dur, bullet_smoke_color, 0.0)
	_spawn_smoke_puff(world_root, base, n * 0.06 + wobble,
		0.02, bullet_smoke_max_radius * 1.3, dur * 0.8, bullet_smoke_color * Color(1, 1, 1, 0.6), 0.04)


func _spawn_muzzle_smoke(shot_scale: float) -> void:
	if camera == null:
		return
	var world_root: Node = get_tree().current_scene
	if world_root == null:
		world_root = get_parent()
	if world_root == null:
		return

	var muzzle_world: Vector3 = muzzle_light.global_position if muzzle_light != null else camera.to_global(Vector3(0.08, -0.06, -0.55))
	var fwd: Vector3 = (-camera.global_transform.basis.z).normalized()
	var right: Vector3 = camera.global_transform.basis.x.normalized()
	var up: Vector3 = camera.global_transform.basis.y.normalized()
	var life: float = maxf(muzzle_smoke_lifetime, 0.2)
	var count: int = maxi(muzzle_smoke_puffs, 1)

	for i in count:
		var t: float = float(i) / float(maxi(count - 1, 1))
		var spread: Vector3 = right * randf_range(-0.04, 0.04) + up * randf_range(-0.03, 0.03)
		var pos: Vector3 = muzzle_world + fwd * (0.02 + t * 0.05) + spread
		var drift: Vector3 = fwd * muzzle_smoke_speed * randf_range(0.7, 1.1) * (0.6 + t * 0.6) \
			+ up * randf_range(0.06, 0.12) + right * randf_range(-0.04, 0.06)
		var start_size: float = lerpf(0.05, 0.09, t) * clampf(shot_scale, 0.6, 1.2)
		var end_size: float = muzzle_smoke_max_size * randf_range(0.8, 1.2) * (0.7 + t * 0.4)
		var col: Color = muzzle_smoke_color
		col.a *= randf_range(0.75, 1.0) * (1.0 - t * 0.35)
		_spawn_smoke_puff(world_root, pos, drift, start_size, end_size, life * randf_range(0.85, 1.15), col, t * 0.035)


func _process_bullet_raycast() -> void:
	if not bullet_impact_enabled or camera == null:
		return
	var space := get_world_3d().direct_space_state
	var origin: Vector3 = camera.global_position
	var forward: Vector3 = (-camera.global_transform.basis.z).normalized()
	var end_pos: Vector3 = origin + forward * maxf(bullet_max_distance, 1.0)
	var query := PhysicsRayQueryParameters3D.create(origin, end_pos, bullet_collision_mask, [get_rid()])
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit: Dictionary = space.intersect_ray(query)
	if not hit.is_empty():
		var hit_pos: Vector3 = hit["position"] as Vector3
		var hit_normal: Vector3 = hit["normal"] as Vector3
		_spawn_bullet_impact(hit_pos, hit_normal, origin)


func _setup_ps2_filter() -> void:
	if not ps2_filter_enabled or camera == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shader_completo_ps2_filter.gdshader")
	mat.set_shader_parameter("low_res", ps2_low_res)
	mat.set_shader_parameter("color_levels", ps2_color_levels)
	mat.set_shader_parameter("dither_strength", ps2_dither)
	var rect := ColorRect.new()
	rect.material = mat
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	layer.add_child(rect)


func _ready() -> void:
	randomize()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	cam_base_pos = camera.position
	camera.fov = base_fov
	capsule = col.shape.duplicate() as CapsuleShape3D
	col.shape = capsule
	cur_height = stand_height
	ammo_in_mag = clampi(ammo_in_mag, 0, maxi(mag_size, 1))
	_setup_inputs()
	_setup_viewmodel()
	_setup_ps2_filter()
	_setup_muzzle_light()
	_setup_bullet_impact_resources()
	call_deferred("_prewarm_firing_effects")
	call_deferred("_setup_distance_culling")
	call_deferred("_setup_fog")
	_setup_audio_players()
	_setup_ammo_hud()

	if flashlight != null:
		_flashlight_base_pos = flashlight.position
		flashlight_on = flashlight_enabled_default
		flashlight.visible = flashlight_on
		_fl_base_energy = flashlight.light_energy


func _update_flashlight_realism(delta: float) -> void:
	if flashlight == null or not flashlight_on:
		return
	_fl_flicker_time += delta
	# Calentamiento: al encender, parpadea unos 0.2 s antes de estabilizarse
	_fl_warmup = minf(1.0, _fl_warmup + delta * 4.5)
	var warm_mult: float = 1.0
	if _fl_warmup < 1.0:
		warm_mult = _fl_warmup * randf_range(0.25, 1.0)
	# Zumbido eléctrico muy leve, de baja amplitud
	var hum: float = sin(_fl_flicker_time * 23.0) * sin(_fl_flicker_time * 7.3 + 1.1)
	var idle_mult: float = 1.0 - maxf(0.0, hum) * 0.04
	# Sacudidas (aterrizar, golpe de lean) y microcortes ocasionales
	if absf(land_vel) > 1.2 or absf(_lean_bump) > 0.04:
		_fl_jolt = 1.0
	if randf() < delta * 0.4:
		_fl_jolt = maxf(_fl_jolt, randf_range(0.35, 0.8))
	_fl_jolt = maxf(0.0, _fl_jolt - delta * 5.0)
	var jolt_mult: float = 1.0 - _fl_jolt * randf_range(0.15, 0.5)
	flashlight.light_energy = _fl_base_energy * warm_mult * idle_mult * jolt_mult


func _setup_ammo_hud() -> void:
	_ammo_root = CanvasLayer.new()
	_ammo_root.name = "AmmoHUD"
	_ammo_root.layer = 5
	add_child(_ammo_root)

	_ammo_ctrl = Control.new()
	_ammo_ctrl.name = "AmmoControl"
	_ammo_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ammo_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ammo_ctrl.modulate.a = 0.0
	_ammo_root.add_child(_ammo_ctrl)

	var row := HBoxContainer.new()
	row.name = "AmmoRow"
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	row.offset_left = -160.0
	row.offset_right = -32.0
	row.offset_top = -52.0
	row.offset_bottom = -26.0
	row.alignment = BoxContainer.ALIGNMENT_END
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 2)
	_ammo_ctrl.add_child(row)

	_ammo_number = Label.new()
	_ammo_number.name = "AmmoNumber"
	_ammo_number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ammo_number.add_theme_font_size_override("font_size", 28)
	_ammo_number.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.92))
	row.add_child(_ammo_number)

	_ammo_max = Label.new()
	_ammo_max.name = "AmmoMax"
	_ammo_max.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ammo_max.size_flags_vertical = Control.SIZE_SHRINK_END
	_ammo_max.add_theme_font_size_override("font_size", 15)
	_ammo_max.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.42))
	row.add_child(_ammo_max)


func _update_ammo_hud(delta: float) -> void:
	if _ammo_root == null or _ammo_ctrl == null:
		return
	# Solo visible cuando el jugador está activo (partida iniciada, sin pausa)
	var active: bool = is_physics_processing() and not get_tree().paused
	_ammo_ctrl.modulate.a = move_toward(_ammo_ctrl.modulate.a, 1.0 if active else 0.0, delta * 2.5)
	if not active:
		return

	if _ammo_prev_count != ammo_in_mag:
		if _ammo_prev_count >= 0:
			_punch_ammo_number()
		_ammo_prev_count = ammo_in_mag
	_ammo_number.text = str(ammo_in_mag)
	_ammo_max.text = "/%d" % mag_size

	# Sin colores llamativos: el número se atenúa al recargar y se apaga en rojo sin munición
	var col: Color = Color(1.0, 1.0, 1.0, 0.92)
	if reloading:
		col = Color(1.0, 1.0, 1.0, 0.4)
	elif ammo_in_mag <= 0:
		col = Color(0.85, 0.35, 0.33, 0.95)
	_ammo_number.add_theme_color_override("font_color", col)


func _punch_ammo_number() -> void:
	if _ammo_number == null:
		return
	_ammo_number.pivot_offset = _ammo_number.size * Vector2(1.0, 0.5)
	if _ammo_punch_tween != null and _ammo_punch_tween.is_valid():
		_ammo_punch_tween.kill()
	_ammo_number.scale = Vector2(1.08, 1.08)
	_ammo_punch_tween = create_tween()
	_ammo_punch_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_ammo_punch_tween.tween_property(_ammo_number, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _setup_viewmodel() -> void:
	viewmodel_root = get_node_or_null(viewmodel_node_path) as Node3D
	if viewmodel_root == null:
		viewmodel_root = camera.get_node_or_null(^"Sketchfab_Scene") as Node3D
	if viewmodel_root == null:
		viewmodel_root = camera.get_node_or_null(^"fps_viewmodel") as Node3D

	viewmodel_anim_player = get_node_or_null(viewmodel_anim_player_path) as AnimationPlayer
	if viewmodel_anim_player == null and viewmodel_root != null:
		viewmodel_anim_player = _find_anim_player(viewmodel_root)

	if viewmodel_root != null:
		_vm_base_pos = viewmodel_root.position
		_vm_base_rot = viewmodel_root.rotation
		_vm_base_scale = viewmodel_root.scale
		viewmodel_root.visible = true

	_play_viewmodel_anim(idle_anim_name, 1.0)


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null


func _resolve_vm_anim(desired: StringName) -> StringName:
	if viewmodel_anim_player == null:
		return desired
	if viewmodel_anim_player.has_animation(desired):
		return desired
	var lower_desired := String(desired).to_lower()
	for anim_name in viewmodel_anim_player.get_animation_list():
		var lower_name := anim_name.to_lower()
		if lower_name == lower_desired or lower_name.ends_with("|" + lower_desired) or lower_name.contains(lower_desired):
			return StringName(anim_name)
	for fallback in [&"Armature|FPS_Pistol_Idle", &"Idle", &"idle"]:
		if viewmodel_anim_player.has_animation(fallback):
			return fallback
	var all_anims := viewmodel_anim_player.get_animation_list()
	if all_anims.size() > 0:
		return StringName(all_anims[0])
	return desired


func _play_viewmodel_anim(desired: StringName, speed_scale: float = 1.0, force_restart: bool = false) -> void:
	if viewmodel_anim_player == null:
		return
	var resolved := _resolve_vm_anim(desired)
	if not viewmodel_anim_player.has_animation(resolved):
		return
	viewmodel_anim_player.speed_scale = speed_scale
	if force_restart:
		viewmodel_anim_player.stop()
		viewmodel_anim_player.play(resolved)
	elif viewmodel_anim_player.current_animation != String(resolved) or not viewmodel_anim_player.is_playing():
		viewmodel_anim_player.play(resolved)


func _make_joy_axis_event(axis: JoyAxis, axis_value: float) -> InputEventJoypadMotion:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = axis_value
	return ev


func _make_joy_button_event(button: JoyButton) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	return ev


func _setup_inputs() -> void:
	var bindings := {
		"move_forward": [KEY_W], "move_back": [KEY_S],
		"move_left": [KEY_A], "move_right": [KEY_D],
		"sprint": [KEY_SHIFT], "jump": [KEY_SPACE],
		"crouch": [KEY_C, KEY_CTRL],
		"lean_left": [KEY_Q], "lean_right": [KEY_E],
		"flashlight": [KEY_F],
		"reload": [KEY_R],
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in bindings[action]:
			var exists := false
			for existing in InputMap.action_get_events(action):
				if existing is InputEventKey and existing.physical_keycode == key:
					exists = true
					break
			if not exists:
				var ev := InputEventKey.new()
				ev.physical_keycode = key
				InputMap.action_add_event(action, ev)

	if not InputMap.has_action("aim"):
		InputMap.add_action("aim")
	var aim_exists := false
	for existing in InputMap.action_get_events("aim"):
		if existing is InputEventMouseButton and existing.button_index == MOUSE_BUTTON_RIGHT:
			aim_exists = true
			break
	if not aim_exists:
		var aim_ev := InputEventMouseButton.new()
		aim_ev.button_index = MOUSE_BUTTON_RIGHT
		InputMap.action_add_event("aim", aim_ev)

	if not InputMap.has_action("fire"):
		InputMap.add_action("fire")
	var fire_exists := false
	for existing in InputMap.action_get_events("fire"):
		if existing is InputEventMouseButton and existing.button_index == MOUSE_BUTTON_LEFT:
			fire_exists = true
			break
	if not fire_exists:
		var fire_ev := InputEventMouseButton.new()
		fire_ev.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("fire", fire_ev)

	if gamepad_enabled:
		var joy_axes := {
			"move_left": [_make_joy_axis_event(JOY_AXIS_LEFT_X, -1.0)],
			"move_right": [_make_joy_axis_event(JOY_AXIS_LEFT_X, 1.0)],
			"move_forward": [_make_joy_axis_event(JOY_AXIS_LEFT_Y, -1.0)],
			"move_back": [_make_joy_axis_event(JOY_AXIS_LEFT_Y, 1.0)],
			"fire": [_make_joy_axis_event(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
			"aim": [_make_joy_axis_event(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		}
		for action in joy_axes:
			for axis_ev in joy_axes[action]:
				var exists := false
				for existing in InputMap.action_get_events(action):
					if existing is InputEventJoypadMotion and existing.axis == axis_ev.axis and signf(existing.axis_value) == signf(axis_ev.axis_value):
						exists = true
						break
				if not exists:
					InputMap.action_add_event(action, axis_ev)

		var joy_buttons := {
			"jump": [JOY_BUTTON_A],
			"crouch": [JOY_BUTTON_B],
			"reload": [JOY_BUTTON_X],
			"flashlight": [JOY_BUTTON_Y],
			"sprint": [JOY_BUTTON_LEFT_STICK],
			"lean_left": [JOY_BUTTON_LEFT_SHOULDER],
			"lean_right": [JOY_BUTTON_RIGHT_SHOULDER],
		}
		for action in joy_buttons:
			for btn in joy_buttons[action]:
				var exists := false
				for existing in InputMap.action_get_events(action):
					if existing is InputEventJoypadButton and existing.button_index == btn:
						exists = true
						break
				if not exists:
					InputMap.action_add_event(action, _make_joy_button_event(btn))


func _can_reload() -> bool:
	if not reload_enabled or get_tree().paused or sliding:
		return false
	if reloading or ammo_in_mag >= mag_size:
		return false
	return true


func _start_reload() -> void:
	if not _can_reload():
		return
	reloading = true
	_play_reload_sound()
	var dur: float = maxf(reload_duration, 0.25)
	if viewmodel_anim_player != null:
		var resolved_reload := _resolve_vm_anim(reload_anim_name)
		if viewmodel_anim_player.has_animation(resolved_reload):
			var anim_res := viewmodel_anim_player.get_animation(resolved_reload)
			if anim_res != null and anim_res.length > 0.1:
				dur = anim_res.length / maxf(reload_anim_speed_scale, 0.1)
	_reload_active_duration = dur
	_reload_timer = dur
	_play_viewmodel_anim(reload_anim_name, reload_anim_speed_scale, true)


func _finish_reload() -> void:
	reloading = false
	_reload_timer = 0.0
	ammo_in_mag = mag_size


func _can_shoot() -> bool:
	if not fire_enabled or get_tree().paused or reloading:
		return false
	var using_joy := gamepad_enabled and not Input.get_connected_joypads().is_empty()
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not using_joy:
		return false
	if _fire_timer > 0.0 or _vm_wall_prox > 0.65:
		return false
	if ammo_in_mag <= 0:
		if auto_reload_on_empty and _can_reload():
			_start_reload()
		return false
	return true


func _perform_fire() -> void:
	_fire_timer = fire_cooldown
	_fire_anim_timer = maxf(fire_cooldown, 0.14)
	ammo_in_mag = maxi(ammo_in_mag - 1, 0)

	_play_fire_sound()
	if shell_drop_sound != null:
		if shell_drop_delay <= 0.0:
			_play_shell_drop_sound()
		else:
			_pending_shell_timers.append(shell_drop_delay)

	_process_bullet_raycast()

	var aim_scale: float = lerpf(1.0, 0.68, _aim_blend)
	var crouch_scale: float = 0.84 if crouching else 1.0
	var shot_scale: float = aim_scale * crouch_scale

	if randf() < 0.22:
		_recoil_climb_dir = -_recoil_climb_dir

	_recoil_climb_pitch = clampf(
		_recoil_climb_pitch + recoil_climb_pitch_per_shot * shot_scale * randf_range(0.85, 1.2),
		0.0,
		recoil_climb_max_pitch
	)
	_recoil_climb_yaw = clampf(
		_recoil_climb_yaw + recoil_climb_yaw_per_shot * shot_scale * _recoil_climb_dir * randf_range(0.65, 1.35),
		-recoil_climb_max_yaw,
		recoil_climb_max_yaw
	)

	var snap_pitch: float = (recoil_cam_pitch * randf_range(0.85, 1.25) + _recoil_climb_pitch * 0.45) * shot_scale
	var snap_yaw: float = (randf_range(-recoil_cam_yaw_spread, recoil_cam_yaw_spread) + _recoil_climb_yaw * 0.4) * shot_scale
	_recoil_cam_pitch = clampf(_recoil_cam_pitch + snap_pitch, 0.0, 0.16)
	_recoil_cam_yaw = clampf(_recoil_cam_yaw + snap_yaw, -0.07, 0.07)

	_recoil_pos += Vector3(
		randf_range(-0.008, 0.008) * shot_scale,
		recoil_kick_y * shot_scale * randf_range(0.85, 1.15),
		recoil_kick_z * shot_scale * randf_range(0.9, 1.15)
	)
	_recoil_rot += Vector3(
		recoil_kick_pitch * shot_scale * randf_range(0.88, 1.18),
		_recoil_climb_yaw * 0.55 + randf_range(-0.02, 0.02) * shot_scale,
		randf_range(-1.0, 1.0) * recoil_kick_roll * shot_scale
	)

	_cam_shake_strength = clampf(maxf(_cam_shake_strength, 0.75) + 0.55 * shot_scale, 0.0, 1.5)
	_fire_fov_offset = clampf(_fire_fov_offset + fire_fov_kick * shot_scale, 0.0, 4.0)
	_fire_blur = clampf(maxf(_fire_blur, fire_blur_impulse * 0.85) + fire_blur_impulse * shot_scale, 0.0, 1.0)
	_motion_intensity = maxf(_motion_intensity, _fire_blur)

	_rumble(fire_rumble_weak * shot_scale, fire_rumble_strong * shot_scale, fire_rumble_duration)

	if muzzle_light != null:
		muzzle_light.light_color = muzzle_light_color
		muzzle_light.light_energy = muzzle_light_energy * randf_range(0.85, 1.15)
		muzzle_light.visible = true
		_muzzle_flash_timer = muzzle_flash_duration

	if muzzle_smoke_enabled:
		_spawn_muzzle_smoke(shot_scale)

	sway.y = clampf(sway.y + snap_pitch * 0.8, -sway_max, sway_max)
	sway.x = clampf(sway.x - snap_yaw * 0.8 + randf_range(-0.008, 0.008) * shot_scale, -sway_max, sway_max)
	exertion = clampf(exertion + 0.045, 0.0, 1.0)

	if viewmodel_anim_player != null:
		var resolved_fire := _resolve_vm_anim(fire_anim_name)
		if viewmodel_anim_player.has_animation(resolved_fire):
			_play_viewmodel_anim(fire_anim_name, 1.25, true)

	if ammo_in_mag <= 0 and auto_reload_on_empty and _can_reload():
		_start_reload()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return

	if event.is_action_pressed("flashlight"):
		flashlight_on = not flashlight_on
		if flashlight_on:
			_fl_warmup = 0.0
		if flashlight != null:
			flashlight.visible = flashlight_on
		_play_flashlight_sound(flashlight_on)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("reload"):
		if _can_reload():
			_start_reload()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var rel: Vector2 = event.relative * mouse_sensitivity
		_apply_look_delta(rel.x, rel.y)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
			return
		if _can_shoot():
			_perform_fire()
			get_viewport().set_input_as_handled()


func _can_stand() -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * (cur_height - 0.05)
	var to := global_position + Vector3.UP * (stand_height + 0.05)
	var query := PhysicsRayQueryParameters3D.create(from, to, collision_mask, [get_rid()])
	return space.intersect_ray(query).is_empty()


func _compute_safe_lean_scale(raw_lean: float) -> float:
	var signed_lean: float = raw_lean * _lean_sign()
	if absf(signed_lean) < 0.001 or lean_side_offset <= 0.001:
		return signed_lean

	var side_sign: float = signf(signed_lean)
	var right_axis: Vector3 = global_transform.basis.x.normalized()
	var ray_dir: Vector3 = right_axis * side_sign
	var max_reach: float = absf(signed_lean) * lean_side_offset + lean_wall_margin

	var space := get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3.UP * head.position.y
	var target: Vector3 = origin + ray_dir * max_reach
	var query := PhysicsRayQueryParameters3D.create(origin, target, collision_mask, [get_rid()])
	var hit: Dictionary = space.intersect_ray(query)

	if hit.is_empty():
		return signed_lean

	var hit_pos: Vector3 = hit["position"] as Vector3
	var dist: float = origin.distance_to(hit_pos)
	var allowed_offset: float = maxf(dist - lean_wall_margin, 0.0)
	var allowed_ratio: float = clampf(allowed_offset / maxf(lean_side_offset, 0.001), 0.0, 1.0)

	if allowed_ratio < lean_min_peek_ratio:
		allowed_ratio = 0.0

	return side_sign * minf(absf(signed_lean), allowed_ratio)


func _finish_slide(return_to_stand: bool = false) -> void:
	if not sliding:
		return
	sliding = false
	slide_timer = 0.0
	exertion = clampf(exertion + slide_exertion_gain, 0.0, 1.0)
	if return_to_stand and crouching and _can_stand():
		crouching = false


func _trigger_jump_feedback() -> void:
	land_vel += 0.48
	_jump_vm_dip = jump_viewmodel_drop
	exertion = clampf(exertion + 0.22, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	_process_gamepad_look(delta)
	_process_shell_timers(delta)
	var on_floor := is_on_floor()

	if _fire_timer > 0.0:
		_fire_timer = maxf(_fire_timer - delta, 0.0)
	if _fire_anim_timer > 0.0:
		_fire_anim_timer = maxf(_fire_anim_timer - delta, 0.0)

	var climb_decay_w: float = 1.0 - exp(-recoil_climb_decay * delta)
	_recoil_climb_pitch = lerpf(_recoil_climb_pitch, 0.0, climb_decay_w)
	_recoil_climb_yaw = lerpf(_recoil_climb_yaw, 0.0, climb_decay_w)

	if reloading:
		_reload_timer -= delta
		if _reload_timer <= 0.0:
			_finish_reload()

	var joy_fire_pressed := false
	if gamepad_enabled and not Input.get_connected_joypads().is_empty():
		var dev := _active_joypad_device()
		joy_fire_pressed = Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_RIGHT) > 0.55

	if (fire_auto and (Input.is_action_pressed("fire") or joy_fire_pressed)) and _can_shoot():
		_perform_fire()
	elif not fire_auto and joy_fire_pressed and _can_shoot():
		_perform_fire()

	if on_floor:
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if gamepad_enabled and not Input.get_connected_joypads().is_empty():
		var dev := _active_joypad_device()
		var lx := Input.get_joy_axis(dev, JOY_AXIS_LEFT_X)
		var ly := Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y)
		var l_vec := Vector2(lx, ly)
		if l_vec.length() > gamepad_deadzone:
			var l_scaled := l_vec.normalized() * clampf((l_vec.length() - gamepad_deadzone) / (1.0 - gamepad_deadzone), 0.0, 1.0)
			if l_scaled.length() > input_dir.length():
				input_dir = l_scaled

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var horiz_vel := Vector2(velocity.x, velocity.z)

	var crouch_pressed_now := Input.is_action_just_pressed("crouch")
	var crouch_held_now := Input.is_action_pressed("crouch")
	var can_start_slide: bool = (
		slide_enabled
		and crouch_pressed_now
		and on_floor
		and not sliding
		and sprinting
		and horiz_vel.length() >= slide_min_speed
	)

	if can_start_slide:
		sliding = true
		reloading = false
		_reload_timer = 0.0
		crouching = true
		slide_timer = slide_duration
		slide_dir = direction if direction.length_squared() > 0.001 else (-global_transform.basis.z).normalized()
		var target_slide_vel: Vector3 = slide_dir * slide_walk_speed
		velocity.x = target_slide_vel.x
		velocity.z = target_slide_vel.z
		land_vel -= 0.35
	elif crouch_toggle:
		if crouch_pressed_now:
			if sliding:
				_finish_slide(true)
			elif crouching:
				if _can_stand():
					crouching = false
			else:
				crouching = true
		elif crouching and not sliding and not _can_stand():
			crouching = true
	else:
		if crouch_held_now:
			crouching = true
		elif crouching and not sliding and _can_stand():
			crouching = false

	if sliding:
		slide_timer -= delta
		if slide_timer <= 0.0:
			_finish_slide(false)

	if not on_floor:
		if sliding:
			_finish_slide(false)
		velocity.y -= gravity * delta

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0 and not crouching:
		if sliding:
			_finish_slide(false)
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		_trigger_jump_feedback()
	elif jump_buffer_timer > 0.0 and coyote_timer > 0.0 and crouching and _can_stand():
		if sliding:
			_finish_slide(false)
		crouching = false
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		_trigger_jump_feedback()

	if _sprint_exhausted_lock and stamina_ratio >= sprint_min_resume_ratio:
		_sprint_exhausted_lock = false

	var joy_aim := false
	if gamepad_enabled and not Input.get_connected_joypads().is_empty():
		var dev := _active_joypad_device()
		joy_aim = Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT) > 0.5

	var using_joy_now := gamepad_enabled and not Input.get_connected_joypads().is_empty()
	aiming = (
		aim_enabled
		and not sliding
		and not reloading
		and (Input.is_action_pressed("aim") or joy_aim)
		and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or using_joy_now)
	)

	var wants_sprint: bool = (
		not sliding
		and not aiming
		and not reloading
		and Input.is_action_pressed("sprint")
		and input_dir.y < 0.0
		and not crouching
		and not _sprint_exhausted_lock
		and stamina_ratio > 0.0
	)
	sprinting = wants_sprint

	if sprinting:
		var drain_rate: float = 1.0 / maxf(sprint_max_duration, 0.1)
		stamina_ratio = maxf(stamina_ratio - drain_rate * delta, 0.0)
		_stamina_regen_timer = stamina_recovery_delay
		if stamina_ratio <= 0.0001:
			stamina_ratio = 0.0
			sprinting = false
			_sprint_exhausted_lock = true
			exertion = 1.0
	else:
		if _stamina_regen_timer > 0.0:
			_stamina_regen_timer = maxf(_stamina_regen_timer - delta, 0.0)
		else:
			stamina_ratio = minf(stamina_ratio + stamina_recovery_rate * delta, 1.0)

	var target_fatigue: float = clampf(pow(1.0 - stamina_ratio, 1.35), 0.0, 1.0)
	if target_fatigue > fatigue_level:
		fatigue_level = lerpf(fatigue_level, target_fatigue, 1.0 - exp(-5.5 * delta))
	else:
		fatigue_level = maxf(fatigue_level - fatigue_recovery_rate * delta, target_fatigue)

	if sliding:
		var slide_w: float = 1.0 - exp(-slide_friction * delta)
		var target_horiz: Vector3 = slide_dir * slide_walk_speed
		velocity.x = lerp(velocity.x, target_horiz.x, slide_w)
		velocity.z = lerp(velocity.z, target_horiz.z, slide_w)
		if Vector2(velocity.x, velocity.z).length() < 0.8:
			_finish_slide(false)
	else:
		var speed := walk_speed
		if crouching:
			speed = crouch_speed
		elif sprinting:
			speed = sprint_speed
		elif aiming:
			speed = walk_speed * 0.72
		elif _sprint_exhausted_lock:
			speed = walk_speed * 0.88

		var accel := acceleration if on_floor else air_acceleration
		var w := 1.0 - exp(-accel * delta)
		velocity.x = lerp(velocity.x, direction.x * speed, w)
		velocity.z = lerp(velocity.z, direction.z * speed, w)

	var prev_vel_y := velocity.y
	move_and_slide()

	if is_on_floor() and not was_on_floor and prev_vel_y < -1.5:
		var impact_speed: float = minf(absf(prev_vel_y), 14.0)
		land_vel += prev_vel_y * landing_strength
		_jump_vm_dip = maxf(_jump_vm_dip, impact_speed * 0.005)
		exertion = clampf(exertion + impact_speed * 0.018, 0.0, 1.0)
		_rumble(clampf(impact_speed * 0.03, 0.0, 0.45), clampf(impact_speed * 0.05, 0.0, 0.7), 0.09)
	was_on_floor = is_on_floor()

	var lean_input: float = 0.0
	if Input.is_action_pressed("lean_left"):
		lean_input -= 1.0
	if Input.is_action_pressed("lean_right"):
		lean_input += 1.0

	var stiffness: float = lean_speed * lean_speed * 2.2
	var damping: float = lean_speed * (2.6 - clampf(lean_overshoot, 0.0, 0.8))
	var lean_accel: float = (lean_input - lean_factor) * stiffness - lean_vel * damping
	lean_vel += lean_accel * delta
	lean_factor = clampf(lean_factor + lean_vel * delta, -1.25, 1.25)

	var safe_lean: float = _compute_safe_lean_scale(lean_factor)
	var wall_blocked: bool = absf(lean_factor) > 0.2 and absf(safe_lean) < absf(lean_factor) - 0.08
	if wall_blocked and not _prev_wall_blocked:
		var hit_sign: float = signf(lean_factor * _lean_sign())
		_lean_bump_vel -= hit_sign * lean_wall_bump_strength
		lean_vel *= 0.35
		exertion = clampf(exertion + 0.08, 0.0, 1.0)
		_rumble(0.15, 0.35, 0.06)
	_prev_wall_blocked = wall_blocked

	_effective_lean = lerpf(_effective_lean, safe_lean, 1.0 - exp(-18.0 * delta))

	var bump_accel: float = -180.0 * _lean_bump - 14.0 * _lean_bump_vel
	_lean_bump_vel += bump_accel * delta
	_lean_bump = clampf(_lean_bump + _lean_bump_vel * delta, -0.06, 0.06)


func _compute_viewmodel_wall_proximity() -> float:
	if camera == null or viewmodel_root == null or viewmodel_wall_check_dist <= 0.05:
		return 0.0
	var space := get_world_3d().direct_space_state
	var fwd: Vector3 = (-camera.global_transform.basis.z).normalized()
	var right: Vector3 = camera.global_transform.basis.x.normalized()
	var cam_pos: Vector3 = camera.global_position
	var vm_pos: Vector3 = viewmodel_root.global_position

	var origins: Array[Vector3] = [
		vm_pos,
		vm_pos + right * 0.14,
		cam_pos.lerp(vm_pos, 0.75)
	]
	var max_prox: float = 0.0
	for orig in origins:
		var query := PhysicsRayQueryParameters3D.create(orig, orig + fwd * viewmodel_wall_check_dist, collision_mask, [get_rid()])
		var hit: Dictionary = space.intersect_ray(query)
		if not hit.is_empty():
			var hit_pos: Vector3 = hit["position"] as Vector3
			var dist: float = orig.distance_to(hit_pos)
			var p: float = clampf(1.0 - (dist / viewmodel_wall_check_dist), 0.0, 1.0)
			if p > max_prox:
				max_prox = p

	return pow(max_prox, 0.85)


func _update_viewmodel(delta: float, moving: bool, speed_h: float, mult: float) -> void:
	if viewmodel_root == null:
		return

	viewmodel_root.visible = true

	var aim_target: float = 1.0 if aiming else 0.0
	_aim_blend = lerpf(_aim_blend, aim_target, 1.0 - exp(-aim_speed * delta))

	var reload_target: float = 1.0 if reloading else 0.0
	_reload_blend = lerpf(_reload_blend, reload_target, 1.0 - exp(-14.0 * delta))

	var sprint_target: float = 1.0 if (sprinting and moving and is_on_floor() and not reloading and not aiming) else 0.0
	_sprint_blend = lerpf(_sprint_blend, sprint_target, 1.0 - exp(-sprint_pose_speed * delta))

	var target_wall_prox: float = _compute_viewmodel_wall_proximity()
	var wall_speed: float = 75.0 if target_wall_prox > _vm_wall_prox else 26.0
	_vm_wall_prox = lerpf(_vm_wall_prox, target_wall_prox, 1.0 - exp(-wall_speed * delta))
	_jump_vm_dip = lerpf(_jump_vm_dip, 0.0, 1.0 - exp(-10.0 * delta))

	var recoil_w: float = 1.0 - exp(-recoil_return_speed * delta)
	_recoil_pos = _recoil_pos.lerp(Vector3.ZERO, recoil_w)
	_recoil_rot = _recoil_rot.lerp(Vector3.ZERO, recoil_w)
	_recoil_cam_pitch = lerpf(_recoil_cam_pitch, 0.0, recoil_w)
	_recoil_cam_yaw = lerpf(_recoil_cam_yaw, 0.0, recoil_w)

	if _fire_anim_timer <= 0.0 and not reloading:
		if sprinting and moving and is_on_floor():
			_vm_bob_phase += delta * 10.5
			_play_viewmodel_anim(idle_anim_name, 1.0)
		elif moving and speed_h > 0.25 and is_on_floor():
			var freq_mult: float = 0.75 if crouching else 1.0
			_vm_bob_phase += delta * 7.2 * freq_mult
			if crouching:
				_play_viewmodel_anim(walk_anim_name, crouch_anim_speed_scale)
			else:
				_play_viewmodel_anim(walk_anim_name, walk_anim_speed_scale)
		else:
			_play_viewmodel_anim(idle_anim_name, 1.0)

	var aim_damp: float = lerpf(1.0, aim_bob_mult, _aim_blend)
	var wall_damp: float = clampf(1.0 - _vm_wall_prox * 0.85, 0.1, 1.0)
	var motion_damp: float = aim_damp * wall_damp * (1.0 - _reload_blend * 0.6)

	var bob_pos := Vector3.ZERO
	var bob_rot := Vector3.ZERO
	if moving and speed_h > 0.25 and is_on_floor():
		var state_amp: float = 1.35 if sprinting else (0.65 if crouching else 1.0)
		bob_pos = Vector3(
			cos(_vm_bob_phase * 0.5) * viewmodel_bob_x * state_amp * motion_damp,
			absf(sin(_vm_bob_phase)) * viewmodel_bob_y * state_amp * motion_damp,
			0.0
		)
		bob_rot = Vector3(
			-absf(sin(_vm_bob_phase)) * 0.012 * state_amp * motion_damp,
			cos(_vm_bob_phase * 0.5) * 0.01 * state_amp * motion_damp,
			sin(_vm_bob_phase * 0.5) * 0.012 * state_amp * motion_damp
		)

	var sprint_pos_now := Vector3(sprint_side_x, -sprint_drop_y, sprint_pullback_z) * _sprint_blend
	var sprint_rot_now := Vector3(sprint_pitch_down, 0.0, sprint_roll_tilt) * _sprint_blend

	var reload_wave: float = sin(clampf(1.0 - (_reload_timer / maxf(_reload_active_duration, 0.01)), 0.0, 1.0) * PI)
	var reload_pos_now := Vector3(0.0, -reload_drop_y * _reload_blend * (0.65 + 0.35 * reload_wave), 0.02 * _reload_blend)
	var reload_rot_now := Vector3(reload_tilt_pitch * _reload_blend, 0.0, reload_tilt_roll * _reload_blend)

	var effective_aim: float = _aim_blend * (1.0 - clampf(_vm_wall_prox * 1.4, 0.0, 1.0)) * (1.0 - _reload_blend) * (1.0 - _sprint_blend)
	var aim_pos_now: Vector3 = aim_pos_offset * effective_aim
	var aim_rot_now: Vector3 = aim_rot_offset * effective_aim
	var jump_land_y: float = (land_offset * land_viewmodel_mult - _jump_vm_dip) * wall_damp
	var air_pitch: float = clampf(-velocity.y * 0.01, -0.04, 0.03) * wall_damp if not is_on_floor() else 0.0

	var target_offset: Vector3 = bob_pos + aim_pos_now + sprint_pos_now + reload_pos_now + _recoil_pos + Vector3(
		_lean_side_offset.x * 0.3 * wall_damp,
		jump_land_y,
		0.0
	)
	var target_rot_offset: Vector3 = bob_rot + aim_rot_now + sprint_rot_now + reload_rot_now + _recoil_rot + Vector3(
		sway.y * 0.4 * motion_damp + air_pitch,
		sway.x * 0.4 * motion_damp,
		-_effective_lean * 0.05 * wall_damp
	)

	var w: float = 1.0 - exp(-viewmodel_follow_speed * delta)
	_vm_pos_offset = _vm_pos_offset.lerp(target_offset, w)
	_vm_rot_offset = _vm_rot_offset.lerp(target_rot_offset, w)

	var pull_z: float = _vm_wall_prox * viewmodel_wall_pullback_z
	var drop_y: float = _vm_wall_prox * viewmodel_wall_drop_y

	viewmodel_root.position = _vm_base_pos + _vm_pos_offset + Vector3(0.0, -drop_y, pull_z)
	viewmodel_root.rotation = _vm_base_rot + _vm_rot_offset + Vector3(-_vm_wall_prox * 0.35, _vm_wall_prox * 0.18, -_vm_wall_prox * 0.15)
	viewmodel_root.scale = _vm_base_scale


func _process(delta: float) -> void:
	var k := 1.0 - exp(-crouch_transition * delta)
	var target_height: float = crouch_height if (crouching or sliding) else stand_height
	var target_eye: float = crouch_eye if (crouching or sliding) else stand_eye
	cur_height = lerp(cur_height, target_height, k)
	capsule.height = cur_height
	col.position.y = cur_height * 0.5
	head.position.y = lerp(head.position.y, target_eye, k)

	_slide_blend = lerpf(_slide_blend, 1.0 if sliding else 0.0, 1.0 - exp(-14.0 * delta))

	var spring_accel := -spring_stiffness * land_offset - spring_damping * land_vel
	land_vel += spring_accel * delta
	land_offset = clamp(land_offset + land_vel * delta, -0.25, 0.1)

	sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-sway_return * delta))

	if _muzzle_flash_timer > 0.0:
		_muzzle_flash_timer -= delta
		if _muzzle_flash_timer <= 0.0 and muzzle_light != null:
			muzzle_light.visible = false

	if _cam_shake_strength > 0.0001:
		_cam_shake_strength = maxf(_cam_shake_strength - fire_shake_decay * delta * 0.08, 0.0)
		var s_sq: float = _cam_shake_strength * _cam_shake_strength
		var raw_shake_pos := Vector3(
			randf_range(-1.0, 1.0) * fire_shake_pos * s_sq,
			randf_range(-1.0, 1.0) * fire_shake_pos * s_sq,
			randf_range(-0.6, 0.6) * fire_shake_pos * s_sq
		)
		var raw_shake_rot := Vector3(
			randf_range(-1.0, 1.0) * fire_shake_rot * s_sq,
			randf_range(-1.0, 1.0) * fire_shake_rot * s_sq,
			randf_range(-1.0, 1.0) * fire_shake_rot * 1.2 * s_sq
		)
		var shake_w: float = 1.0 - exp(-42.0 * delta)
		_cam_shake_pos = _cam_shake_pos.lerp(raw_shake_pos, shake_w)
		_cam_shake_rot = _cam_shake_rot.lerp(raw_shake_rot, shake_w)
	else:
		var shake_w: float = 1.0 - exp(-28.0 * delta)
		_cam_shake_pos = _cam_shake_pos.lerp(Vector3.ZERO, shake_w)
		_cam_shake_rot = _cam_shake_rot.lerp(Vector3.ZERO, shake_w)

	_fire_fov_offset = lerpf(_fire_fov_offset, 0.0, 1.0 - exp(-22.0 * delta))
	if _fire_blur > 0.0001:
		_fire_blur = maxf(_fire_blur - fire_blur_decay * delta * 0.25, 0.0)

	var speed_h := Vector2(velocity.x, velocity.z).length()
	var moving := is_on_floor() and speed_h > 0.2 and not sliding
	var mult := 1.0
	if sprinting:
		mult = sprint_bob_mult
	elif crouching:
		mult = crouch_bob_mult
	mult *= lerpf(1.0, aim_bob_mult, _aim_blend)

	move_factor = lerp(move_factor, 1.0 if moving else 0.0, 1.0 - exp(-8.0 * delta))
	var idle_factor := (1.0 - move_factor) * (1.0 - _slide_blend)

	if sliding:
		exertion = clampf(exertion + delta * 0.25, 0.0, 1.0)
	elif sprinting and moving:
		exertion = clampf(exertion + delta * 0.5, 0.0, 1.0)
	elif moving:
		exertion = clampf(exertion + delta * 0.06 - exertion_recovery_rate * delta * 0.45, 0.0, 1.0)
	else:
		exertion = clampf(exertion - exertion_recovery_rate * delta, 0.0, 1.0)

	var combined_exertion: float = maxf(exertion, fatigue_level)

	var active_bob_freq: float = bob_freq * (sprint_bob_freq_mult if sprinting else 1.0)
	if moving:
		bob_time += delta * speed_h * active_bob_freq
	_process_camera_bob_steps(delta, moving, speed_h, active_bob_freq, sprinting)

	var active_breath_freq := breath_freq * (1.0 + combined_exertion * exhausted_breath_freq_mult)
	breath_phase += delta * active_breath_freq

	var a := bob_vertical * mult * move_factor
	var step_bob := Vector3(
		cos(bob_time) * bob_side * mult * move_factor,
		-abs(sin(bob_time)) * a + a * 0.5,
		0.0
	)

	var breath_wave := sin(breath_phase)
	var chest_wave := breath_wave + 0.38 * sin(breath_phase * 2.0 - 0.4)
	breath_pulse = clampf(0.5 + 0.5 * breath_wave, 0.0, 1.0)

	var breath_presence: float = clampf(idle_factor + fatigue_level * 0.75, 0.0, 1.0) * (1.0 - _slide_blend)
	var breath_amp_mult: float = 1.0 + combined_exertion * exhausted_breath_amp_mult

	var idle_breath := Vector3(
		cos(breath_phase * 0.5) * breath_side * breath_amp_mult,
		chest_wave * breath_vertical * breath_amp_mult,
		0.0
	) * breath_presence

	var abs_lean: float = absf(_effective_lean)
	var target_lean_pos := Vector3(
		_effective_lean * lean_side_offset + _lean_bump * 0.45,
		-abs_lean * lean_drop_offset - absf(_lean_bump) * 0.15,
		0.0
	)
	_lean_side_offset = _lean_side_offset.lerp(target_lean_pos, 1.0 - exp(-14.0 * delta))

	var first_person_pos: Vector3 = cam_base_pos + step_bob + idle_breath + _lean_side_offset + Vector3(0.0, land_offset, 0.0) + _cam_shake_pos
	camera.position = first_person_pos

	var air_pitch := 0.0
	if not is_on_floor():
		air_pitch = clamp(velocity.y * 0.015, -0.09, 0.05)
	var lean := -0.036 if sprinting else (-0.018 * fatigue_level)
	var slide_extra_pitch: float = slide_pitch * _slide_blend
	var bump_pitch: float = -absf(_lean_bump) * 0.45
	extra_pitch = lerp(extra_pitch, air_pitch + lean + slide_extra_pitch + bump_pitch, 1.0 - exp(-6.0 * delta))

	var pitch_breath_mult: float = 1.0 + combined_exertion * exhausted_pitch_mult
	var roll_breath_mult: float = 1.0 + combined_exertion * exhausted_roll_mult
	var idle_pitch := (sin(breath_phase - PI * 0.35) + 0.25 * sin(breath_phase * 2.0)) * breath_pitch * pitch_breath_mult * breath_presence
	var idle_roll := cos(breath_phase * 0.5) * breath_roll * roll_breath_mult * breath_presence

	var fp_rot_y: float = sway.x + _recoil_cam_yaw + _cam_shake_rot.y
	var fp_rot_x: float = sway.y + extra_pitch + land_offset * 1.5 \
		+ sin(bob_time * 2.0) * bob_pitch * mult * move_factor + idle_pitch + _recoil_cam_pitch + _cam_shake_rot.x

	var local_vel := global_transform.basis.inverse() * velocity
	var peek_roll: float = -_effective_lean * lean_angle - _lean_bump * 1.4
	var slide_extra_roll: float = slide_roll * _slide_blend
	var fp_target_roll := -local_vel.x * roll_amount - sway.x * 0.5 \
		+ cos(bob_time) * bob_roll * mult * move_factor + idle_roll + peek_roll + slide_extra_roll + _cam_shake_rot.z
	var fp_rot_z: float = lerp(camera.rotation.z, fp_target_roll, 1.0 - exp(-8.0 * delta))

	camera.rotation.y = fp_rot_y
	camera.rotation.x = fp_rot_x
	camera.rotation.z = fp_rot_z

	var fatigue_fov_pulse: float = -1.6 * fatigue_level * breath_pulse
	var hip_fov := base_fov + (sprint_fov_boost if sprinting else 0.0) + fatigue_fov_pulse
	var target_fov := lerpf(hip_fov, aim_fov, _aim_blend) - _fire_fov_offset
	camera.fov = lerp(camera.fov, target_fov, 1.0 - exp(-10.0 * delta))

	_update_viewmodel(delta, moving, speed_h, mult)

	if bodycam_material != null:
		var speed_norm := clampf(speed_h / maxf(sprint_speed, 0.1), 0.0, 1.0)
		var sway_norm := clampf(sway.length() / maxf(sway_max, 0.001), 0.0, 1.0)
		var air_bonus := 0.35 if not is_on_floor() else 0.0
		var bump_bonus: float = clampf(absf(_lean_bump) * 5.0, 0.0, 0.3)
		var fatigue_bonus: float = fatigue_level * 0.28
		var target_motion := clampf(
			maxf(speed_norm * 0.9, sway_norm * 1.0) + air_bonus + abs_lean * 0.25 + _slide_blend * 0.2 + bump_bonus + fatigue_bonus + _fire_blur,
			0.0,
			1.0
		)
		var smooth_spd: float = 35.0 if target_motion > _motion_intensity else motion_smooth_speed
		_motion_intensity = lerpf(_motion_intensity, target_motion, 1.0 - exp(-smooth_spd * delta))
		bodycam_material.set_shader_parameter("motion_intensity", _motion_intensity)

	if flashlight != null:
		flashlight.visible = flashlight_on
		_update_flashlight_realism(delta)
		if flashlight_on:
			var target_pos_offset: Vector3 = (
				step_bob * flashlight_bob_mult
				+ idle_breath * 0.9
				+ _lean_side_offset * 0.85
				+ Vector3(0.0, land_offset * 1.15, 0.0)
			)
			var pos_w: float = 1.0 - exp(-flashlight_follow_speed * delta)
			_flashlight_pos_offset = _flashlight_pos_offset.lerp(target_pos_offset, pos_w)
			flashlight.position = _flashlight_base_pos + _flashlight_pos_offset

			var target_rot_x: float = sway.y * (1.0 + flashlight_sway_lag) + extra_pitch * 0.85 + idle_pitch * 0.8 + absf(_lean_bump) * flashlight_bump_pitch * 12.0
			var target_rot_y: float = sway.x * (1.0 + flashlight_sway_lag) - _effective_lean * 0.08
			var rot_w: float = 1.0 - exp(-flashlight_rot_follow_speed * delta)
			_flashlight_rot_offset.x = lerpf(_flashlight_rot_offset.x, target_rot_x, rot_w)
			_flashlight_rot_offset.y = lerpf(_flashlight_rot_offset.y, target_rot_y, rot_w)

			flashlight.rotation.x = _flashlight_rot_offset.x
			flashlight.rotation.y = _flashlight_rot_offset.y
			flashlight.rotation.z = camera.rotation.z * 0.75 + _lean_bump * flashlight_bump_roll * 10.0

	_update_ammo_hud(delta)
	if not get_tree().paused and ambient_loop and ambient_autoplay and ambient_sound != null and ambient_audio_player != null:
		ambient_audio_player.volume_db = ambient_volume_db
		if not ambient_audio_player.playing:
			_ambient_elapsed = 0.0
			ambient_audio_player.play()
		_ambient_elapsed += delta
		if ambient_loop_length > 0.1 and _ambient_elapsed >= ambient_loop_length:
			_ambient_elapsed = 0.0
			ambient_audio_player.play()
