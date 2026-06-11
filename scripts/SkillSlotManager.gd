extends Node
## 技能槽管理器 — 管理虫后的6个技能槽和合成逻辑（Autoload）

signal skill_added(slot_index: int, skill: SkillOrb)
signal skill_removed(slot_index: int)
signal synthesis_started(slot_a: int, slot_b: int)
signal synthesis_completed(slot_a: int, slot_b: int, result: SkillOrb)

const MAX_SLOTS = 6
const SYNTHESIS_TIME = 3.0

# 技能槽（虫后周围六角形排列）
var slots: Array[SkillOrb] = [null, null, null, null, null, null]

# 合成进度
var synthesis_progress: Dictionary = {}  # { "slot_a-slot_b": float }

# 所有合成配方
var recipes: Array[SynthesisRecipe] = []

func _ready() -> void:
	_load_recipes()

func _process(delta: float) -> void:
	_check_synthesis(delta)

## 加载所有合成配方
func _load_recipes() -> void:
	var recipe_dir = "res://data/recipes/"
	var dir = DirAccess.open(recipe_dir)
	if dir == null:
		push_warning("[SkillSlotManager] 无法打开配方目录: " + recipe_dir)
		return

	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var path = recipe_dir + file_name
			if ResourceLoader.exists(path):
				var recipe = load(path) as SynthesisRecipe
				if recipe != null:
					recipes.append(recipe)
		file_name = dir.get_next()
	dir.list_dir_end()

	print("[SkillSlotManager] 加载了 ", recipes.size(), " 个合成配方")

## 添加技能到空槽位
func add_skill(skill: SkillOrb) -> bool:
	for i in range(MAX_SLOTS):
		if slots[i] == null:
			slots[i] = skill
			skill_added.emit(i, skill)
			print("[SkillSlotManager] 添加技能: ", skill.skill_name, " 到槽位 ", i)
			_check_adjacency()
			return true
	print("[SkillSlotManager] 技能槽已满！")
	return false

## 移除技能
func remove_skill(slot_index: int) -> void:
	if slot_index >= 0 and slot_index < MAX_SLOTS and slots[slot_index] != null:
		var skill_name = slots[slot_index].skill_name
		slots[slot_index] = null
		skill_removed.emit(slot_index)
		print("[SkillSlotManager] 移除技能: ", skill_name, " 从槽位 ", slot_index)

## 检查相邻技能是否可以合成
func _check_adjacency() -> void:
	# 六角形相邻关系：0-1, 1-2, 2-3, 3-4, 4-5, 5-0
	var adjacent_pairs = [[0,1], [1,2], [2,3], [3,4], [4,5], [5,0]]

	for pair in adjacent_pairs:
		var slot_a = pair[0]
		var slot_b = pair[1]

		if slots[slot_a] != null and slots[slot_b] != null:
			var recipe = _find_recipe(slots[slot_a], slots[slot_b])
			if recipe != null:
				var key = str(slot_a) + "-" + str(slot_b)
				if key not in synthesis_progress:
					synthesis_progress[key] = 0.0
					synthesis_started.emit(slot_a, slot_b)
					print("[SkillSlotManager] 开始合成: ", slots[slot_a].skill_name, " + ", slots[slot_b].skill_name)

## 查找合成配方（用名称比较，避免资源引用不匹配）
func _find_recipe(skill_a: SkillOrb, skill_b: SkillOrb) -> SynthesisRecipe:
	if skill_a == null or skill_b == null:
		return null
	for recipe in recipes:
		if recipe.skill_a == null or recipe.skill_b == null:
			continue
		var name_a_a = recipe.skill_a.skill_name
		var name_a_b = recipe.skill_b.skill_name
		if (name_a_a == skill_a.skill_name and name_a_b == skill_b.skill_name) or \
		   (name_a_a == skill_b.skill_name and name_a_b == skill_a.skill_name):
			return recipe
	return null

## 更新合成进度
func _check_synthesis(delta: float) -> void:
	var completed_keys = []

	for key in synthesis_progress:
		synthesis_progress[key] += delta

		if synthesis_progress[key] >= SYNTHESIS_TIME:
			completed_keys.append(key)

	for key in completed_keys:
		var parts = key.split("-")
		var slot_a = int(parts[0])
		var slot_b = int(parts[1])
		_complete_synthesis(slot_a, slot_b)
		synthesis_progress.erase(key)

## 完成合成
func _complete_synthesis(slot_a: int, slot_b: int) -> void:
	# 防护：槽位可能已被其他合成清空
	if slots[slot_a] == null or slots[slot_b] == null:
		return
	var recipe = _find_recipe(slots[slot_a], slots[slot_b])
	if recipe != null:
		var result = recipe.result
		print("[SkillSlotManager] 合成完成: ", result.skill_name)

		# 先清空槽位（不触发 remove_skill 避免索引错乱）
		slots[slot_a] = null
		slots[slot_b] = null

		# 添加合成结果到第一个空槽
		add_skill(result)

		synthesis_completed.emit(slot_a, slot_b, result)

## 获取当前所有技能
func get_skills() -> Array[SkillOrb]:
	var skills: Array[SkillOrb] = []
	for skill in slots:
		if skill != null:
			skills.append(skill)
	return skills
