# SwarmQueen Core Systems Design

> **Status**: Draft
> **Last Updated**: 2026-06-04
> **Author**: Game Designer
> **Scope**: Core Loop, Swarm Types, Skill Synthesis, Growth Curve, Enemy Types, Roguelike Progression

---

## 1. Overview

SwarmQueen is a top-down roguelike where the player controls an insect queen commanding a growing swarm. The core fantasy is transforming from a fragile leader with 3 weak followers into an unstoppable hive mind with dozens of specialized units. The skill synthesis system allows basic abilities to combine when placed near each other, creating emergent power spikes that reward experimentation.

**Core Pillars:**
- **Escalating Chaos** - The screen should go from calm to absolutely chaotic
- **Emergent Power** - Skills combine in unexpected ways
- **Satisfying Destruction** - Every kill should feel impactful

---

## 2. Player Fantasy

**Target Emotion:** The player should feel like a growing threat that transforms from prey to predator.

**Emotional Arc:**
1. **Minutes 0-3:** Vulnerability, tension, careful positioning
2. **Minutes 3-8:** Growing confidence, first skill combinations
3. **Minutes 8-15:** Power fantasy begins, swarm becomes formidable
4. **Minutes 15-25:** God-mode, overwhelming force, screen-filling chaos
5. **Minutes 25+:** Endgame, testing limits, or dying to a worthy challenge

**MDA Aesthetics Target:**
- Primary: **Challenge** (mastery of positioning and skill timing)
- Secondary: **Sensation** (visual chaos, satisfying impacts)
- Tertiary: **Discovery** (finding new skill combinations)

---

## 3. Core Loop Design

### 3.1 Micro-Loop (30 seconds)

```
[Move Queen] → [Position Swarm] → [Engage Enemy] → [Collect Drops] → [Repeat]
```

**Player Actions:**
- WASD to move queen (queen is vulnerable, must be protected)
- Swarm AI automatically attacks nearby enemies
- Collect essence drops from killed enemies
- Position near skill orbs to trigger synthesis

**Feedback Systems:**
- Screen shake on enemy death (proportional to enemy size)
- Particle explosion on kill (size scales with damage dealt)
- Sound pitch increases with kill streak
- Damage numbers float upward (critical hits in yellow)

### 3.2 Meso-Loop (5-15 minutes)

```
[Clear Wave] → [Choose Reward] → [Synthesize Skills] → [Next Wave] → [Boss Wave]
```

**Wave Structure:**
- 3 regular waves → 1 elite wave → 1 boss wave (repeat)
- Each wave cycle increases base difficulty by 15%
- Between waves: 10-second preparation phase (can reposition, check skills)

**Reward Choices:**
After each wave, player chooses 1 of 3 rewards:
1. New swarm unit (adds to permanent roster)
2. Skill orb (for synthesis)
3. Essence (currency for upgrades)

### 3.3 Macro-Loop (20-30 minute session)

```
[Early Game: Survival] → [Mid Game: Growth] → [Late Game: Domination] → [End Game: Death or Victory]
```

**Session Flow:**

| Phase | Duration | Swarm Size | Enemy Count | Player Feeling |
|-------|----------|------------|-------------|----------------|
| Early | 0-5 min | 3-8 units | 5-15 per wave | Vulnerable, careful |
| Early-Mid | 5-10 min | 8-15 units | 15-30 per wave | Growing confidence |
| Mid | 10-15 min | 15-25 units | 30-50 per wave | Power emerging |
| Mid-Late | 15-20 min | 25-40 units | 50-80 per wave | Dominant force |
| Late | 20-25 min | 40-60 units | 80-120 per wave | Chaos incarnate |
| Endgame | 25+ min | 60+ units | 120+ per wave | God-mode or death |

**Victory Condition:** Survive 30 minutes OR defeat the Final Hive Boss at minute 25.

---

## 4. Swarm Types

### 4.1 Swarm Unit Base Stats

| Unit | HP | Damage | Attack Speed | Range | Move Speed | Special |
|------|-----|--------|--------------|-------|------------|---------|
| Drone | 20 | 5 | 1.0s | Melee | Fast | Basic unit, spawns in groups |
| Soldier | 40 | 12 | 1.5s | Melee | Medium | Tanky, draws aggro |
| Spitter | 25 | 8 | 0.8s | Ranged (150) | Slow | Poison on hit |
| Bomber | 15 | 30 | 3.0s | Melee | Fast | Explodes on death |
| Healer | 30 | 3 | 2.0s | Ranged (100) | Medium | Heals nearby allies |
| Stinger | 35 | 18 | 2.0s | Melee | Very Fast | Stuns on hit (1s) |
| Webber | 20 | 6 | 1.2s | Ranged (120) | Medium | Slows enemies |

