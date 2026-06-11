extends Node
## 音频管理器 — 全局音效和背景音乐（自动加载）
## 使用程序化生成音效，无需外部音频文件
## 后期可替换为真实 .ogg 文件

# 音频总线名称
const BUS_MASTER := "Master"
const BUS_SFX := "SFX"
const BUS_MUSIC := "Music"

# 音效池大小
const SFX_POOL_SIZE := 16

# SFX 播放器池
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_index: int = 0

# BGM 播放器
var _bgm_player: AudioStreamPlayer

# 音量设置（0.0 ~ 1.0）
var master_volume: float = 1.0
var sfx_volume: float = 0.8
var music_volume: float = 0.5

# 音效缓存（程序化生成的 AudioStreamWAV）
var _sound_cache: Dictionary = {}

func _ready() -> void:
	_setup_audio_buses()
	_create_sfx_pool()
	_create_bgm_player()
	_generate_all_sounds()
	print("[音频管理器] 初始化完成")

# ========== 初始化 ==========

func _setup_audio_buses() -> void:
	# Godot 默认有 Master 总线，添加 SFX 和 Music 子总线
	if AudioServer.get_bus_index("SFX") == -1:
		var sfx_idx = AudioServer.bus_count
		AudioServer.add_bus(sfx_idx)
		AudioServer.set_bus_name(sfx_idx, "SFX")
		AudioServer.set_bus_send(sfx_idx, "Master")
	if AudioServer.get_bus_index("Music") == -1:
		var music_idx = AudioServer.bus_count
		AudioServer.add_bus(music_idx)
		AudioServer.set_bus_name(music_idx, "Music")
		AudioServer.set_bus_send(music_idx, "Master")
	print("[音频] 总线已配置: Master, SFX, Music")

func _create_sfx_pool() -> void:
	for i in range(SFX_POOL_SIZE):
		var player = AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_pool.append(player)
	print("[音频] SFX 池创建: ", SFX_POOL_SIZE, " 个播放器")

func _create_bgm_player() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Music"
	add_child(_bgm_player)

# ========== 程序化音效生成 ==========

func _generate_all_sounds() -> void:
	# 战斗音效
	_sound_cache["ram_charge"] = _gen_sweep(200, 800, 0.15, 0.4)
	_sound_cache["ram_hit"] = _gen_impact(150, 0.2, 0.6)
	_sound_cache["enemy_hit"] = _gen_impact(200, 0.1, 0.3)
	_sound_cache["enemy_die"] = _gen_impact(100, 0.25, 0.5)
	_sound_cache["player_hit"] = _gen_impact(80, 0.3, 0.7)

	# 技能音效
	_sound_cache["skill_fire"] = _gen_noise_burst(0.15, 800, 1200, 0.5)
	_sound_cache["skill_ice"] = _gen_sweep(1200, 600, 0.2, 0.4)
	_sound_cache["skill_lightning"] = _gen_impact(400, 0.08, 0.8)
	_sound_cache["skill_poison"] = _gen_noise_burst(0.3, 100, 300, 0.3)
	_sound_cache["skill_heal"] = _gen_sweep(400, 800, 0.3, 0.3)
	_sound_cache["skill_shield"] = _gen_sweep(300, 600, 0.2, 0.35)
	_sound_cache["skill_speed"] = _gen_sweep(300, 1000, 0.2, 0.3)
	_sound_cache["skill_thorns"] = _gen_noise_burst(0.15, 200, 500, 0.35)

	# 合成技能音效
	_sound_cache["skill_combo"] = _gen_sweep(200, 1200, 0.3, 0.6)

	# 系统音效
	_sound_cache["level_up"] = _gen_sweep(400, 1200, 0.4, 0.5)
	_sound_cache["skill_select"] = _gen_sweep(600, 900, 0.15, 0.3)
	_sound_cache["experience_pickup"] = _gen_sweep(800, 1200, 0.1, 0.2)
	_sound_cache["wave_start"] = _gen_sweep(150, 400, 0.5, 0.4)
	_sound_cache["game_over"] = _gen_sweep(400, 100, 0.8, 0.6)

	# BGM（循环音序）
	_sound_cache["bgm_main"] = _gen_bgm_loop()

	print("[音频] 已生成 ", _sound_cache.size(), " 个程序化音效")

