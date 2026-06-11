extends CanvasLayer
## HUD — 显示分数、血量、经验值、等级、技能冷却、战斗信息、Boss 血条

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var health_label: Label = $VBoxContainer/HealthLabel
@onready var level_label: Label = $VBoxContainer/LevelLabel
@onready var experience_bar: ProgressBar = $VBoxContainer/ExperienceBar
@onready var skill_bar: HBoxContainer = $SkillBar

# 战斗信息标签
@onready var wave_label: Label = $CombatInfoLeft/WaveLabel
@onready var kill_label: Label = $CombatInfoLeft/KillLabel
@onready var bug_label: Label = $CombatInfoRight/BugLabel
@onready var enemy_label: Label = $CombatInfoRight/EnemyLabel

# Boss 血条（动态创建）
var boss_bar_container: Control = null
var boss_name_label: Label = null
var boss_health_bar: ProgressBar = null

# 技能槽大小
const SLOT_SIZE := Vector2(40, 40)
const SLOT_SPACING := 8.0

# 技能槽数据 { skill_name: { node, overlay, label, color } }
var skill_slots: Dictionary = {}

func _ready() -> void:
	# 连接信号
	Game.score_changed.connect(_on_score_changed)
	Game.health_changed.connect(_on_health_changed)
	Game.wave_changed.connect(_on_wave_changed)
	Game.kill_count_changed.connect(_on_kill_count_changed)
	Game.bug_count_changed.connect(_on_bug_count_changed)
	Game.enemy_count_changed.connect(_on_enemy_count_changed)
	Game.boss_health_changed.connect(_on_boss_health_changed)
	Game.boss_spawned.connect(_on_boss_spawned)

	# 延迟连接虫后信号
	call_deferred("_connect_player_signals")

	# 初始化显示
	_on_score_changed(Game.score)
	_on_health_changed(Game.health)
	_on_wave_changed(Game.wave_number)
	_on_kill_count_changed(Game.kill_count)
	_on_bug_count_changed(Game.bug_count)
	_on_enemy_count_changed(Game.enemy_count)

	# 初始化技能栏位置（屏幕底部居中）
	_setup_skill_bar()

	# 创建 Boss 血条（默认隐藏）
	_setup_boss_bar()

func _connect_player_signals() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.experience_changed.connect(_on_experience_changed)
		player.level_up.connect(_on_level_up)
		player.skill_activated.connect(_on_skill_activated)
		player.skill_cooldown_changed.connect(_on_skill_cooldown_changed)
		print("[HUD] 已连接虫后信号")

func _setup_skill_bar() -> void:
	# 设置技能栏在屏幕底部居中
	skill_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	skill_bar.add_theme_constant_override("separation", int(SLOT_SPACING))

func _on_score_changed(new_score: int) -> void:
	score_label.text = "分数: " + str(new_score)

func _on_health_changed(new_health: int) -> void:
	health_label.text = "血量: " + str(new_health)

func _on_experience_changed(current: int, required: int) -> void:
	experience_bar.max_value = required
	experience_bar.value = current

func _on_level_up(new_level: int) -> void:
	level_label.text = "等级: " + str(new_level)
	print("[HUD] 升级！等级: ", new_level)

func _on_wave_changed(new_wave: int) -> void:
	wave_label.text = "波次: " + str(new_wave)

func _on_kill_count_changed(new_count: int) -> void:
	kill_label.text = "击杀: " + str(new_count)

func _on_bug_count_changed(new_count: int) -> void:
	var max_bugs: int = SwarmManager.max_bugs
	bug_label.text = "虫子: " + str(new_count) + "/" + str(max_bugs)

func _on_enemy_count_changed(new_count: int) -> void:
	enemy_label.text = "敌人: " + str(new_count)

## Boss 血条 UI 初始化
func _setup_boss_bar() -> void:
	# 顶部居中的 Boss 血条容器
	var center := CenterContainer.new()
	center.visible = false
	center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	center.offset_left = 0
	center.offset_right = 0
	center.offset_top = 10
	add_child(center)

	boss_bar_container = VBoxContainer.new()
	boss_bar_container.add_theme_constant_override("separation", 2)
	center.add_child(boss_bar_container)

	# Boss 名称标签
	boss_name_label = Label.new()
	boss_name_label.text = "巢穴守卫"
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.add_theme_font_size_override("font_size", 18)
	boss_name_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	boss_bar_container.add_child(boss_name_label)

	# Boss 血条
	boss_health_bar = ProgressBar.new()
	boss_health_bar.custom_minimum_size = Vector2(400, 20)
	boss_health_bar.max_value = 100
	boss_health_bar.value = 100
	boss_health_bar.show_percentage = false
	boss_bar_container.add_child(boss_health_bar)

	# boss_bar_container 指向 center 以便控制可见性
	boss_bar_container = center