### 4.2 Detailed Swarm Descriptions

#### Drone (Starter Unit)
- **Visual:** Small beetle-like creature, brown/green
- **Behavior:** Swarms around queen, attacks nearest enemy
- **Attack:** Bite (melee, single target)
- **Special:** Dies in 2-3 hits, but cheap to replace
- **Spawn:** Groups of 3-5 from queen every 15 seconds

#### Soldier (Tier 1 Unlock)
- **Visual:** Larger beetle with armored shell, darker colors
- **Behavior:** Positions between queen and enemies, taunts
- **Attack:** Heavy bite (melee, single target, high damage)
- **Special:** Takes 50% reduced damage from frontal attacks
- **Spawn:** Single unit from queen every 20 seconds

#### Spitter (Tier 1 Unlock)
- **Visual:** Insect with swollen abdomen, green glowing
- **Behavior:** Stays behind front line, fires projectiles
- **Attack:** Acid spit (ranged, applies poison for 3s)
- **Special:** Poison deals 2 damage per second
- **Spawn:** Single unit from queen every 25 seconds

#### Bomber (Tier 2 Unlock)
- **Visual:** Swollen insect with glowing red abdomen
- **Behavior:** Charges into enemy groups
- **Attack:** Explodes on death (50 damage in 100 radius)
- **Special:** Also explodes when reaching low HP (20% threshold)
- **Spawn:** Single unit from queen every 30 seconds

#### Healer (Tier 2 Unlock)
- **Visual:** Soft glowing insect with luminescent markings
- **Behavior:** Stays near wounded allies
- **Attack:** Healing beam (channeled, heals 5 HP per second)
- **Special:** Can heal queen (reduced rate: 2 HP per second)
- **Spawn:** Single unit from queen every 35 seconds

#### Stinger (Tier 3 Unlock)
- **Visual:** Wasp-like creature with sharp stinger
- **Behavior:** Dives in, attacks, retreats
- **Attack:** Sting (melee, high damage + 1s stun)
- **Special:** 20% chance to deal critical hit (2x damage)
- **Spawn:** Single unit from queen every 40 seconds

#### Webber (Tier 3 Unlock)
- **Visual:** Spider-like creature with web sacs
- **Behavior:** Stays at range, controls crowd
- **Attack:** Web shot (ranged, slows enemy by 50% for 3s)
- **Special:** Slowed enemies take 25% more damage
- **Spawn:** Single unit from queen every 35 seconds

---

## 5. Skill Synthesis System

### 5.1 Core Mechanic

**How It Works:**
1. Skill orbs drop from enemies or appear in wave rewards
2. Queen has 6 skill slots (arranged in hexagon around queen)
3. When two compatible skills are in adjacent slots, they glow
4. After 3 seconds of proximity, they synthesize into a new skill
5. Original skills are consumed, new skill occupies one slot

**Synthesis Rules:**
- Skills must be in adjacent slots (not diagonal)
- Synthesis takes 3 seconds (interrupted if queen moves)
- Queen can move during synthesis (skills follow)
- Failed synthesis (no valid recipe) skills bounce apart

### 5.2 Synthesis Table

| Skill A | Skill B | Result | Effect |
|---------|---------|--------|--------|
| **Fire Bolt** | **Poison Cloud** | **Toxic Inferno** | Burning poison area (50 DPS, 4s duration) |
| **Ice Shard** | **Lightning** | **Frozen Storm** | Chain lightning that freezes (3 chains, 2s freeze) |
| **Heal Pulse** | **Speed Boost** | **Berserker Rage** | +50% damage, +30% attack speed, lifesteal 10% |
| **Shield** | **Thorns** | **Retribution** | Reflects 80% damage taken, +20 armor |
| **Fire Bolt** | **Ice Shard** | **Steam Blast** | Knockback + blind (enemies miss 50% for 3s) |
| **Poison Cloud** | **Heal Pulse** | **Regeneration** | All units heal 3 HP/s, immune to poison |
| **Lightning** | **Speed Boost** | **Overcharge** | Attacks chain to 2 nearby enemies |
| **Shield** | **Heal Pulse** | **Divine Protection** | Immunity for 3s when HP drops below 20% |
| **Fire Bolt** | **Speed Boost** | **Inferno Dash** | Queen dash leaves fire trail (30 DPS) |
| **Ice Shard** | **Shield** | **Frost Armor** | +40 armor, attackers are slowed 30% |
| **Lightning** | **Poison Cloud** | **Plague** | Enemies explode on death (40 damage, spreads poison) |
| **Thorns** | **Speed Boost** | **Blade Dance** | Melee attackers take 15 damage, +20% move speed |

