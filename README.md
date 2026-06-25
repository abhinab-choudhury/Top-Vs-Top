# TOP VS TOP ARENA — Complete Game Design Document (GDD)

**Version:** 1.0
**Engine:** Godot 4
**Genre:** Top-down Physics Arena Brawler
**Theme:** Spin to Win
**Target Platform:** PC (Web export for game jam)

---

## 1. ELEVATOR PITCH

A top-down arena brawler where you control a spinning top. Your spin is your health — it constantly depletes and you die when it hits zero. Survive waves of enemy tops by knocking them out of spin, collecting golden boost pickups, and outlasting every wave. The longer your spin survives, the higher your score.

---

## 2. CORE GAME LOOP

```
Game Start
    ↓
Player spawns in center of circular arena
    ↓
Enemy tops spawn around the arena
    ↓
Player moves + collides with enemies (both lose spin on hit)
    ↓
Player collects gold star pickups to restore spin
    ↓
All enemies run out of spin → Wave complete
    ↓
Next wave spawns (more enemies, same arena)
    ↓
Player runs out of spin → Game Over → Show Score → Restart
```

---

## 3. GAME WORLD & SETTING

- **View:** Top-down 2D, fixed camera centered on arena
- **Arena:** Single circular arena, radius ~300px, centered at screen center (640, 360) on a 1280x720 canvas
- **Background:** Deep navy to dark purple gradient — space/neon aesthetic
- **Arena floor:** Dark blue-grey filled circle
- **Arena boundary:** Bright glowing ring (fake glow via slightly larger circle with low alpha)
- **No scrolling, no camera movement** except screen shake on hit
- **Everything happens within the arena boundary** — tops bounce off the wall via physics

---

## 4. PLAYER

### Identity
- A blue diamond-shaped spinning top
- Controlled by the human player via keyboard

### Stats
| Stat | Value |
|------|-------|
| Max Spin | 600 |
| Starting Spin | 500 |
| Spin Decay (passive) | 18 per second |
| Spin Cost (moving) | 2 per frame while moving |
| Spin Loss (on hit) | 40 per collision |
| Spin Gain (pickup) | 120 per star collected |
| Move Force | 400 |

### Controls
| Input | Action |
|-------|--------|
| W / Arrow Up | Move up |
| S / Arrow Down | Move down |
| A / Arrow Left | Move left |
| D / Arrow Right | Move right |

No other inputs. No jump, no attack button. Collision IS the attack.

### Health System
- Spin = Health. There is no separate HP bar.
- Spin depletes passively every second (18/sec)
- Moving costs extra spin (2 per frame)
- Taking a hit costs 40 spin
- Reaching 0 spin = death = game over
- Only way to recover spin = collect gold star pickups (+120 each)

### Visual
- Shape: Diamond/rhombus polygon (4 points)
- Color: Blue `#3399FF`
- Rotates visually based on current spin speed (faster spin = faster rotation)
- Has a blue particle trail following it at all times
- On death: flashes red → fades to transparent → removed

### Physics (Godot RigidBody2D)
- Gravity Scale: 0 (top-down, no gravity)
- Linear Damp: 0.5 (natural slowdown)
- Angular Damp: 0.1
- Continuous CD: Cast Ray (no tunneling)
- Contact Monitor: ON, Max Contacts: 4

---

## 5. ENEMIES

### Identity
- Red diamond-shaped spinning tops
- AI controlled, chase the player

### Stats
| Stat | Value |
|------|-------|
| Starting Spin | 480 |
| Spin Decay (passive) | 12 per second |
| Spin Loss (on hit) | 50 per collision |
| Move Force | 220 |
| Chase Range | 400px |

### AI Behavior
- Simple chase AI: moves directly toward player if within 400px
- No pathfinding, no complex logic
- Does not avoid walls — bounces off naturally via physics
- Does not avoid other enemies — they collide with each other too
- When player is outside chase range: enemy drifts passively (still decaying spin)

### Spawning
- Wave 1: 2 enemies
- Wave N: N+1 enemies
- Spawn positions: random points inside arena, minimum 100px from center
- Never spawn on top of player

### Visual
- Shape: Same diamond as player
- Color: Red `#FF4040`
- Red particle trail
- Same death animation as player (flash red → fade)

### Physics
- Identical to player physics settings

---

## 6. PICKUPS

### Gold Star
- Shape: 5-pointed star polygon
- Color: Gold `#FFD916`
- Constantly rotates (360 degrees per 2 seconds, looping tween)
- Collected by player walking over it (Area2D overlap)
- On collect: scales up to 2x size briefly → disappears
- Effect: +120 spin to player
- No enemy interaction (enemies pass through pickups)

### Spawning Rules
- 3 stars spawn at wave start
- 1 new star spawns each time an enemy is killed
- Random position inside arena, minimum 50px from boundary
- Added to group `pickup` for easy cleanup between waves

---

## 7. WAVES

| Wave | Enemies | Starting Pickups |
|------|---------|-----------------|
| 1 | 2 | 3 |
| 2 | 3 | 3 |
| 3 | 4 | 3 |
| N | N+1 | 3 |

