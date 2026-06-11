extends Node2D
## 主场景 — 管理敌人生成（参考咒语旅团平衡）

@export var enemy_scene: PackedScene = preload("res://scenes/Enemy.tscn")
@export var boss_scene: PackedScene = preload("res://scenes/Boss.tscn")
@export var spawn_distance: float = 400.0

var wave_num: int = 0
var enemy_count: int = 0
var max_enemies: int = 30

# 敌人类型概率表（波次越高，高级敌人越多）
# [NORMAL, RANGED, TANK, FAST]
var base_weights: Array[float] = [100.0, 0.0, 0.0, 0.0]
var wave_bonus: Array[float] = [0.0, 3.0, 2.0, 4.0]  # 每波增加的权重

func _ready() -> void:
	print("[主场景] 初始化开始")

	# 连接Timer信号
	$SpawnTimer.timeout.connect(_on_SpawnTimer_timeout)
	$SpawnTimer.start()
	print("[主场景] 敌人生成器启动，间隔: ", $SpawnTimer.wait_time, "秒")

	# 启动背景音乐
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_bgm("bgm_main")

func _on_SpawnTimer_timeout() -> void:
	wave_num += 1
	Game.set_wave_number(wave_num)
	# 波次开始音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("wave_start")

	# 每10波生成 Boss
	if wave_num % 10 == 0:
		_spawn_boss()
		return

	# 控制敌人数量
	var count := mini(3 + wave_num, 10)

	# 如果当前敌人太多，不生成
	if enemy_count >= max_enemies:
		print("[主场景] 敌人已达上限: ", enemy_count, "/", max_enemies)
		return

	for i in range(count):
		_spawn_enemy()

	print("[主场景] 第 ", wave_num, " 波，生成敌人: ", count, " 总敌人: ", enemy_count)

	# 随着波次增加，生成间隔略微缩短
	if $SpawnTimer.wait_time > 2.0:
		$SpawnTimer.wait_time -= 0.05

func _spawn_enemy() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	# 在虫后周围随机位置生成
	var angle := randf() * TAU
	var offset := Vector2(cos(angle), sin(angle)) * spawn_distance
	var spawn_pos: Vector2 = Vector2(player.global_position.x + offset.x, player.global_position.y + offset.y)

	var enemy = enemy_scene.instantiate()
	enemy.global_position = spawn_pos
	enemy.enemy_type = _get_random_enemy_type()
	add_child(enemy)

	# 增加敌人计数
	enemy_count += 1
	Game.set_enemy_count(enemy_count)

	# 连接敌人死亡信号
	enemy.tree_exited.connect(_on_enemy_died)

## 根据波次随机选择敌人类型
func _get_random_enemy_type() -> int:
	# 计算当前波次的权重
	var weights: Array[float] = []
	for i in range(base_weights.size()):
		weights.append(base_weights[i] + wave_bonus[i] * wave_num)

	# 计算总权重
	var total: float = 0.0
	for w in weights:
		total += w

	# 随机选择
	var roll := randf() * total
	var cumulative: float = 0.0
	for i in range(weights.size()):
		cumulative += weights[i]
		if roll < cumulative:
			return i

	return 0  # 默认 NORMAL

func _on_enemy_died() -> void:
	enemy_count -= 1
	if enemy_count < 0:
		enemy_count = 0
	Game.set_enemy_count(enemy_count)

## 生成 Boss
func _spawn_boss() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	print("[主场景] 第 ", wave_num, " 波 — Boss 来袭！")

	# 在玩家较远处生成 Boss
	var angle := randf() * TAU
	var offset := Vector2(cos(angle), sin(angle)) * 500.0
	var spawn_pos: Vector2 = Vector2(player.global_position.x + offset.x, player.global_position.y + offset.y)

	var boss = boss_scene.instantiate()
	boss.global_position = spawn_pos
	boss.wave_num = wave_num
	add_child(boss)

	# Boss 波特殊音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("wave_start", 5.0, 0.3)

	# 连接 Boss 死亡信号
	boss.tree_exited.connect(_on_boss_died)

func _on_boss_died() -> void:
	print("[主场景] Boss 已被击败！")
	# Boss 击败后不减少 enemy_count（Boss 不计入普通敌人）