### 5.3 Skill Orb Descriptions

| Skill | Rarity | Base Effect | Drop Rate |
|-------|--------|-------------|-----------|
| Fire Bolt | Common | 20 damage projectile, burns 2s | 15% |
| Ice Shard | Common | 15 damage, slows 30% for 2s | 15% |
| Lightning | Uncommon | 25 damage, chains to 1 enemy | 10% |
| Poison Cloud | Uncommon | 8 DPS area (80 radius), 4s | 10% |
| Heal Pulse | Uncommon | Heals all units 15 HP | 10% |
| Shield | Rare | +30 armor for 5s (cooldown 15s) | 8% |
| Speed Boost | Rare | +40% move/attack speed for 4s | 8% |
| Thorns | Rare | Return 25% melee damage | 8% |

---

## 6. Growth Curve & Numerical Design

### 6.1 Enemy Scaling Formula

```
Enemy_Count(wave) = Base_Count × (1 + Wave_Number × 0.15)
Enemy_HP(wave) = Base_HP × (1 + Wave_Number × 0.12)
Enemy_Damage(wave) = Base_Damage × (1 + Wave_Number × 0.10)
```

**Where:**
- `wave` = current wave number (starts at 1)
- `Base_Count` = 5 (early), 10 (mid), 15 (late)
- `Base_HP` = 30 (standard enemy)
- `Base_Damage` = 8 (standard enemy)

### 6.2 Player Power Scaling

```
Swarm_Count(time) = 3 + (time_in_minutes × 2.5)
Swarm_DPS(time) = Swarm_Count × Avg_Unit_Damage × Attack_Speed_Multiplier
Queen_HP(time) = 100 + (level × 15)
```

**Power Curve Targets:**

| Time | Swarm DPS | Enemy DPS | Ratio | Feeling |
|------|-----------|-----------|-------|---------|
| 0 min | 15 | 20 | 0.75 | Underpowered |
| 5 min | 80 | 60 | 1.33 | Even |
| 10 min | 200 | 120 | 1.67 | Slight advantage |
| 15 min | 450 | 200 | 2.25 | Strong |
| 20 min | 800 | 350 | 2.29 | Dominant |
| 25 min | 1500 | 500 | 3.00 | God-mode |

### 6.3 Wave Progression Table

| Wave | Time | Enemy Count | Enemy HP | Enemy Damage | Special |
|------|------|-------------|----------|--------------|---------|
| 1 | 0:30 | 5 | 30 | 8 | Tutorial wave |
| 2 | 1:30 | 8 | 34 | 9 | - |
| 3 | 2:30 | 11 | 38 | 10 | - |
| 4 | 3:30 | 15 | 43 | 11 | Elite wave (1 elite) |
| 5 | 4:30 | 20 | 48 | 12 | Boss wave |
| 6 | 5:30 | 25 | 54 | 13 | - |
| 7 | 6:30 | 30 | 61 | 14 | - |
| 8 | 7:30 | 36 | 68 | 16 | Elite wave (2 elites) |
| 9 | 8:30 | 42 | 77 | 18 | - |
| 10 | 9:30 | 50 | 86 | 20 | Boss wave |
| 15 | 14:30 | 85 | 145 | 30 | Elite wave (3 elites) |
| 20 | 19:30 | 140 | 245 | 45 | Boss wave |
| 25 | 24:30 | 200 | 415 | 65 | Final Boss |

### 6.4 Essence Economy

**Essence Sources:**
- Small enemy: 1-3 essence
- Medium enemy: 5-8 essence
- Large enemy: 10-15 essence
- Elite: 25-40 essence
- Boss: 100-200 essence