- Wave ends when all enemies reach 0 spin and die
- 2 second pause between waves
- All remaining pickups cleared between waves
- Player spin is NOT reset between waves (carries over — reward for efficiency)
- Wave number shown in UI, briefly flashes on wave transition

---

## 8. SCORING

| Event | Points |
|-------|--------|
| Kill enemy | 100 × current wave number |
| Wave 1 enemy kill | 100 pts |
| Wave 2 enemy kill | 200 pts |
| Wave 3 enemy kill | 300 pts |

- Score shown live in UI at all times
- Final score shown on Game Over screen
- No leaderboard (single session only)
- No time bonus, no style bonus (keep it simple)

---

## 9. UI / UX — FULL DETAIL

### HUD (during gameplay)

**Spin Bar**
- Type: ProgressBar (horizontal)
- Position: Bottom center of screen
- Size: 400px wide, 30px tall
- Min: 0, Max: 600
- Fills left to right
- Color changes dynamically:
  - Above 300: Green
  - 150–300: Yellow
  - Below 150: Red + subtle pulse animation
- Label above it: "SPIN" in small caps
- This is the most important UI element — always visible, always readable

**Score**
- Type: Label
- Position: Top center
- Text: `Score: 1200`
- Font: Large, bold, white
- Updates every frame

**Wave Indicator**
- Type: Label
- Position: Top center, below score
- Text: `Wave 3`
- Briefly scales up to 1.5x on new wave → shrinks back (tween animation)

**No minimap. No ability cooldowns. No inventory. Keep HUD minimal.**

### Screens

**Title Screen**
- Background: Same dark gradient as game
- Center: Game title `TOP VS TOP ARENA` in large stylized font
- Subtitle: `Spin or Die`
- Button: `PLAY` centered below title
- No settings, no credits on this screen (jam game)

**Game Over Screen**
- Appears as overlay (Panel node) on top of game
- Text: `GAME OVER`
- Shows: `Final Score: XXXX` and `Wave Reached: X`
- Button: `RESTART`
- Triggered when player spin hits 0

**Wave Clear Notification**
- Not a full screen — just a temporary Label in center of arena
- Text: `WAVE CLEAR!` → fades out after 1.5 seconds
- Next wave text: `WAVE 2 INCOMING` → fades out

---

## 10. JUICE & FEEL — EVERY EFFECT

These are non-negotiable for a jam game to feel good:

### Screen Shake
- **On player hit:** Small shake — 6 frames, offset ±8px
- **On player death:** Large shake — 10 frames, offset ±15px
- Implemented via Camera2D offset tween, resets to zero after

### Hit Flash
- Any top that takes collision damage flashes white for 0.05 seconds
- Immediately returns to its original color after

### Death Explosion
- On any top death: burst of 20 CPUParticles2D
- Lifetime: 0.5 seconds, velocity 100–200, no gravity
- Player death: blue particles
- Enemy death: red particles

### Score Popup
- When enemy dies: floating `+100` label at enemy position
- Tweens upward 60px and fades out over 0.6 seconds
- Color: Gold/white

### Pickup Collect Effect
- Star scales to 2x over 0.1 seconds then queue_free
- Play a chime sound

### Spin Bar Pulse
- When spin < 150: ProgressBar pulses (scale 1.0 → 1.05 → 1.0) on a loop
- Creates urgency without being annoying

### Trail Particles
- All tops have GPUParticles2D trails at all times
- Player: blue trail
- Enemy: red trail
- Trail intensity does NOT change with spin (keep it simple)

---

## 11. SOUND DESIGN

### Sound Effects Needed
| Event | Sound Type | Duration |
|-------|-----------|----------|
| Tops collide | Short dull thud | < 0.3s |
| Pickup collected | Bright ascending chime | < 0.5s |
| Player death | Descending wobble/spin-down | ~1s |
| Enemy death | Small pop/crack | < 0.3s |
| Low spin warning | Repeating low hum/buzz | Looping |
| Wave clear | Ascending 3-note jingle | ~0.5s |
| Wave start | Short drum hit | < 0.3s |

### Music
- 1 looping background track
- Style: Upbeat chiptune or electronic
- Tempo: Medium-fast (120–140 BPM)
- Volume: 40% (SFX should be clearly audible over it)

### Sound Implementation Notes
- Pitch-shift collision sounds randomly ±10% for variety: `pitch_scale = randf_range(0.9, 1.1)`
- Low spin warning is a looping AudioStreamPlayer that starts when spin < 150 and stops above it
- All SFX via AudioStreamPlayer nodes in Main scene

---

## 12. NODE STRUCTURE — COMPLETE

```
Main (Node2D) [group: "main"]
├── Arena (StaticBody2D)
│   ├── CollisionPolygon2D
│   └── Polygon2D
├── GameLayer (Node2D)
│   ├── PlayerTop (RigidBody2D) [spawned at runtime, group: "player"]
│   ├── EnemyTop x N (RigidBody2D) [spawned at runtime, group: "tops"]
│   └── SpinPickup x N (Area2D) [spawned at runtime, group: "pickup"]
├── UI (CanvasLayer)
│   ├── SpinBar (ProgressBar)
│   ├── SpinLabel (Label) — "SPIN"
│   ├── ScoreLabel (Label)
│   ├── WaveLabel (Label)
│   ├── WaveNotification (Label) — temporary, centered
│   └── GameOverScreen (Panel) [hidden by default]
│       ├── GameOverLabel (Label)
│       └── RestartButton (Button)
└── Camera2D [position: 640, 360]
    └── (no children)
```

