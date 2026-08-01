<div align="center">

# 📝 Passed Note Watch Face

**A Garmin watch face that looks like a note teenagers pass to each other in class.**

Written in [Monkey C](https://developer.garmin.com/connect-iq/monkey-c/) for Connect IQ.

[![License: MIT](https://img.shields.io/badge/License-MIT-1B3E9E.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Garmin%20Connect%20IQ-5AB6E6.svg)](https://developer.garmin.com/connect-iq/)
[![Devices](https://img.shields.io/badge/Devices-50%2B%20round%20watches-C83250.svg)](#-hardware--scaling)
[![Min API](https://img.shields.io/badge/Connect%20IQ-4.0.0%2B-9EC7E8.svg)](manifest.xml)

</div>

---

<table>
<tr>
<td width="55%" valign="top">

Passed Note turns your watch into a scrap of lined notebook filler paper —
light-blue rules, a red margin line, punch holes hugging the left curve — with
everything **handwritten in a different kid's handwriting**, in blue and black
ballpoint with the occasional red gel pen:

- 🗓️ **The date** — "sunday, jul 5" in neat black printing
- 🌤️ **The weather, doodled** — a dynamic pen-sketch icon (sun, clouds, rain,
  snow, or a storm cloud with red lightning) that matches the live conditions,
  the temperature beside it, and the day's condition word ("sorta sunny",
  "rainy", "storms!") in blue cursive underneath
- 🕒 **The time** — written HUGE in loopy blue script with an emphatic
  squiggle underline (pick your pen: blue, black, or red)
- 👟 **Steps** in a quick black scrawl, with your **heart rate** doodled in
  red beside a little heart
- 🔋 **Battery** in someone else's blue cursive next to your **Body Battery**
  ("energy: 87%")
- 🔥 **Calories** and your **notification count** ("3 msgs!") squeezed onto
  the last rule
- 📄 **Three papers** — white filler paper, a yellow legal pad, or the dark
  page: the same note on near-black paper, rewritten in gel pens
- 😴 **Burn-in-safe Always-On** — black page, just the time in dim ink,
  nudged each minute

Every line of handwriting sits ON the notebook rules, like the real thing.

</td>
<td width="45%" valign="top" align="center">

<img src="assets/screen_active.png" alt="Passed Note on notebook paper, 454×454 AMOLED panel" width="240" />

<img src="assets/screen_dark.png" alt="Passed Note on the dark page, written in gel pens" width="240" />

<sub><i>Live renders on a 454×454 AMOLED panel —<br/>notebook paper, and the dark page in gel pens</i></sub>

</td>
</tr>
</table>

---

## ✨ Features

| | |
|---|---|
| **Four real handwriting fonts** | The time, date, stats, and notes are each "written" by a different kid — Segoe Script, Segoe Print, and Ink Free, baked into per-resolution bitmap fonts. |
| **Dynamic weather doodle** | The icon is sketched in pen strokes and switches with the live conditions: sun, sun-behind-cloud, cloud, rain, snowflake, or a storm cloud with a red lightning bolt. |
| **Notebook paper, drawn procedurally** | Rules, margin, and punch holes are all drawn to scale on every panel size — no background bitmaps. |
| **Dark page** | The same note on near-black paper, written in gel pens — white, electric blue, and hot pink — with the printed rules and margin dimmed right down so the ink is the only bright thing. Pen strokes thicken by a pixel, the way gel ink lays down heavier than ballpoint. |
| **Settings** | Choose how big the time is written, which pen wrote it, and the paper style (white filler paper, a yellow legal pad, or the dark page). |
| **Write your own note** | The four rules below the time carry two fields each, and every one of the eight slots picks from sixteen metrics — steps, heart rate, calories, distance, floors, active minutes, step goal, Body Battery, stress, respiration, battery, battery days, notifications, alarms, altitude, or nothing at all. Empty a rule and it closes up; empty them all and the page is just the time. |
| **A pen per field** | Each slot also picks its own pen — blue or black ballpoint, or a red, green, or purple gel pen — so the note can be written in any mixture you like. Left on automatic a field keeps the pen its category has always used. Pens follow the paper: green is a green ballpoint on filler paper and a neon green gel pen on the dark page. |
| **Always-On mode** | On AMOLED watches the sleeping face is a black page with just the time in dim ink, shifted a little each minute to satisfy burn-in protection. The ink follows your chosen pen, and follows the gel pens when the dark page is selected. |
| **Graceful degradation** | Weather, Body Battery, and heart rate all hide cleanly when the device has no data — the note just gets shorter. |

## ⚙️ Settings

Configure from the Connect IQ store app / Garmin Connect mobile:

| Setting | Options | Default |
|---|---|---|
| **Time Size** | Normal · Large · Huge | Normal |
| **Time Pen** | 🖊 Blue · ✒ Black · ❤ Red · 🍏 Green · 🍇 Purple | Blue |
| **Paper** | 📄 Notebook paper · 📒 Yellow legal pad · 🌙 Dark (gel pens) | Notebook |
| **Show Date** | on / off | on |
| **Show Weather** | on / off | on |
| **Line 1–4 · left / right** | any of the sixteen fields below | see below |
| **Line 1–4 · left / right pen** | ✏ Automatic · 🖊 Blue · ✒ Black · ❤ Red · 🍏 Green · 🍇 Purple | Automatic |

### Fields

Each of the eight slots holds one of these, or `— nothing —`:

| | | |
|---|---|---|
| 👟 Steps | ❤ Heart rate | 🔋 Watch battery % |
| 🔥 Calories | 🔋 Body Battery | 📅 Watch battery days |
| 📏 Distance | 😬 Stress | 💬 Notifications |
| 🪜 Floors climbed | 💨 Respiration | ⏰ Alarms |
| ⏱ Active minutes | 🎯 Step goal % | ⛰ Altitude |

Out of the box they spell out the note the face has always written — steps +
pulse, calories, battery + notifications, then Body Battery.

**Layout.** The four lines take the notebook rules from the top down, so a line
with both slots empty closes up and the lines below move up a rule rather than
leaving a blank rule behind. A slot whose metric the watch can't measure behaves
the same way. The bottom rules are shorter than the ones near the middle: a pair
that won't fit is written in the smaller hand, and if it still won't fit the
right-hand field is left off — so put your longest fields on the upper lines.

**Pens.** `Automatic` keeps the pen that field's category has always used —
activity in black scrawl, pulse and notifications in red, watch and body numbers
in blue cursive — which is what makes the stock arrangement read as one kid's
handwriting. Pick a pen explicitly and it overrides that. Every pen themes with
the paper, so the same choice gives you a ballpoint on filler paper and a gel pen
on the dark page.

## 📱 Hardware & Scaling

Targets **Connect IQ 4.0+ round watches** — Forerunner, fenix / epix / enduro,
Venu / vivoactive, AMOLED Instinct, and the Approach / Descent / D2 / MARQ
specialty families. The layout is computed relative to the screen size, and
`tools/gen_fonts.py` bakes a correctly-sized handwriting font set for every
distinct panel resolution (454 / 416 / 390 / 360 / 280 / 260 / 240 / 218);
`monkey.jungle` maps each product to its set. Monochrome MIP Instincts are not
targeted — white paper with blue and black ink needs a colour display.

## 🔨 Building

```powershell
# Compile for a specific device (defaults to fenix847mm / 454x454)
.\build.ps1 -Device fenix847mm

# Compile and launch in the simulator
.\build.ps1 -Run

# Package a store-ready .iq bundle (all products in the manifest)
.\build.ps1 -Export
```

On first run, `build.ps1` writes a `build_config.json` (git-ignored) with your
local `JavaHome` and `SdkDir` paths — edit it to match your machine. See
[CONTRIBUTING.md](CONTRIBUTING.md) for the full development setup, including
regenerating the handwriting fonts.

## 📄 License

[MIT](LICENSE) — the Segoe Script, Segoe Print, and Ink Free typefaces are
Microsoft system fonts; the baked bitmap glyphs are included for building the
face.