**Essence Sinks:**
- New swarm unit: 50-200 essence (scaling)
- Skill upgrade: 30-100 essence
- Queen heal: 20 essence (emergency)
- Reroll rewards: 15 essence

**Economy Target:** Player should earn ~300-500 essence per 5-minute cycle, with meaningful choices on how to spend.

---

## 7. Enemy Types

### 7.1 Enemy Base Stats

| Enemy | HP | Damage | Speed | Attack Rate | Special |
|-------|-----|--------|-------|-------------|---------|
| Crawler | 30 | 8 | Fast | 1.2s | Basic melee |
| Spitter | 45 | 12 | Medium | 2.0s | Ranged attack |
| Tank | 120 | 15 | Slow | 2.5s | High armor |
| Swarmer | 15 | 5 | Very Fast | 0.8s | Spawns in groups of 5-8 |
| Bomber | 25 | 40 | Fast | On death | Explodes on contact |
| Healer | 60 | 6 | Medium | 3.0s | Heals nearby enemies |
| Elite Crawler | 200 | 25 | Fast | 1.0s | Charges at queen |
| Boss: Hive Guardian | 2000 | 40 | Slow | 1.5s | Summons minions |

### 7.2 Detailed Enemy Descriptions

#### Crawler (Basic Enemy)
- **Visual:** Small insect, chitinous, aggressive posture
- **Behavior:** Beelines toward queen, attacks nearest swarm unit
- **Attack:** Bite (melee, single target)
- **Counter:** Position swarm between queen and crawlers
- **Spawn:** All waves, primary enemy type

#### Spitter (Ranged Enemy)
- **Visual:** Insect with glowing sac, stays at distance
- **Behavior:** Maintains 150-unit distance, fires projectiles
- **Attack:** Acid spit (ranged, 12 damage, 2s poison)
- **Counter:** Close gap quickly, use fast units to engage
- **Spawn:** Wave 3+, becomes common by wave 8

#### Tank (Heavy Enemy)
- **Visual:** Large beetle with thick armor plating
- **Behavior:** Slowly advances, draws swarm attention
- **Attack:** Slam (melee, AoE 50 radius)
- **Special:** 50% damage reduction from front
- **Counter:** Attack from behind, use armor-piercing units
- **Spawn:** Elite waves, boss waves

#### Swarmer (Horde Enemy)
- **Visual:** Tiny insects, swarm behavior
- **Behavior:** Rushes in group, surrounds targets
- **Attack:** Nibble (melee, fast, low damage)
- **Special:** Spawns 5-8 at once
- **Counter:** AoE attacks, bomber units
- **Spawn:** Wave 6+, fills screen in late game

#### Bomber (Suicide Enemy)
- **Visual:** Swollen insect with glowing core
- **Behavior:** Charges queen or dense swarm clusters
- **Attack:** Explodes on contact (40 damage, 100 radius)
- **Counter:** Keep distance, use ranged units to kill before contact
- **Spawn:** Wave 4+, mixed with other enemies

#### Healer (Support Enemy)
- **Visual:** Luminescent insect with healing aura
- **Behavior:** Stays behind enemy lines, heals wounded
- **Attack:** Healing beam (heals 10 HP per second to nearby enemies)
- **Counter:** Prioritize killing healers first
- **Spawn:** Wave 7+, always accompanied by other enemies

#### Elite Crawler (Mini-Boss)
- **Visual:** Larger crawler with glowing eyes, red markings
- **Behavior:** Targets queen specifically, ignores swarm
- **Attack:** Charge (rushes toward queen, 25 damage on contact)
- **Special:** 30% damage reduction, cannot be stunned
- **Counter:** Body block with swarm, use CC abilities
- **Spawn:** Elite waves (1-3 per wave, scaling)

#### Boss: Hive Guardian
- **Visual:** Massive insect queen, multiple limbs, glowing core
- **Behavior:** Stays center arena, summons minions
- **Attack:** Slam (40 damage, AoE), Tail sweep (30 damage, cone)
- **Special:** Summons 5 crawlers every 20 seconds
- **Phases:**
  - 100-60% HP: Normal attacks
  - 60-30% HP: Summons healers
  - 30-0% HP: Enraged, +50% attack speed
- **Counter:** Focus boss while managing minion waves

---

## 8. Death & Restart (Roguelike Mechanics)

### 8.1 Death State

