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
| **Settings** | Choose how big the time is written, which pen wrote it (blue / black / red), and the paper style (white filler paper, a yellow legal pad, or the dark page). |
| **Every field is optional** | Date, weather, steps, heart rate, calories, battery, notifications, and Body Battery each have their own on/off switch. Hiding one closes the gap — the lines below move up a rule — so you never get a blank rule mid-note. Turn them all off and the page is just the time. |
| **Always-On mode** | On AMOLED watches the sleeping face is a black page with just the time in dim ink, shifted a little each minute to satisfy burn-in protection. The ink follows your chosen pen, and follows the gel pens when the dark page is selected. |
| **Graceful degradation** | Weather, Body Battery, and heart rate all hide cleanly when the device has no data — the note just gets shorter. |

## ⚙️ Settings

Configure from the Connect IQ store app / Garmin Connect mobile:

| Setting | Options | Default |
|---|---|---|
| **Time Size** | Normal · Large · Huge | Normal |
| **Time Pen** | 🖊 Blue ballpoint · ✒ Black ballpoint · ❤ Red gel pen | Blue |
| **Paper** | 📄 Notebook paper · 📒 Yellow legal pad · 🌙 Dark (gel pens) | Notebook |
| **Show Date** | on / off | on |
| **Show Weather** | on / off | on |
| **Show Steps** | on / off | on |
| **Show Heart Rate** | on / off | on |
| **Show Calories** | on / off | on |
| **Show Battery** | on / off | on |
| **Show Notifications** | on / off | on |
| **Show Body Battery** | on / off | on |

The four lines below the time (steps + pulse, calories, battery + notifications,
Body Battery) take the notebook rules from the top down, so switching a field
off moves the ones below it up a rule rather than leaving a blank rule behind.
Steps and heart rate share a rule, as do battery and notifications; turn off
either half and the other centers on the rule by itself.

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
