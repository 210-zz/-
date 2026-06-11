extends Node
## 虫群管理器 — 统一管理所有虫子的生成、查询、生命周期（Autoload）

signal bug_spawned(bug: Node2D)
signal bug_died(bug: Node2D)

@export var max_bugs: int = 50  # 提高最大虫子数

var bug_scene: PackedScene = preload("res://scenes/BugFollower.tscn")
var bugs: Array[Node2D] = []

# --- 虫子类型池 ---
var all_bug_data: Array[BugData] = []      # 所有虫子数据
var unlocked_bugs: Array[BugData] = []     # 已解锁的虫子数据
var guard_unlocked: bool = false           # 守卫虫是否已解锁

func _ready() -> void:
	# 加载所有虫子数据
	_load_bug_data()

func _load_bug_data() -> void:
	var bug_paths: Array[String] = [
		"res://data/bugs/worker.tres",
		"res://data/bugs/soldier.tres",
		"res://data/bugs/spitter.tres",
		"res://data/bugs/bomber.tres",
		"res://data/bugs/healer.tres",
		"res://data/bugs/stinger.tres",
		"res://data/bugs/webber.tres",
	]
	for path in bug_paths:
		var data = load(path) as BugData
		if data:
			all_bug_data.append(data)
			unlocked_bugs.append(data)

	print("[SwarmManager] 加载 ", all_bug_data.size(), " 种虫子数据")

## 解锁守卫虫（Boss 击败后调用）
func unlock_guard_bug() -> void:
	if guard_unlocked:
		return
	guard_unlocked = true
	var guard_data = load("res://data/bugs/guard.tres") as BugData
	if guard_data:
		all_bug_data.append(guard_data)
		unlocked_bugs.append(guard_data)
		print("[SwarmManager] 解锁新虫子：守卫！当前共 ", unlocked_bugs.size(), " 种")

func spawn_bug(at_position: Vector2) -> Node2D:
	if bugs.size() >= max_bugs:
		print("[SwarmManager] 已达上限: ", max_bugs, " 只")
		return null
	var bug = bug_scene.instantiate()
	bug.global_position = at_position
	# 从已解锁的虫子中随机选择一种
	if unlocked_bugs.size() > 0:
		bug.data = unlocked_bugs[randi() % unlocked_bugs.size()]
	get_tree().current_scene.add_child(bug)
	bugs.append(bug)
	bug_spawned.emit(bug)
	Game.set_bug_count(bugs.size())
	print("[SwarmManager] 生成虫子 #", bugs.size(), " 类型:", bug.data.bug_name if bug.data else "未知", " 位置: ", at_position)
	return bug

func spawn_initial_bugs(center: Vector2, count: int = 5) -> void:  # 增加默认数量
	print("[SwarmManager] 开始生成初始虫群 x", count)
	for i in range(count):
		var offset := Vector2(randf_range(-80, 80), randf_range(-80, 80))  # 增大分散范围
		spawn_bug(center + offset)
	print("[SwarmManager] 初始虫群完毕，共 ", bugs.size(), " 只")

func remove_bug(bug: Node2D) -> void:
	if bug in bugs:
		bugs.erase(bug)
		bug_died.emit(bug)
		bug.queue_free()
		Game.set_bug_count(bugs.size())
		print("[SwarmManager] 移除虫子，剩余: ", bugs.size())

func get_bug_count() -> int:
	return bugs.size()

func get_all_bugs() -> Array[Node2D]:
	return bugs