**When Queen Dies:**
1. Screen freezes for 0.5s
2. Dramatic death animation (queen dissolves)
3. Swarm units scatter and disappear
4. Death screen shows:
   - Time survived
   - Enemies killed
   - Skills discovered
   - Essence earned
   - "Best run" comparison

### 8.2 What Resets (Per Run)

| System | Reset? | Notes |
|--------|--------|-------|
| Queen HP | YES | Starts at 100 each run |
| Swarm units | YES | Starts with 3 drones |
| Skill slots | YES | Empty at start |
| Wave progress | YES | Starts at wave 1 |
| Essence | YES | Starts at 0 |
| Enemy difficulty | YES | Resets to base |
| Map/arena | YES | New procedural layout |

### 8.3 What Persists (Meta-Progression)

| System | Persists? | Notes |
|--------|-----------|-------|
| Hive Level | YES | XP earned per run, unlocks new content |
| Swarm Unlocks | YES | New unit types available in future runs |
| Skill Unlocks | YES | New base skills available in future runs |
| Achievement Progress | YES | Cosmetic rewards |
| Best Run Stats | YES | Leaderboard tracking |

### 8.4 Hive Level System

**XP Sources:**
- Per minute survived: 10 XP
- Per enemy killed: 1-5 XP (scaling with enemy type)
- Per boss defeated: 100 XP
- Per skill discovered: 25 XP (first time only)

**Level Rewards:**

| Level | XP Required | Reward |
|-------|-------------|--------|
| 2 | 100 | Unlock Soldier unit |
| 3 | 250 | Unlock Spitter unit |
| 4 | 500 | Unlock Fire Bolt skill |
| 5 | 800 | Unlock Ice Shard skill |
| 6 | 1200 | Unlock Bomber unit |
| 7 | 1700 | Unlock Healer unit |
| 8 | 2300 | Unlock Lightning skill |
| 9 | 3000 | Unlock Poison Cloud skill |
| 10 | 3800 | Unlock Stinger unit |
| 11 | 4700 | Unlock Webber unit |
| 12 | 5700 | Unlock Shield skill |
| 13 | 6800 | Unlock Speed Boost skill |
| 14 | 8000 | Unlock Thorns skill |
| 15 | 9300 | Unlock Arena 2 (Lava Caves) |
| 20 | 15000 | Unlock Arena 3 (Void Realm) |
| 25 | 22000 | Unlock Arena 4 (Final Hive) |

### 8.5 Unlockable Content

**Swarm Units:**
- Tier 1 (Levels 2-3): Soldier, Spitter
- Tier 2 (Levels 6-7): Bomber, Healer
- Tier 3 (Levels 10-11): Stinger, Webber

**Skills:**
- Common (Levels 4-5): Fire Bolt, Ice Shard
- Uncommon (Levels 8-9): Lightning, Poison Cloud
- Rare (Levels 12-14): Shield, Speed Boost, Thorns

**Arenas:**
- Arena 1 (Default): Hive Nest (standard)
- Arena 2 (Level 15): Lava Caves (fire hazards)
- Arena 3 (Level 20): Void Realm (teleporters)
- Arena 4 (Level 25): Final Hive (boss rush)

---

## 9. Edge Cases

### 9.1 Performance Limits

**Maximum Units on Screen:**
- Swarm units: 100 (hard cap, prevent spawning beyond)
- Enemy units: 200 (hard cap, queue spawns if exceeded)
- Particle effects: 500 (reduce quality above 300)

**Mitigation:**
- If swarm > 80: reduce individual unit detail
- If enemies > 150: combine into "swarm clouds" (visual only)
- If FPS < 30: disable non-essential particles

### 9.2 Degenerate Strategies

**Strategy: Queen Hiding in Corner**
- **Problem:** Player finds safe spot, lets swarm do all work
- **Mitigation:** Enemies spawn from all edges, corner spawns are closer

**Strategy: All Bombers Rush**
- **Problem:** Player spawns only bombers, suicide rushes bosses
- **Mitigation:** Bombers have 30s cooldown, bosses have explosion resistance

**Strategy: Infinite Kiting**
- **Problem:** Player runs in circles while swarm kills slowly
- **Mitigation:** Enemies get speed boost after 60s of chase

**Strategy: Skill Synthesis Spam**
- **Problem:** Player rapidly synthesizes and consumes skills for effects
- **Mitigation:** Synthesis has 3s cooldown per slot pair