## 生成扫频音（频率从低到高或从高到低）
func _gen_sweep(freq_start: float, freq_end: float, duration: float, volume: float) -> AudioStreamWAV:
	var sample_rate := 11025
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)  # 16-bit mono

	for i in range(num_samples):
		var t := float(i) / float(sample_rate)
		var progress := float(i) / float(num_samples)
		var freq := freq_start + (freq_end - freq_start) * progress
		var envelope := 1.0 - progress  # 线性衰减
		envelope = envelope * envelope  # 二次衰减更自然
		var sample := sin(TAU * freq * t) * envelope * volume
		var sample_int := int(clamp(sample * 32767, -32767, 32767))
		data[i * 2] = sample_int & 0xFF
		data[i * 2 + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

## 生成冲击音（低频共振 + 快速衰减）
func _gen_impact(freq: float, duration: float, volume: float) -> AudioStreamWAV:
	var sample_rate := 11025
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)

	for i in range(num_samples):
		var t := float(i) / float(sample_rate)
		var progress := float(i) / float(num_samples)
		# 指数衰减
		var envelope := exp(-8.0 * progress)
		# 低频 + 高频噪声
		var tone := sin(TAU * freq * t) * 0.7
		var noise := (randf() * 2.0 - 1.0) * 0.3 * (1.0 - progress)
		var sample := (tone + noise) * envelope * volume
		var sample_int := int(clamp(sample * 32767, -32767, 32767))
		data[i * 2] = sample_int & 0xFF
		data[i * 2 + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

## 生成噪声爆发（白噪声 + 带通）
func _gen_noise_burst(duration: float, freq_low: float, freq_high: float, volume: float) -> AudioStreamWAV:
	var sample_rate := 11025
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)
	var center_freq := (freq_low + freq_high) / 2.0

	for i in range(num_samples):
		var progress := float(i) / float(num_samples)
		var envelope := 1.0 - progress
		# 简单的带通噪声
		var t := float(i) / float(sample_rate)
		var noise := sin(TAU * center_freq * t + randf() * 0.5) * randf()
		var sample := noise * envelope * volume
		var sample_int := int(clamp(sample * 32767, -32767, 32767))
		data[i * 2] = sample_int & 0xFF
		data[i * 2 + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

## 生成 BGM 循环（简单音序循环）
func _gen_bgm_loop() -> AudioStreamWAV:
	var sample_rate := 11025
	var bpm := 120
	var beats := 16
	var samples_per_beat := int(sample_rate * 60.0 / bpm)
	var total_samples := samples_per_beat * beats
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	# 音符序列（频率）
	var notes := [
		110.0, 110.0, 146.83, 146.83,  # Am
		130.81, 130.81, 164.81, 164.81,  # C
		146.83, 146.83, 196.0, 196.0,    # D
		130.81, 130.81, 110.0, 110.0,    # C -> Am
	]

	for beat in range(beats):
		var freq: float = notes[beat]
		var start_sample := beat * samples_per_beat
		for j in range(samples_per_beat):
			var idx := start_sample + j
			if idx >= total_samples:
				break
			var t := float(j) / float(sample_rate)
			var beat_progress := float(j) / float(samples_per_beat)
			# 轻微的包络
			var envelope := 0.5 + 0.5 * sin(beat_progress * PI)
			var sample := sin(TAU * freq * t) * 0.15 * envelope
			# 添加一点高次谐波
			sample += sin(TAU * freq * 2.0 * t) * 0.05 * envelope
			var sample_int := int(clamp(sample * 32767, -32767, 32767))
			data[idx * 2] = sample_int & 0xFF
			data[idx * 2 + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

# ========== 公共播放接口 ==========

## 播放音效（从池中获取一个播放器）
func play_sfx(sound_id: String, volume_db_offset: float = 0.0, pitch: float = 1.0) -> void:
	if not _sound_cache.has(sound_id):
		push_warning("[音频] 未知音效: " + sound_id)
		return

	var player := _get_free_sfx_player()
	if player == null:
		return  # 所有播放器都在用

	player.stream = _sound_cache[sound_id]
	player.volume_db = linear_to_db(sfx_volume * master_volume) + volume_db_offset
	player.pitch_scale = pitch
	player.play()

## 播放音效（在指定位置，2D 空间化 — 目前用平面音量模拟）
func play_sfx_at(sound_id: String, world_pos: Vector2, volume_db_offset: float = 0.0, pitch: float = 1.0) -> void:
	# 简单实现：根据距离玩家的远近调整音量
	var player_node = get_tree().get_first_node_in_group("player")
	if player_node == null:
		play_sfx(sound_id, volume_db_offset, pitch)
		return

	var dist: float = player_node.global_position.distance_to(world_pos)
	var max_dist := 600.0  # 超过此距离不播放
	if dist > max_dist:
		return

	# 距离衰减
	var volume_factor := 1.0 - (dist / max_dist)
	volume_factor = clamp(volume_factor, 0.1, 1.0)
	var adjusted_db := linear_to_db(volume_factor) + volume_db_offset
	play_sfx(sound_id, adjusted_db, pitch)

## 播放背景音乐
func play_bgm(sound_id: String) -> void:
	if not _sound_cache.has(sound_id):
		push_warning("[音频] 未知 BGM: " + sound_id)
		return
	_bgm_player.stream = _sound_cache[sound_id]
	_bgm_player.volume_db = linear_to_db(music_volume * master_volume)
	_bgm_player.play()

## 停止背景音乐
func stop_bgm() -> void:
	_bgm_player.stop()

## 设置音量
func set_master_volume(vol: float) -> void:
	master_volume = clamp(vol, 0.0, 1.0)
	var bus_idx = AudioServer.get_bus_index(BUS_MASTER)
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(master_volume))

func set_sfx_volume(vol: float) -> void:
	sfx_volume = clamp(vol, 0.0, 1.0)
	var bus_idx = AudioServer.get_bus_index("SFX")
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(sfx_volume))

func set_music_volume(vol: float) -> void:
	music_volume = clamp(vol, 0.0, 1.0)
	var bus_idx = AudioServer.get_bus_index("Music")
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(music_volume))

## 替换音效（用于加载真实 .ogg 文件后替换程序化音效）
func replace_sound(sound_id: String, stream: AudioStream) -> void:
	_sound_cache[sound_id] = stream
	print("[音频] 已替换音效: ", sound_id)

## 静音/取消静音
func mute() -> void:
	set_master_volume(0.0)

func unmute() -> void:
	set_master_volume(1.0)

# ========== 内部工具 ==========

func _get_free_sfx_player() -> AudioStreamPlayer:
	# 循环查找空闲播放器
	for i in range(SFX_POOL_SIZE):
		var idx := (_sfx_pool_index + i) % SFX_POOL_SIZE
		if not _sfx_pool[idx].playing:
			_sfx_pool_index = (idx + 1) % SFX_POOL_SIZE
			return _sfx_pool[idx]
	# 所有播放器都在用，抢占最旧的
	_sfx_pool_index = (_sfx_pool_index + 1) % SFX_POOL_SIZE
	return _sfx_pool[_sfx_pool_index]
