extends Node

## 全局游戏状态（自动加载）

var score: int = 0
var health: int = 100
var max_health: int = 100

# --- 战斗信息 ---
var wave_number: int = 0
var kill_count: int = 0
var bug_count: int = 0
var enemy_count: int = 0

# --- Boss 状态 ---
var boss_active: bool = false
var boss_health: int = 0
var boss_max_health: int = 0

signal score_changed(new_score: int)
signal health_changed(new_health: int)
signal game_over
signal wave_changed(new_wave: int)
signal kill_count_changed(new_count: int)
signal bug_count_changed(new_count: int)
signal enemy_count_changed(new_count: int)
signal boss_health_changed(current: int, max_hp: int)
signal boss_defeated(boss_name: String)
signal boss_spawned(boss_name: String)

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func take_damage(amount: int) -> void:
	health -= amount
	health_changed.emit(health)
	if health <= 0:
		game_over.emit()

func set_wave_number(value: int) -> void:
	wave_number = value
	wave_changed.emit(wave_number)

func set_kill_count(value: int) -> void:
	kill_count = value
	kill_count_changed.emit(kill_count)

func set_bug_count(value: int) -> void:
	bug_count = value
	bug_count_changed.emit(bug_count)

func set_enemy_count(value: int) -> void:
	enemy_count = value
	enemy_count_changed.emit(enemy_count)

## Boss 血量更新
func set_boss_health(current: int, max_hp: int) -> void:
	boss_health = current
	boss_max_health = max_hp
	boss_health_changed.emit(boss_health, boss_max_health)

## Boss 生成
func on_boss_spawned(boss_name: String, max_hp: int) -> void:
	boss_active = true
	boss_health = max_hp
	boss_max_health = max_hp
	boss_spawned.emit(boss_name)
	boss_health_changed.emit(boss_health, boss_max_health)

## Boss 击败
func on_boss_defeated(boss_name: String) -> void:
	boss_active = false
	boss_health = 0
	boss_defeated.emit(boss_name)
	boss_health_changed.emit(0, boss_max_health)

func reset() -> void:
	score = 0
	health = max_health
	wave_number = 0
	kill_count = 0
	bug_count = 0
	enemy_count = 0
	boss_active = false
	boss_health = 0
	boss_max_health = 0
	score_changed.emit(score)
	health_changed.emit(health)
	wave_changed.emit(wave_number)
	kill_count_changed.emit(kill_count)
	bug_count_changed.emit(bug_count)
	enemy_count_changed.emit(enemy_count)
	boss_health_changed.emit(0, 0)