---

## 13. SCENE FILES

| File | Type | Purpose |
|------|------|---------|
| `scenes/Main.tscn` | Node2D | Master scene, game manager |
| `scenes/PlayerTop.tscn` | RigidBody2D | Player character |
| `scenes/EnemyTop.tscn` | RigidBody2D | Enemy AI |
| `scenes/SpinPickup.tscn` | Area2D | Spin restore collectible |

---

## 14. SCRIPT FILES

| File | Attached To | Responsibility |
|------|------------|----------------|
| `scripts/Main.gd` | Main | Wave management, spawning, score, UI updates, screen shake |
| `scripts/PlayerTop.gd` | PlayerTop | Input, movement, spin decay, death, collision |
| `scripts/EnemyTop.gd` | EnemyTop | AI chase, spin decay, death, collision |
| `scripts/SpinPickup.gd` | SpinPickup | Rotation animation, collection detection, boost trigger |
| `scripts/Arena.gd` | Arena | Procedurally builds circular collision + visual |

---

## 15. SIGNALS (COMMUNICATION BETWEEN SCRIPTS)

| Signal | Emitted By | Connected To | Purpose |
|--------|-----------|--------------|---------|
| `player_died` | PlayerTop | Main | Trigger game over |
| `enemy_died` | EnemyTop | Main | Update score, check wave end |

---

## 16. GROUPS (NODE TAGGING)

| Group Name | Who's In It | Used For |
|------------|------------|----------|
| `player` | PlayerTop instance | Enemy AI targeting |
| `tops` | PlayerTop + all EnemyTops | Collision detection between tops |
| `pickup` | All SpinPickups | Cleanup between waves |
| `main` | Main node | Global access for screen shake calls |

---

## 17. PHYSICS INTERACTIONS MATRIX

| Object A | Object B | Result |
|----------|----------|--------|
| Player | Enemy | Both knocked back, both lose spin |
| Player | Arena wall | Player bounces off |
| Enemy | Enemy | Both knocked back, both lose spin |
| Enemy | Arena wall | Enemy bounces off |
| Player | Pickup | Player gains spin, pickup disappears |
| Enemy | Pickup | Nothing (enemies ignore pickups) |
| Pickup | Arena wall | Pickup is static, no interaction |

---

## 18. WHAT THIS GAME IS NOT

To avoid scope creep, these features are explicitly excluded:

- ❌ No power-ups other than spin boost
- ❌ No player abilities or attacks beyond movement
- ❌ No enemy types other than basic chaser
- ❌ No level progression or map changes
- ❌ No save system
- ❌ No multiplayer
- ❌ No mobile/touch controls
- ❌ No settings menu
- ❌ No unlockables

---

## 19. PROMPT INSTRUCTIONS FOR OTHER AI MODELS

When using this GDD with another AI model, start your prompt with:

```
You are helping me build a Godot 4 game called "Top vs Top Arena".
It is a top-down 2D physics arena brawler made in Godot 4 using GDScript.
The complete game design is defined below — do not suggest features,
mechanics, or systems outside of this document. Stay strictly within scope.
Ask me to clarify before adding anything new.

[PASTE THIS FULL DOCUMENT HERE]

My current task is: [DESCRIBE YOUR SPECIFIC TASK]
```

**Example tasks to append:**
- `"My current task is: write the complete PlayerTop.gd script"`
- `"My current task is: fix a bug where enemies don't detect the player"`
- `"My current task is: add the score popup label tween effect"`
- `"My current task is: help me style the SpinBar ProgressBar in Godot's theme editor"`

---

## 20. QUICK REFERENCE CHEAT SHEET

```
ARENA CENTER:     Vector2(640, 360)
ARENA RADIUS:     300px (collision), 260px (safe spawn zone)
CANVAS SIZE:      1280 x 720
PLAYER COLOR:     #3399FF (blue)
ENEMY COLOR:      #FF4040 (red)
PICKUP COLOR:     #FFD916 (gold)
BACKGROUND:       #0D0D1A to #1A0D2E (dark navy to dark purple)
PLAYER SPIN MAX:  600
PLAYER SPIN START:500
SPIN DECAY RATE:  18/sec passive + 2/frame while moving
SPIN PER HIT:     -40 player, -50 enemy
SPIN PER PICKUP:  +120
WAVE FORMULA:     enemies = wave_number + 1
SCORE FORMULA:    100 × wave_number per kill
GODOT VERSION:    Godot 4.x (GDScript)
```

---

This document is everything another AI model needs to help you build, debug, extend, or polish the game without going off track. Every mechanic, every number, every node, every script is defined here. Use the prompt template in Section 19 every time you start a new chat with another model.
