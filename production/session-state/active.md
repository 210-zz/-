# 蜂巢意志 — 开发状态

## 当前阶段
Phase 0 完成 ✅ → Phase 1 完成 ✅ → Phase 2 完成 ✅ → 技能系统完成 ✅ → 技能等级增强完成 ✅ → 虫子撞击系统完成 ✅ → 敌人种类完成 ✅ → 战斗UI完成 ✅ → Boss系统完成 ✅

## 项目路径
- Godot 项目: `D:\Godot\SwarmQueen\swarm-queen\`
- 设计文档: `design/gdd/swarm-queen-core.md`
- 会话状态: 本文件

## 核心决策（已确认）

| 决策 | 选择 | 日期 |
|------|------|------|
| 游戏类型 | Roguelike + 虫群召唤 + 破坏爽 | 2026-06-04 |
| 参考游戏 | 咒语旅团、吸血鬼幸存者 | 2026-06-04 |
| 视觉风格 | 暗色像素风（深紫/暗绿/荧光黄） | 2026-06-04 |
| 虫群规模 | 7种全做（工蜂/战士/喷射者/爆破者/治疗者/刺针/织网者） | 2026-06-04 |
| 技能合成 | 12种组合 | 2026-06-04 |
| 开发起点 | 先修好原型，再加内容 | 2026-06-04 |
| 技能等级 | 最高3级，投射物/连锁/范围/持续时间增强 | 2026-06-06 |
| 虫子攻击 | 撞击式攻击，冲刺→命中→返回 | 2026-06-06 |
| 敌人种类 | 4种（普通/远程/坦克/快速） | 2026-06-06 |

## 已完成 ✅

### Phase 0: 原型修复
- [x] 虫后 WASD 移动
- [x] 虫群跟随（BugFollower 用 _ready 查找 player）
- [x] 敌人生成（SpawnTimer.timeout.connect 手动连接）
- [x] HUD 显示（CanvasLayer）
- [x] 碰撞检测（Area2D layer/mask）
- [x] Game autoload 全局状态
- [x] 调试输出

### Phase 1: 架构重构
- [x] 创建 SwarmManager（虫群管理器）✅ 2026-06-04
- [x] 从 Player.gd 提取虫群管理到 SwarmManager ✅ 2026-06-04
- [x] 创建 BugData Resource（虫子数据定义）✅ 2026-06-04
- [x] BugFollower 使用 BugData 驱动 ✅ 2026-06-04
- [x] Enemy 缓存 player 引用 ✅ 已有实现

### Phase 2: 内容扩展
- [x] BugData 添加特殊能力类型 ✅ 2026-06-04
- [x] BugFollower 支持毒/爆炸/眩晕/减速/治疗 ✅ 2026-06-04
- [x] 创建7个 .tres 虫子数据文件 ✅ 2026-06-04
- [x] Enemy 支持状态效果（中毒/眩晕/减速）✅ 2026-06-04
- [x] 创建 SkillOrb 数据类 ✅ 2026-06-04
- [x] 创建 SynthesisRecipe 合成配方类 ✅ 2026-06-04
- [x] 创建 SkillSlotManager 技能槽管理器 ✅ 2026-06-04
- [x] 创建20个技能 Orb 数据文件 ✅ 2026-06-04
- [x] 创建12个合成配方数据文件 ✅ 2026-06-04

### 技能系统（参考咒语旅团）
- [x] 创建技能选择界面 ✅ 2026-06-04
- [x] 升级时弹出技能选择 UI ✅ 2026-06-04
- [x] 创建技能执行器 ✅ 2026-06-04
- [x] 创建技能投射物系统 ✅ 2026-06-04
- [x] 实现所有技能效果 ✅ 2026-06-04
- [x] 技能等级增强系统（3级，投射物/连锁/范围/持续时间）✅ 2026-06-06
- [x] 技能冷却UI（底部技能栏，圆形遮罩）✅ 2026-06-06
- [x] 技能选择界面显示等级进度 ✅ 2026-06-06

### 虫子撞击攻击系统 (2026-06-06)
- [x] 状态机：FOLLOW → CHARGING → RETURNING
- [x] 检测200范围内敌人
- [x] 高速冲刺撞击（600速度）
- [x] 撞击伤害 + 击退效果
- [x] 撞击后返回虫后身边
- [x] 撞击视觉反馈（伤害数字 + 粒子 + 白色闪烁）
- [x] 每种虫子独立撞击属性

### 敌人种类系统 (2026-06-06)
- [x] NORMAL（普通）- 基础敌人
- [x] RANGED（远程）- 保持200距离，每2秒发射投射物
- [x] TANK（坦克）- 速度x0.5，血量x2，灰色外观
- [x] FAST（快速）- 速度x2，血量/2，黄色外观
- [x] 波次加权随机（波次越高，高级敌人概率越大）
- [x] EnemyProjectile 投射物场景

### 战斗信息UI (2026-06-06)
- [x] 波次计数器（左上）
- [x] 击杀计数器（左上）
- [x] 虫子数量（右上）
- [x] 敌人数量（右上）
- [x] Game.gd 添加全局变量和信号
- [x] Main.gd / Enemy.gd / SwarmManager.gd 更新计数

### Boss 系统 (2026-06-09)
- [x] Boss 敌人：巢穴守卫（3阶段状态机）
- [x] 阶段1（100%~70%）：追击 + 召唤2只小怪
- [x] 阶段2（70%~30%）：追击 + 召唤4只小怪 + 地面冲击波AOE
- [x] 阶段3（30%以下）：狂暴速度x2 + 召唤6只 + 冲击波 + 扇形射击
- [x] Boss 波次：第10波出第一个，之后每10波
- [x] Boss 血量缩放：2000 + (wave-10) * 200
- [x] Boss 血条 UI（屏幕顶部居中）
- [x] 击杀奖励：500经验 + 解锁守卫虫
- [x] 守卫虫：高血量(150)，嘲讽能力，金色外观
- [x] 虫子类型多样化：spawn_bug 随机从已解锁类型中选择
- [x] 地面冲击波 AOE 场景（GroundSlam）

### 平衡性调整（参考咒语旅团）
- [x] 虫子撞击伤害: 8，冷却: 0.8s，击退: 50
- [x] 敌人血量: 15，经验: 15
- [x] 升级所需经验: 50
- [x] 技能冷却: 5秒
- [x] 技能等级倍率: Lv1=1.0x, Lv2=1.3x, Lv3=2.0x

### Bug 修复 (2026-06-06)
- [x] 修复敌人重复死亡（添加 _is_dead 标志）
- [x] 修复技能槽索引错乱（先清空再添加）
- [x] 修复毒伤计时不可靠（改用累加器模式）
- [x] 修复经验球定时器泄漏（添加 CONNECT_ONE_SHOT）
- [x] 修复 VFXManager class_name 冲突（删除 class_name）
- [x] 修复 CPUParticles2D damping 属性错误（改用 damping_min/damping_max）
- [x] 修复 BugFollower 缺少 heal/add_speed_boost/activate_regeneration 方法
- [x] 修复 SkillSlotManager null 防护
- [x] 修复 Enemy 经验球生成时机（call_deferred）
- [x] 修复 Player 游戏结束时空指针
- [x] 修复屏幕震动导致玩家偏离中心（改用 offset）
- [x] 修复 BugFollower await 崩溃（is_instance_valid 检查）
- [x] 修复毒伤DPS减半（改用累加器模式）
- [x] 修复投射物碰撞层（Player collision_mask 添加 bit 3）
- [x] 修复共享资源问题（使用实例变量 _current_follow_speed）
- [x] 修复投射物角度偏移（添加 angle_offset 参数）
- [x] 修复技能发射位置（攻击技能从虫子位置发射）

## 下一步待做

### 内容扩展
- [x] 创建 Boss 敌人 ✅ 2026-06-09
- [ ] 实现波次奖励系统
- [ ] 添加商店系统
- [ ] 实现存档系统

### 音效系统 (2026-06-06)
- [x] 创建 AudioManager.gd 自动加载（程序化生成音效，无需外部文件）
- [x] 音频总线配置（Master / SFX / Music）
- [x] 16 路 SFX 播放器池（支持并发播放）
- [x] 背景音乐系统（程序化音序循环）
- [x] 空间化音效（距离衰减）
- [x] 音量控制接口（主音量/音效/音乐独立控制）
- [x] 撞击音效（冲锋 + 命中）
- [x] 敌人音效（受击 + 死亡 + 远程射击）
- [x] 技能音效（8种基础技能 + 合成技能）
- [x] 系统音效（升级 + 经验拾取 + 技能选择 + 波次开始 + 游戏结束）
- [x] 集成到 BugFollower/Enemy/SkillExecutor/Player/Main

### 优化
- [ ] 性能优化（对象池）
- [ ] UI美化
- [ ] 手柄支持
- [ ] 移动端适配

## 当前文件结构

```
D:\Godot\SwarmQueen\swarm-queen\
├── project.godot
├── data/
│   ├── bugs/           # 8种虫子数据（+守卫）
│   ├── skills/         # 20种技能数据
│   └── recipes/        # 12种合成配方
├── scenes/
│   ├── Main.tscn
│   ├── Player.tscn
│   ├── BugFollower.tscn
│   ├── Enemy.tscn
│   ├── Boss.tscn             # 新增：Boss 场景
│   ├── GroundSlam.tscn       # 新增：地面冲击波 AOE
│   ├── EnemyProjectile.tscn
│   ├── ExperienceOrb.tscn
│   ├── SkillProjectile.tscn
│   ├── SkillSelectionUI.tscn
│   └── HUD.tscn
├── scripts/
│   ├── Game.gd              # Boss 状态和信号
│   ├── Player.gd            # 技能等级和冷却信号 + 音效
│   ├── BugFollower.gd       # 撞击攻击状态机 + 音效
│   ├── Enemy.gd             # 敌人种类系统 + 音效
│   ├── Boss.gd              # 新增：Boss 3阶段状态机
│   ├── GroundSlam.gd        # 新增：地面冲击波 AOE
│   ├── EnemyProjectile.gd   # 敌方投射物
│   ├── Main.gd              # 波次生成 + Boss 波次触发
│   ├── BugData.gd           # 撞击属性
│   ├── SwarmManager.gd      # 虫子类型多样化 + 解锁机制
│   ├── SkillOrb.gd          # 技能等级系统
│   ├── SynthesisRecipe.gd
│   ├── SkillSlotManager.gd
│   ├── SkillExecutor.gd     # 技能等级增强
│   ├── SkillProjectile.gd   # 角度偏移支持
│   ├── SkillSelectionUI.gd  # 显示等级进度
│   ├── VFXManager.gd        # 撞击特效
│   ├── AudioManager.gd      # 音效管理器（程序化生成 + 播放池）
│   ├── ExperienceOrb.gd
│   └── HUD.gd               # 战斗信息UI + 技能冷却UI + Boss 血条
```

## 团队代理
- Creative Director: 游戏愿景已确认 ✅
- Game Designer: 核心设计文档已写入 `design/gdd/swarm-queen-core.md` ✅
- Lead Programmer: 技术方案已确认 ✅

## 关键技术决策
- HUD 用 CanvasLayer（不是直接加到 Node2D）
- 虫群用 call_deferred/_ready 查找 player（不在 _init 中）
- Timer 信号手动 connect（Godot 4 不自动连接）
- Area2D 碰撞层：BugFollower=layer2/mask3, Enemy=layer3/mask1, Player=layer1+3
- 技能系统：SkillExecutor + SkillProjectile + SkillSlotManager
- 经验系统：ExperienceOrb + Player.add_experience()
- 虫子攻击：状态机（FOLLOW/CHARGING/RETURNING）
- 敌人种类：EnemyType 枚举 + 波次加权随机
- 音效系统：AudioManager autoload，程序化生成音效，16路SFX池，3总线（Master/SFX/Music）
- Autoload 顺序：Game → SwarmManager → SkillSlotManager → VFXManager → AudioManager

## 平衡性参数（参考咒语旅团）

### 虫子撞击攻击
| 属性 | 值 | 说明 |
|------|-----|------|
| 撞击伤害 | 8 | 基础伤害 |
| 撞击冷却 | 0.8s | 攻击间隔 |
| 撞击击退 | 50 | 击退距离 |
| 冲刺速度 | 600 | 撞击时移动速度 |
| 返回速度 | 400 | 撞击后返回速度 |
| 检测范围 | 200 | 发现敌人的距离 |

### 敌人种类
| 类型 | 血量 | 速度 | 经验 | 特点 |
|------|------|------|------|------|
| NORMAL | 15 | 60 | 15 | 基础敌人 |
| RANGED | 15 | 60 | 20 | 远程攻击，蓝色 |
| TANK | 30 | 30 | 25 | 高血量，灰色 |
| FAST | 8 | 120 | 10 | 高速，黄色 |

### 技能等级增强
| 技能 | 增强方向 | Lv1 | Lv2 | Lv3 |
|------|---------|-----|-----|-----|
| 火球 | 投射物数量 | 1发×30 | 2发×22 | 3发×22 |
| 冰锥 | 投射物数量 | 1发×20 | 2发×15 | 3发×14 |
| 闪电 | 连锁目标 | 3×35 | 4×35 | 5×42 |
| 毒雾 | AOE范围 | 150,8伤 | 180,10伤 | 220,12伤 |
| 治疗 | 治疗量 | 20/15 | 26/20 | 40/30 |
| 护盾 | 持续时间 | 30,5秒 | 35,5.5秒 | 45,7秒 |
| 加速 | 持续时间 | 1.4x,4秒 | 1.5x,5秒 | 1.6x,6秒 |
| 荆棘 | 反射比例 | 25%,10秒 | 32%,12秒 | 40%,15秒 |

### Boss
| 属性 | 值 | 说明 |
|------|-----|------|
| 基础血量 | 2000 | 每波+200缩放 |
| 接触伤害 | 40 | 碰到玩家 |
| 移动速度 | 40 | 慢速，Phase3翻倍 |
| 召唤冷却 | 8s | Phase1:2只, Phase2:4只, Phase3:6只 |
| 冲击波冷却 | 6s | Phase2+，半径150，伤害20/15 |
| 射击冷却 | 3s | Phase3，5发扇形投射物 |
| 击杀经验 | 500 | 20个经验球x25 |
| 出场 | 每10波 | 第10/20/30...波 |

### 守卫虫（Boss 奖励）
| 属性 | 值 | 说明 |
|------|-----|------|
| 血量 | 150 | 最高血量 |
| 撞击伤害 | 12 | 中等 |
| 撞击冷却 | 1.2s | 较慢 |
| 撞击击退 | 100 | 最强击退 |
| 特殊能力 | 嘲讽 | 让敌人攻击自己 |
| 外观 | 金色 | modulate 着色 |

### 升级
| 属性 | 值 | 说明 |
|------|-----|------|
| 升级所需经验 | 50 | 初始值 |
| 经验增长 | 1.2x | 每级增长 |
| 技能冷却 | 5s | 技能执行间隔 |