### 9.3 Balance Breakpoints

**When Player Becomes Too Strong:**
- Swarm DPS > 3x Enemy DPS for > 2 minutes
- **Mitigation:** Spawn elite enemies, increase boss frequency

**When Player Is Stuck:**
- No damage dealt for > 30 seconds
- **Mitigation:** Offer emergency essence, reduce next wave difficulty by 20%

---

## 10. Dependencies

| System | Depends On | Required By |
|--------|------------|-------------|
| Swarm AI | Movement System, Combat System | Skill Synthesis, Enemy AI |
| Skill Synthesis | Skill Data, UI System | Growth Curve |
| Wave Spawner | Enemy Data, Arena System | Core Loop |
| Essence Economy | Enemy Drops, Shop System | Meta-Progression |
| Meta-Progression | Save System, Unlock Data | Death/Restart |

---

## 11. Tuning Knobs

| Category | Knob | Default | Range | Notes |
|----------|------|---------|-------|-------|
| **Feel** | Screen shake intensity | 0.5 | 0.1-1.0 | Scales with damage dealt |
| **Feel** | Particle count multiplier | 1.0 | 0.5-2.0 | Performance vs. spectacle |
| **Feel** | Kill sound pitch range | 0.8-1.2 | 0.5-2.0 | Variety in feedback |
| **Curve** | Enemy HP scaling per wave | 0.12 | 0.05-0.20 | Difficulty ramp |
| **Curve** | Enemy count scaling per wave | 0.15 | 0.08-0.25 | Density ramp |
| **Curve** | Essence drop rate | 1.0 | 0.5-2.0 | Economy speed |
| **Curve** | Skill synthesis time | 3.0s | 1.0-5.0 | Pacing of power spikes |
| **Gate** | Max swarm units | 100 | 50-200 | Performance limit |
| **Gate** | Max enemy units | 200 | 100-400 | Performance limit |
| **Gate** | Boss wave interval | 5 waves | 3-10 | Pacing of major threats |

---

## 12. Acceptance Criteria

### 12.1 Functional Criteria

- [ ] Queen moves with WASD input
- [ ] Swarm units follow queen with formation AI
- [ ] Swarm units attack enemies in range
- [ ] Enemies spawn from screen edges
- [ ] Wave system progresses through numbered waves
- [ ] Skill orbs drop from enemies
- [ ] Skill synthesis triggers when compatible skills are adjacent
- [ ] Essence drops and is collected
- [ ] Death triggers restart with meta-progression saved
- [ ] Hive level persists and unlocks content

### 12.2 Experiential Criteria

- [ ] Player feels vulnerable in first 2 minutes
- [ ] Player feels powerful by minute 15
- [ ] Skill synthesis feels rewarding (visual + audio feedback)
- [ ] Enemy deaths are satisfying (screen shake, particles)
- [ ] Death feels fair (not random, player understands why)
- [ ] "One more run" feeling after death
- [ ] Screen chaos scales with player power
- [ ] Boss fights feel like meaningful challenges

### 12.3 Performance Criteria

- [ ] Maintains 60 FPS with 100 swarm units + 150 enemies
- [ ] No memory leaks over 30-minute sessions
- [ ] Load time < 3 seconds between waves
- [ ] Save/load meta-progression < 1 second

---

## Appendix A: Reference Games

| Game | Mechanic Borrowed | Application |
|------|-------------------|-------------|
| Vampire Survivors | Power escalation, screen chaos | Growth curve, visual density |
| Hades | Roguelike structure, boon system | Skill synthesis, run structure |
| Pikmin | Swarm command, unit types | Swarm AI, unit diversity |
| Risk of Rain 2 | Difficulty scaling, item stacking | Enemy scaling, skill combos |
| Enter the Gungeon | Bullet patterns, boss design | Enemy behaviors, boss fights |

---

## Appendix B: Visual Reference

**Color Palette:**
- Queen: Royal purple with gold accents
- Swarm: Earth tones (brown, green, blue)
- Enemies: Red/orange spectrum
- Skills: Neon glow (fire=orange, ice=cyan, lightning=yellow, poison=green)
- UI: Dark background, light text, high contrast

**Art Style:**
- Top-down perspective (slight angle)
- Exaggerated proportions (large heads, small bodies)
- Heavy use of glow effects and particles
- Minimalist environment, focus on units and effects
