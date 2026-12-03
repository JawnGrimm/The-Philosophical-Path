# The Philosophical Path — Canonical Design Record

This file is the authoritative reference for settled design and architecture decisions. Existing scenes or temporary code do not override this record.

## 1. Core Identity

- **Title:** The Philosophical Path
- **Engine:** Godot 4.7.x (GDScript, 2D top-down exploration)
- **Genre & Tone:** Cozy exploration, serious philosophy, absurd situations, dark comedy.
- **Protagonist:** An ordinary contemporary outsider starting fresh. No prophecy, no chosen-one destiny, no combat, no XP stats, no answer key.
- **Core Goal:** Explore the world and the Seven Domains, earn each Domain's invitation/approval by engaging with its encounters, attend the **Grand Symposium**, and afterward return to the real world to live life—with an open invitation to come back anytime.

## 2. World Architecture (Three Distinct Map Types)

1. **The Hub (`TheSevenfold.tscn`)**
   - Separate self-contained map: Arrival Platform, central seven-sided travel plaza, fountain, services (Newcomer Kiosk, rail gates), **a door to The World**, and **train connections to the 7 Domains**.
   - Not fused onto The World's map. Not where the Thinkers live.
2. **The World (`TheWorld.tscn`)**
   - Separate explorable map entered by **walking through a door from The Sevenfold**.
   - Houses ordinary settlements and wilderness (e.g., Millbrook Countryside, Orchard & Pier, Wayside Inn, Sisyphus's Hill), ordinary inhabitants, characters from philosophical writings, and traveling Thinkers.
3. **The Seven Domains (7 Separate Level Scenes)**
   - Separate levels reached by **train from The Sevenfold**:
     1. Ethics
     2. Epistemology
     3. Metaphysics
     4. Political Philosophy
     5. Philosophy of Mind
     6. Aesthetics
     7. Logic & Philosophy of Science
   - **Thinkers live in the Domains and are free to travel.**

## 3. Core Mechanics & Rules

- **Travel Journal (6 Tabs + Inside Cover):**
  - Inside cover: 7 blank Symposium Seals (earned via full Domain approval, never from a single encounter).
  - Tabs: `Map & Places` (no live GPS dot), `People`, `Experiences`, `Discoveries & Oddities`, `Loose Ends`, `Reflections` (7 Domain Compasses, up to 2 axes each).
- **Ethics Compass Axes:**
  - X: `Consequence` (-1) ↔ `Principle` (+1)
  - Y: `Self-Cultivation` (-1) ↔ `Selfless Obligation` (+1)
- **Encounter Replay & Abstention:**
  - First completion locks story outcome, neighborhood consequences, and one-time rewards.
  - Replays are non-canonical reconstructions: repeating the same choice preserves the contribution; choosing a different substantive stance replaces that encounter's contribution; abstaining (`refused`) adds nothing on first run and preserves existing commitments on replay.
  - Compass updates commit after exiting the encounter, never mid-dialogue.
- **Sisyphus Attraction:**
  - Active pushing/mashing counts completed whole seconds only (`int(floor(elapsed))`), with no visible timer.
  - Player can stop anytime; only the raw integer appears (no label, trophy, or philosophical scoring). Repeatable anytime.
- **Economy & Time:**
  - Starting state: `20 coins`, empty satchel, Travel Journal + 1 free round-trip Ethics Pass (`issued` → `outbound_used` → `exhausted`, then `5 coins` per trip).
  - Sleeping at an inn advances `day_count`; broke players (`coins < 10`) can trade a chore for lodging (zero debt/soft-lock).
  - Authored NPC schedules and world flags drive persistence (no giant social simulation).