## Boss 生成时显示血条
func _on_boss_spawned(boss_name: String) -> void:
	if boss_name_label:
		boss_name_label.text = boss_name
	if boss_bar_container:
		boss_bar_container.visible = true
	print("[HUD] Boss 出现：", boss_name)

## Boss 血量变化
func _on_boss_health_changed(current: int, max_hp: int) -> void:
	if boss_health_bar:
		boss_health_bar.max_value = max_hp
		boss_health_bar.value = current
	# Boss 死亡时隐藏
	if current <= 0 and boss_bar_container:
		boss_bar_container.visible = false

## 技能激活 — 创建技能槽
func _on_skill_activated(skill_name: String, skill_color: Color, skill_level: int) -> void:
	if skill_name in skill_slots:
		# 已存在，更新等级显示
		var slot = skill_slots[skill_name]
		slot.label.text = skill_name + " Lv." + str(skill_level)
		return

	# 创建新的技能槽
	var slot_container = VBoxContainer.new()
	slot_container.custom_minimum_size = SLOT_SIZE

	# 技能图标容器（40x40）
	var icon_container = Control.new()
	icon_container.custom_minimum_size = SLOT_SIZE
	slot_container.add_child(icon_container)

	# 技能颜色方块
	var color_rect = ColorRect.new()
	color_rect.color = skill_color
	color_rect.size = SLOT_SIZE
	color_rect.position = Vector2.ZERO
	icon_container.add_child(color_rect)

	# 冷却遮罩（从上往下减少的圆形遮罩）
	var cooldown_overlay = CooldownOverlay.new()
	cooldown_overlay.size = SLOT_SIZE
	cooldown_overlay.position = Vector2.ZERO
	cooldown_overlay.color = Color(0, 0, 0, 0.7)
	icon_container.add_child(cooldown_overlay)

	# 技能名称标签
	var name_label = Label.new()
	name_label.text = skill_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 10)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	slot_container.add_child(name_label)

	# 冷却时间标签（覆盖在图标上）
	var cd_label = Label.new()
	cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cd_label.add_theme_font_size_override("font_size", 14)
	cd_label.add_theme_color_override("font_color", Color.WHITE)
	cd_label.size = SLOT_SIZE
	cd_label.position = Vector2.ZERO
	cd_label.visible = false
	icon_container.add_child(cd_label)

	skill_bar.add_child(slot_container)

	# 存储槽数据
	skill_slots[skill_name] = {
		"container": slot_container,
		"overlay": cooldown_overlay,
		"label": name_label,
		"cd_label": cd_label,
		"color": skill_color
	}

	print("[HUD] 添加技能槽: ", skill_name)

## 冷却更新
func _on_skill_cooldown_changed(skill_name: String, current: float, max_cooldown: float) -> void:
	if not (skill_name in skill_slots):
		return

	var slot = skill_slots[skill_name]
	var overlay: CooldownOverlay = slot.overlay
	var cd_label: Label = slot.cd_label

	if current > 0:
		# 冷却中
		overlay.cooldown_ratio = current / max_cooldown
		overlay.visible = true
		cd_label.text = str(ceil(current))
		cd_label.visible = true
	else:
		# 就绪
		overlay.cooldown_ratio = 0.0
		overlay.visible = false
		cd_label.visible = false

	overlay.queue_redraw()

## 冷却遮罩控件 — 绘制从上往下的圆形遮罩
class CooldownOverlay extends Control:
	var cooldown_ratio: float = 0.0  # 0.0 = 无遮罩, 1.0 = 完全遮罩
	var color: Color = Color(0, 0, 0, 0.7)

	func _draw() -> void:
		if cooldown_ratio <= 0.0:
			return

		var center = size / 2.0
		var radius = max(size.x, size.y) / 2.0
		var point_count = 32

		# 计算角度（从顶部开始，顺时针）
		# cooldown_ratio 1.0 = 完全遮罩（360度），0.0 = 无遮罩
		var sweep_angle = cooldown_ratio * TAU

		# 绘制扇形遮罩（从顶部开始）
		var points = PackedVector2Array()
		points.append(center)

		for i in range(point_count + 1):
			# 从顶部（-PI/2）开始，顺时针绘制
			var angle = -PI / 2.0 + (float(i) / float(point_count)) * sweep_angle
			var point = center + Vector2(cos(angle), sin(angle)) * radius
			points.append(point)

		if points.size() >= 3:
			draw_colored_polygon(points, color)
