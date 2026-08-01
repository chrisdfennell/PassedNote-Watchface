# Changelog

All notable changes to Passed Note are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project aims to
follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.4.0] - 2026-08-01

### Added
- **Pick what the note says.** The four rules below the time now carry two
  configurable slots each, and every one of the eight picks from sixteen
  metrics: steps, heart rate, calories, **distance**, **floors climbed**,
  **active minutes**, **step goal %**, Body Battery, **stress**,
  **respiration**, battery %, **battery days**, notifications, **alarms**,
  **altitude**, or nothing. A slot the watch can't measure behaves as empty.
- **A pen for every field.** Each slot also chooses its own pen, so the note can
  be written in any mixture you like. Left on `Automatic` a field keeps the pen
  its category has always used, which is what makes the stock arrangement read
  as one kid's handwriting.
- **Two more pens** — green and purple — available to the fields and to the
  **Time Pen**. Like the existing three they follow the paper: a ballpoint on
  filler paper, a neon gel pen on the dark page, and a dimmed version on the
  AMOLED always-on screen.

### Fixed
- **Handwriting sits on the rules again on every panel.** Text baselines were
  scaled from 454-base coordinates while the rules themselves were drawn at
  multiples of the scaled rule spacing. The two agree only on a 454px screen;
  everywhere else integer division rounded them apart and the writing drifted
  off its rule, by up to 7px at the bottom of a 390px panel. Baselines are now
  derived from the same grid the rules are drawn on.
- **Tall and tailed letters are no longer clipped.** Ink Free draws its
  ascenders and descenders outside the nominal font metrics, so `gen_fonts.py`
  emitted glyphs with negative `yoffset` and Connect IQ clipped whatever fell
  outside the line box — shaving the top off letters like the `f` in "floors"
  and the tail off the `g` in "energy". The generator now gives the line box
  enough headroom for the actual ink and shifts the glyphs to match. Only the
  body font was affected; the atlases are unchanged, and `ASC_BODY` moves to
  0.707 to match the new metrics.

### Changed
- The `Show Steps` / `Show Heart Rate` / `Show Calories` / `Show Battery` /
  `Show Notifications` / `Show Body Battery` toggles from 1.3.0 are **replaced**
  by the `— nothing —` option on each slot, which does the same job with more
  control. `Show Date` and `Show Weather` stay, since those sit on their own
  rules above the time. Anyone who had customized the 1.3.0 toggles gets the
  default arrangement back.
- A pair of fields that won't fit a rule is written in the smaller hand, and if
  it still won't fit the right-hand field is left off rather than written as an
  unreadable bare value.

## [1.3.0] - 2026-08-01

### Added
- **Every field can be hidden.** Six new toggles join the existing weather and
  heart-rate ones — **Show Date**, **Show Steps**, **Show Calories**, **Show
  Battery**, **Show Notifications**, and **Show Body Battery** — so the note can
  be pared back to whatever you want on it, down to just the time.

### Changed
- The four lines below the time now **take the notebook rules from the top
  down** instead of each being pinned to a fixed rule, so hiding a field closes
  the gap rather than leaving a blank rule in the middle of the note. Lines only
  ever move up, so nothing lands on the short last rule that wasn't already
  headed there.
- Steps and heart rate share a rule, as do battery and notifications. With
  either half switched off, the other is **centered on the rule by itself**
  rather than sitting where the pair used to start.

## [1.2.0] - 2026-07-30

### Added
- **Dark page** — a third **Paper** option: the same note on near-black paper,
  written in gel pens (white, electric blue, hot pink) with the printed rules
  and margin dimmed so the ink is the only bright thing on the page. Pen
  strokes (the time's squiggle, the weather doodle) thicken by a pixel to match
  how gel ink lays down heavier than ballpoint. All drawing now goes through an
  active-theme palette rather than the fixed ink constants.
- On AMOLED watches the **always-on page follows the gel palette** when the dark
  paper is selected — the same hues taken down to the brightness of the existing
  always-on inks, so the gel look survives without weakening burn-in protection.

## [1.1.0] - 2026-07-20

### Added
- **Time Size setting** (Normal / Large / Huge): write the time bigger on the
  page. Sizes are tuned so the centered time still clears the middle punch hole
  on every panel, so all three holes stay. `tools/gen_fonts.py` bakes two extra
  digit-only time fonts per resolution; the face loads only the selected one.

## [1.0.3] - 2026-07-05

### Fixed
- **Legal pad setting reliably applies**: property reads now also accept Long
  values from the settings editor (previously such values were silently
  discarded and the paper stayed white). Note for simulator testing: the sim
  saves chosen settings per app and they override the shipped defaults.

### Changed
- The legal pad is properly **yellow** now (deeper legal-pad tone instead of
  the old pale cream).

## [1.0.2] - 2026-07-05

The layout settles down.

### Changed
- **One thought per line**: below the time everything is centered and grouped
  by category — steps with the pulse doodled beside them, calories, battery
  (with the phone's message count jotted in red beside it), and Body Battery
  on the short last rule. Weather keeps its two lines: doodled icon +
  temperature, condition word underneath.
- Every line now fits its rule at any realistic value — nothing can reach the
  round edge or the punch holes.
- Refreshed the store artwork (icon / cover / hero) to match the final layout.

## [1.0.1] - 2026-07-05

Layout and settings fixes from the first day on the wrist.

### Fixed
- **Calories clipped at the bottom curve**: the data lines below the time moved
  up one rule, so the last line no longer sits where the round screen is too
  narrow for a real calorie count.
- **Battery overlapping the bottom punch hole**: the battery line now starts at
  the red margin instead of being centered into the hole.
- **Body Battery clipped at the right edge**: "energy" moved down beside the
  calories, centered on a wide rule; the notification count got the narrow
  last rule to itself.
- **Settings robustness**: property reads now tolerate numbers arriving as
  strings/booleans from the settings editor (paper style / time pen could
  fail to apply).

## [1.0.0] - 2026-07-05

Initial release. 📝

### Added
- Lined notebook filler paper drawn procedurally — light-blue rules, red margin
  line, and punch holes hugging the left curve of the screen.
- Four handwriting fonts (Segoe Script, Segoe Script Bold, Segoe Print Bold,
  Ink Free) baked into per-resolution bitmap font sets by `tools/gen_fonts.py`,
  with every line of writing sitting on the notebook rules.
- The date in neat black printing; the time written huge in loopy script with a
  squiggle underline.
- Doodled dynamic weather between the date and the time: a pen-sketch icon that
  matches the live conditions (sun / partly / cloud / rain / snow / storm with
  red lightning), the temperature, and the condition word in blue cursive.
- Steps in black scrawl with the heart rate doodled in red beside a little
  heart; device battery in blue cursive next to Body Battery ("energy: 87%");
  calories and the phone notification count on the last rule.
- Settings: time pen colour (blue / black / red), paper style (white filler
  paper / yellow legal pad), and toggles for the weather block and heart rate.
- Burn-in-safe AMOLED Always-On mode — black page, dim ink time, nudged each
  minute.
- Broad round-watch device support (50+ products across 8 panel resolutions).
