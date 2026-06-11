class_name SynthesisRecipe
extends Resource
## 合成配方 — 定义两个技能如何合成

@export var skill_a: SkillOrb               # 技能 A
@export var skill_b: SkillOrb               # 技能 B
@export var result: SkillOrb                # 合成结果
@export var result_effect: String = ""      # 合成效果描述
@export var synthesis_time: float = 3.0     # 合成时间（秒）
