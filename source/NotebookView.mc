import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.ActivityMonitor;
import Toybox.Activity;
import Toybox.Math;
import Toybox.Weather;
import Toybox.SensorHistory;
import Toybox.Application;

//
// Passed Note - a watch face that looks like a note teenagers pass to each
// other in class.
//
//   - Background: lined notebook filler paper - warm white, light-blue rules,
//     a red margin line, and three punch holes hugging the left curve.
//   - Every element is "written" in a different kid's handwriting, in blue or
//     black ballpoint (bitmap fonts baked from Segoe Script, Segoe Print, and
//     Ink Free by tools/gen_fonts.py):
//       date  "friday, jul 4"                     neat printing, black pen
//       wx    doodled dynamic icon + "74°", condition word on the rule below
//       time  big loopy script, blue pen, with a squiggle underline
//   - Below the time are four rules with two slots each, left and right. Each
//     slot is set in the settings and can hold any of the metrics in the
//     catalog below (or nothing). Out of the box they spell the note the face
//     has always written:
//       activity  "steps: 8,432 ♥80" then "cals: 1,850"   black scrawl
//       power     "batt: 82%" + "3 msgs!" in red, then "energy: 87%" on the
//                 short last rule                          blue cursive
//
// Each slot also picks its own pen from the pencil case - blue or black
// ballpoint, or a red, green, or purple gel pen - so you can write the note in
// any mixture you like. Left on automatic a field keeps the pen its category
// has always used, which is what makes the stock arrangement look like one
// kid's handwriting. Pens follow the paper, so green is a green ballpoint on
// filler paper and a neon green gel pen on the dark page.
//
// A rule with both slots empty is skipped and the rules below move up, so an
// empty slot closes the gap rather than leaving a blank rule mid-note; empty
// every slot and the page is just the time.
//
// Text baselines sit ON the notebook rules (like real handwriting) using the
// per-font ascent ratios measured from the generated .fnt metrics.
//
// Everything scales relative to dc.getWidth()/getHeight() from a 454x454 base;
// monkey.jungle supplies correctly-sized fonts per panel.
//
// The Paper setting picks the page: white filler paper, a yellow legal pad, or
// the dark page - the same note on black paper, written in gel pens (white,
// blue, pink) with the rules and margin dimmed to match.
//
// AMOLED Always-On: burn-in-safe minimal page - black screen, just the time
// in dim ink, shifted a little each minute. The ink follows the chosen pen,
// and on the dark page it follows the gel pens.
//
class NotebookView extends WatchUi.WatchFace {

    // --- Screen geometry (resolved in onLayout) ---
    private var mWidth as Number = 0;
    private var mHeight as Number = 0;
    private var mCenterX as Number = 0;
    private var mCenterY as Number = 0;

    // --- State ---
    private var mIsSleep as Boolean = false;
    private var mBurnIn as Boolean = false;   // device requires burn-in protection (AMOLED)

    // --- Fonts (loaded in onLayout) ---
    private var mFontTime as Graphics.FontType or Null = null;
    private var mFontDate as Graphics.FontType or Null = null;
    private var mFontBody as Graphics.FontType or Null = null;
    private var mFontSmall as Graphics.FontType or Null = null;

    // Baseline position as a fraction of font height (ascent/lineHeight from the
    // generated .fnt files) so handwriting sits on the notebook rules.
    private const ASC_TIME  = 0.687;
    private const ASC_DATE  = 0.717;
    private const ASC_BODY  = 0.707;
    private const ASC_SMALL = 0.689;

    // --- Palette ------------------------------------------------------------
    private const C_PAPER      = 0xFCFAF0;  // warm filler-paper white
    private const C_RULE       = 0x9EC7E8;  // light blue rules
    private const C_MARGIN     = 0xE87878;  // red margin line
    private const C_HOLE_RIM   = 0xC8C4B4;  // punched-hole rim shadow
    private const C_INK_BLUE   = 0x1B3E9E;  // blue ballpoint
    private const C_INK_BLACK  = 0x282830;  // black ballpoint (soft, not pure black)
    private const C_INK_RED    = 0xC83250;  // red gel pen (doodles, heart rate)
    private const C_INK_GREEN  = 0x2E7D4F;  // green gel pen
    private const C_INK_PURPLE = 0x7B4BA8;  // purple gel pen
    private const C_AOD_INK    = 0x3A4A78;  // dim blue for always-on

    // Yellow legal pad variant (PaperStyle 1).
    private const C_PAPER_LEGAL    = 0xF6DE7A;
    private const C_HOLE_RIM_LEGAL = 0xB0A05C;

    // Dark variant (PaperStyle 2): the same note, but on black paper written
    // with gel pens - the ink has to invert too, or nothing is legible.
    // Gel ink on black is near-neon and almost fully saturated, so these run
    // much hotter than the ballpoint palette; the page and its printed lines
    // drop back correspondingly so the ink is the only bright thing.
    private const C_PAPER_DARK    = 0x080810;  // near-black paper
    private const C_RULE_DARK     = 0x1E2C3C;  // rules barely there
    private const C_MARGIN_DARK   = 0x6A2434;  // margin printed, not written
    private const C_HOLE_RIM_DARK = 0x3C3C44;  // rim catches light against black
    private const C_INK_BLUE_DK   = 0x30D8FF;  // electric blue gel pen
    private const C_INK_BLACK_DK  = 0xFFFFFF;  // white gel pen (stands in for black)
    private const C_INK_RED_DK    = 0xFF3C8C;  // hot pink gel pen
    private const C_INK_GREEN_DK  = 0x3CFF9E;  // neon green gel pen
    private const C_INK_PURPLE_DK = 0xB86CFF;  // bright purple gel pen

    // Gel pens turned right down for always-on. Same hues as above, taken to
    // roughly the brightness of the ballpoint always-on inks - the gel look
    // survives the dimming because the hues stay saturated.
    private const C_AOD_BLUE_GEL   = 0x1A6E82;
    private const C_AOD_WHITE_GEL  = 0x70707A;
    private const C_AOD_PINK_GEL   = 0x82244A;
    private const C_AOD_GREEN_GEL  = 0x1E7A4E;
    private const C_AOD_PURPLE_GEL = 0x5A3288;

    // The same five pens dimmed for always-on on the two light papers.
    private const C_AOD_BLACK   = 0x505058;
    private const C_AOD_RED     = 0x703040;
    private const C_AOD_GREEN   = 0x2E5A42;
    private const C_AOD_PURPLE  = 0x50386E;

    // Rule spacing on the 454 base grid.
    private const RULE_SPACING = 38;

    // --- Settings (see resources/settings) ---
    private var mTimeInk as Number = 0;         // 0=blue 1=black 2=red
    private var mPaperStyle as Number = 0;      // 0=white filler 1=yellow legal 2=dark
    private var mTimeSize as Number = 0;        // 0=normal 1=large 2=huge

    // The date and the weather sit on their own rules above the time, so they
    // stay simple on/off. Everything below the time is a slot (see mFields).
    private var mShowDate as Boolean = true;
    private var mShowWeather as Boolean = true;

    // --- Metric catalog -----------------------------------------------------
    // What can be written in a slot. These ids are the values stored in the
    // settings, so they must never be renumbered - only appended to.
    private const M_NONE     = 0;
    private const M_STEPS    = 1;
    private const M_CALS     = 2;
    private const M_DIST     = 3;
    private const M_FLOORS   = 4;
    private const M_ACTIVE   = 5;
    private const M_GOAL     = 6;
    private const M_HR       = 7;
    private const M_ENERGY   = 8;
    private const M_STRESS   = 9;
    private const M_BREATH   = 10;
    private const M_BATT     = 11;
    private const M_BATTDAYS = 12;
    private const M_MSGS     = 13;
    private const M_ALARMS   = 14;
    private const M_ALT      = 15;
    private const M_LAST     = 15;   // highest valid id, for clamping

    // The four rules below the time carry two slots each, left and right, in
    // the order [rule1 left, rule1 right, rule2 left, ...]. The defaults spell
    // out the note the face has always written.
    private var mFields as Array<Number> =
        [M_STEPS, M_HR, M_CALS, M_NONE, M_BATT, M_MSGS, M_ENERGY, M_NONE] as Array<Number>;

    private const FIELD_KEYS = ["Field1L", "Field1R", "Field2L", "Field2R",
                                "Field3L", "Field3R", "Field4L", "Field4R"] as Array<String>;

    // --- Pens ---------------------------------------------------------------
    // The pencil case. Every pen themes with the paper, so picking "green"
    // gets the green ballpoint on filler paper and the neon green gel pen on
    // the dark page. PEN_AUTO leaves the field with its category's pen, which
    // is what keeps the stock arrangement looking hand-written by one kid.
    private const PEN_AUTO   = 0;
    private const PEN_BLUE   = 1;
    private const PEN_BLACK  = 2;
    private const PEN_RED    = 3;
    private const PEN_GREEN  = 4;
    private const PEN_PURPLE = 5;
    private const PEN_LAST   = 5;

    // One pen per slot, same order as mFields.
    private var mPens as Array<Number> =
        [PEN_AUTO, PEN_AUTO, PEN_AUTO, PEN_AUTO,
         PEN_AUTO, PEN_AUTO, PEN_AUTO, PEN_AUTO] as Array<Number>;

    private const PEN_KEYS = ["Pen1L", "Pen1R", "Pen2L", "Pen2R",
                              "Pen3L", "Pen3R", "Pen4L", "Pen4R"] as Array<String>;

    // --- Active theme -------------------------------------------------------
    // The paper and the three pens for the chosen PaperStyle. Everything draws
    // through these, so the dark page is the same note in different ink.
    private var mPaper as Number = C_PAPER;
    private var mRule as Number = C_RULE;
    private var mMargin as Number = C_MARGIN;
    private var mHoleRim as Number = C_HOLE_RIM;
    private var mInkBlue as Number = C_INK_BLUE;
    private var mInkBlack as Number = C_INK_BLACK;
    private var mInkRed as Number = C_INK_RED;
    private var mInkGreen as Number = C_INK_GREEN;
    private var mInkPurple as Number = C_INK_PURPLE;

    // The time size actually loaded into mFontTime, so applyTimeFont() only hits
    // loadResource when the setting really changed (it can fire from onUpdate).
    private var mLoadedTimeSize as Number = -1;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    // Read user settings; safe to call any time.
    function loadSettings() as Void {
        try {
            if (Application has :Properties) {
                mTimeInk = propNum("TimeInk", mTimeInk);
                mPaperStyle = propNum("PaperStyle", mPaperStyle);
                mTimeSize = propNum("TimeSize", mTimeSize);
                mShowDate = propBool("ShowDate", mShowDate);
                mShowWeather = propBool("ShowWeather", mShowWeather);
                for (var i = 0; i < FIELD_KEYS.size(); i++) {
                    var v = propNum(FIELD_KEYS[i], mFields[i]);
                    // An id from a newer version than this one would draw
                    // nothing; leave the slot as it was rather than blanking it.
                    if (v >= M_NONE && v <= M_LAST) { mFields[i] = v; }
                    var p = propNum(PEN_KEYS[i], mPens[i]);
                    if (p >= PEN_AUTO && p <= PEN_LAST) { mPens[i] = p; }
                }
            }
        } catch (e) {
            // keep defaults
        }
        if (mTimeInk < 0 || mTimeInk > PEN_LAST - 1) { mTimeInk = 0; }
        if (mPaperStyle < 0 || mPaperStyle > 2) { mPaperStyle = 0; }
        if (mTimeSize < 0 || mTimeSize > 2) { mTimeSize = 0; }
        applyTheme();
        // Swap the time font now if the panel is known (onSettingsChanged path);
        // before onLayout, applyTimeFont() runs there instead.
        if (mWidth != 0) { applyTimeFont(); }
    }

    // Point the drawing colors at the palette for the chosen paper. Only the
    // dark page changes the pens; the two light papers share one ink set.
    private function applyTheme() as Void {
        if (mPaperStyle == 2) {
            mPaper = C_PAPER_DARK;
            mRule = C_RULE_DARK;
            mMargin = C_MARGIN_DARK;
            mHoleRim = C_HOLE_RIM_DARK;
            mInkBlue = C_INK_BLUE_DK;
            mInkBlack = C_INK_BLACK_DK;
            mInkRed = C_INK_RED_DK;
            mInkGreen = C_INK_GREEN_DK;
            mInkPurple = C_INK_PURPLE_DK;
            return;
        }
        mPaper = (mPaperStyle == 1) ? C_PAPER_LEGAL : C_PAPER;
        mRule = C_RULE;
        mMargin = C_MARGIN;
        mHoleRim = (mPaperStyle == 1) ? C_HOLE_RIM_LEGAL : C_HOLE_RIM;
        mInkBlue = C_INK_BLUE;
        mInkBlack = C_INK_BLACK;
        mInkRed = C_INK_RED;
        mInkGreen = C_INK_GREEN;
        mInkPurple = C_INK_PURPLE;
    }

    // Gel ink lays down a heavier, opaque line than ballpoint. Strokes that are
    // written with a pen (the squiggle, the doodles) thicken up on the dark
    // page; the printed rules and margin stay as thin as they are on paper.
    private function inkPen(w as Number) as Number {
        return (mPaperStyle == 2) ? w + 1 : w;
    }

    // Load only the time font the TimeSize setting asks for (normal / large /
    // huge), so a single, correctly-sized atlas is resident at a time - matters
    // on memory-tight MIP panels. No-op when the right size is already loaded.
    private function applyTimeFont() as Void {
        if (mLoadedTimeSize == mTimeSize && mFontTime != null) { return; }
        var rez = Rez.Fonts.NoteTime;
        if (mTimeSize == 1) { rez = Rez.Fonts.NoteTimeLg; }
        else if (mTimeSize == 2) { rez = Rez.Fonts.NoteTimeXl; }
        mFontTime = WatchUi.loadResource(rez) as Graphics.FontType;
        mLoadedTimeSize = mTimeSize;
    }

    // Property readers tolerant of the value type the settings editor hands
    // back (numbers can arrive as strings, booleans as 0/1).
    private function propNum(id as String, dflt as Number) as Number {
        var v = Application.Properties.getValue(id);
        if (v instanceof Lang.Number) { return v; }
        if (v instanceof Lang.Long) { return (v as Long).toNumber(); }
        if (v instanceof Lang.Float) { return v.toNumber(); }
        if (v instanceof Lang.Double) { return (v as Double).toNumber(); }
        if (v instanceof Lang.String) {
            var n = (v as String).toNumber();
            if (n != null) { return n; }
        }
        if (v instanceof Lang.Boolean) { return (v as Boolean) ? 1 : 0; }
        return dflt;
    }

    private function propBool(id as String, dflt as Boolean) as Boolean {
        var v = Application.Properties.getValue(id);
        if (v instanceof Lang.Boolean) { return v; }
        if (v instanceof Lang.Number) { return (v as Number) != 0; }
        return dflt;
    }

    // The ink a pen lays down on the paper in use. PEN_AUTO has no colour of
    // its own - callers resolve it before asking.
    private function penColor(pen as Number) as Number {
        if (pen == PEN_BLACK)  { return mInkBlack; }
        if (pen == PEN_RED)    { return mInkRed; }
        if (pen == PEN_GREEN)  { return mInkGreen; }
        if (pen == PEN_PURPLE) { return mInkPurple; }
        return mInkBlue;
    }

    // The pen a field is written with: whatever its slot was set to, or the
    // pen its category has always used when the slot is left on automatic.
    private function fieldInk(id as Number, pen as Number) as Number {
        return (pen == PEN_AUTO) ? metricInk(id) : penColor(pen);
    }

    // The pen chosen for the big time. TimeInk predates the pen catalog, so it
    // numbers from zero: 0=blue 1=black 2=red 3=green 4=purple.
    private function timeInkColor() as Number {
        return penColor(mTimeInk + 1);
    }

    // The always-on page is black either way, so it's already the dark note -
    // on dark paper the ink follows the gel pens instead of the ballpoints.
    // Both sets stay heavily dimmed: always-on runs for hours on the same
    // pixels, and burn-in protection is the whole point of this page.
    private function aodInkColor() as Number {
        if (mPaperStyle == 2) {
            if (mTimeInk == 1) { return C_AOD_WHITE_GEL; }
            if (mTimeInk == 2) { return C_AOD_PINK_GEL; }
            if (mTimeInk == 3) { return C_AOD_GREEN_GEL; }
            if (mTimeInk == 4) { return C_AOD_PURPLE_GEL; }
            return C_AOD_BLUE_GEL;
        }
        if (mTimeInk == 1) { return C_AOD_BLACK; }
        if (mTimeInk == 2) { return C_AOD_RED; }
        if (mTimeInk == 3) { return C_AOD_GREEN; }
        if (mTimeInk == 4) { return C_AOD_PURPLE; }
        return C_AOD_INK;
    }

    function onLayout(dc as Dc) as Void {
        mWidth = dc.getWidth();
        mHeight = dc.getHeight();
        mCenterX = mWidth / 2;
        mCenterY = mHeight / 2;

        var settings = System.getDeviceSettings();
        mBurnIn = (settings has :requiresBurnInProtection) && settings.requiresBurnInProtection;

        applyTimeFont();
        mFontDate = WatchUi.loadResource(Rez.Fonts.NoteDate) as Graphics.FontType;
        mFontBody = WatchUi.loadResource(Rez.Fonts.NoteBody) as Graphics.FontType;
        mFontSmall = WatchUi.loadResource(Rez.Fonts.NoteSmall) as Graphics.FontType;
    }

    function onShow() as Void {
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
        mIsSleep = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        mIsSleep = true;
        WatchUi.requestUpdate();
    }

    // Scale a 454-base coordinate to this panel.
    private function s(v as Number) as Number {
        return v * mWidth / 454;
    }

    // The y of notebook rule k, exactly where drawPaper() drew it.
    //
    // These have to be derived from the rule spacing rather than scaled from a
    // 454-base coordinate: s(304) and 8 * s(38) agree on the 454 base, but
    // anywhere else the integer division rounds each one separately and they
    // drift apart - by 7px at the bottom of a 390px panel, which is enough to
    // lift the handwriting clean off its rule.
    private function ruleY(k as Number) as Number {
        return k * s(RULE_SPACING);
    }

    function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        if (mIsSleep && mBurnIn) {
            drawAlwaysOn(dc);
            return;
        }

        drawPaper(dc);
        drawNote(dc);
    }

    // ------------------------------------------------------------------ paper

    // Lined filler paper: warm white, blue rules, red margin, punch holes.
    private function drawPaper(dc as Dc) as Void {
        dc.setColor(mPaper, mPaper);
        dc.clear();

        // Blue rules across the page.
        dc.setColor(mRule, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(mWidth > 300 ? 2 : 1);
        var spacing = s(RULE_SPACING);
        var y = spacing;
        while (y < mHeight) {
            dc.drawLine(0, y, mWidth, y);
            y += spacing;
        }

        // Red margin line.
        dc.setColor(mMargin, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(mWidth > 300 ? 2 : 1);
        var mx = s(96);
        dc.drawLine(mx, 0, mx, mHeight);

        // Three punch holes following the left curve of the screen.
        var r = mCenterX;
        var holeR = s(12);
        var inset = s(30);
        var dys = [-s(114), 0, s(114)] as Array<Number>;
        for (var i = 0; i < 3; i++) {
            var dy = dys[i];
            var chord = chordHalf(r, dy);
            var hx = mCenterX - chord + inset;
            var hy = mCenterY + dy;
            // On black paper the punched hole can't be darker than the page,
            // so it reads purely off the lighter rim.
            dc.setColor(mPaperStyle == 2 ? 0x000000 : 0x181818, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(hx, hy, holeR);
            dc.setColor(mHoleRim, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(mWidth > 300 ? 2 : 1);
            dc.drawCircle(hx, hy, holeR);
        }
        dc.setPenWidth(1);
    }

    // ------------------------------------------------------------------- note

    private function drawNote(dc as Dc) as Void {
        var clock = System.getClockTime();
        var is24 = System.getDeviceSettings().is24Hour;
        var hour = clock.hour;
        if (!is24) {
            hour = hour % 12;
            if (hour == 0) { hour = 12; }
        }
        var timeStr = hour.toString() + ":" + clock.min.format("%02d");

        // Date line, rule 2: neat printing in black pen. "friday, jul 4"
        if (mShowDate) {
            var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            var days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"] as Array<String>;
            var months = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"] as Array<String>;
            var dateStr = days[(today.day_of_week as Number) - 1] + ", " +
                          months[(today.month as Number) - 1] + " " + today.day;
            writeOn(dc, mFontDate, ASC_DATE, dateStr, mCenterX, ruleY(2), Graphics.TEXT_JUSTIFY_CENTER, mInkBlack);
        }

        // Weather on the two rules between the date and the time: doodled
        // icon + temperature, then the day's condition word.
        if (mShowWeather) {
            drawWeather(dc, ruleY(3), ruleY(4));
        }

        // The time, written HUGE in the chosen pen, with an emphatic squiggle
        // underline. The baseline stays on its notebook rule (rule 7); the Large
        // and Huge sizes grow upward into the space above, so everything else
        // stays put on its own rule. The squiggle tracks the actual time width
        // so it underlines the whole thing at every size.
        var ink = timeInkColor();
        writeOn(dc, mFontTime, ASC_TIME, timeStr, mCenterX, ruleY(7), Graphics.TEXT_JUSTIFY_CENTER, ink);
        var halfW = dc.getTextWidthInPixels(timeStr, mFontTime as Graphics.FontType) / 2 + s(6);
        drawSquiggle(dc, mCenterX - halfW, mCenterX + halfW, ruleY(7) + s(10), s(4), ink);

        drawBodyLines(dc);
    }

    // The four rules below the time, two slots to a rule. A rule with nothing
    // in either slot is skipped and the ones under it move up, so an empty
    // slot closes the gap instead of leaving a blank rule in the middle of the
    // note. Rules only ever move up, so nothing lands on the short last rule
    // that wasn't already headed there.
    private function drawBodyLines(dc as Dc) as Void {
        var ruleYs = [ruleY(8), ruleY(9), ruleY(10), ruleY(11)] as Array<Number>;
        var row = 0;
        for (var i = 0; i < 4; i++) {
            var left = metricParts(mFields[i * 2]);
            var right = metricParts(mFields[i * 2 + 1]);
            if (left == null && right == null) {
                continue;   // both empty (or the watch has no such data)
            }
            drawFieldRule(dc, ruleYs[row], row,
                          left, fieldInk(mFields[i * 2], mPens[i * 2]),
                          right, fieldInk(mFields[i * 2 + 1], mPens[i * 2 + 1]));
            row++;
        }
    }

    // One rule's worth: up to two fields, written as one centered group.
    private function drawFieldRule(dc as Dc, ruleY as Number, row as Number,
                                   left as Array or Null, leftInk as Number,
                                   right as Array or Null, rightInk as Number) as Void {
        // The top two rules are written in the bigger body hand and the bottom
        // two in the small one, so the note still reads big-to-small down the
        // page however the slots happen to be filled.
        var small = (row >= 2);

        // How much rule there is to write on: the screen is round, so the
        // lower rules are shorter than the ones near the middle.
        var usable = 2 * chordHalf(mCenterX, ruleY - mCenterY) - s(20);

        // Widest form first, both labels written out. If the pair won't fit,
        // try the small hand.
        if (!small && rowWidth(dc, small, left, right, true) > usable) {
            small = true;
        }

        // Two fields that still won't fit: this rule can't carry them both, so
        // the right-hand one is left off. Bare unlabelled values ("10 -59ft")
        // would fit, but nobody can read them - a missing field at least tells
        // you to move it somewhere with more room, which is what the prompt on
        // the last two slots warns about.
        if (left != null && right != null && rowWidth(dc, small, left, right, true) > usable) {
            right = null;
        }

        // A field left on its own that still won't fit loses its label instead:
        // a bare value beats a blank rule, and beats running off the edge.
        var labels = rowWidth(dc, small, left, right, true) <= usable;

        var x = mCenterX - rowWidth(dc, small, left, right, labels) / 2;
        if (left != null) {
            x = writeField(dc, small, left, leftInk, x, ruleY, labels);
            if (right != null) { x += s(16); }
        }
        if (right != null) {
            writeField(dc, small, right, rightInk, x, ruleY, labels);
        }
    }

    private function rowWidth(dc as Dc, small as Boolean, left as Array or Null,
                              right as Array or Null, labels as Boolean) as Number {
        var w = 0;
        if (left != null) { w += fieldWidth(dc, small, left, labels); }
        if (right != null) { w += fieldWidth(dc, small, right, labels); }
        if (left != null && right != null) { w += s(16); }
        return w;
    }

    private function fieldWidth(dc as Dc, small as Boolean, parts as Array, labels as Boolean) as Number {
        var w = dc.getTextWidthInPixels(fieldText(parts, labels), rowFont(small) as Graphics.FontType);
        if (parts[2] as Boolean) { w += s(22); }   // room for the doodled heart
        return w;
    }

    // A field reads "label: value" ("steps: 8,432"), or bare "8,432" once the
    // rule has run out of room for the words.
    private function fieldText(parts as Array, labels as Boolean) as String {
        return (labels ? (parts[0] as String) : "") + (parts[1] as String);
    }

    private function rowFont(small as Boolean) as Graphics.FontType or Null {
        return small ? mFontSmall : mFontBody;
    }

    // Write one field left-aligned at x and return the x just past it.
    private function writeField(dc as Dc, small as Boolean, parts as Array, ink as Number,
                                x as Number, ruleY as Number, labels as Boolean) as Number {
        var tx = x;
        if (parts[2] as Boolean) {
            drawHeart(dc, x + s(10), ruleY - s(12), s(10), ink);
            tx = x + s(22);
        }
        var text = fieldText(parts, labels);
        var font = rowFont(small);
        writeOn(dc, font, small ? ASC_SMALL : ASC_BODY, text, tx, ruleY,
                Graphics.TEXT_JUSTIFY_LEFT, ink);
        return tx + dc.getTextWidthInPixels(text, font as Graphics.FontType);
    }

    // ------------------------------------------------------------- metrics

    // What a slot writes: [label, value, doodled?]. A metric returns null when
    // this watch has no value for it - the slot then behaves as if it were
    // empty, which is how Body Battery and weather have always degraded.
    private function metricParts(id as Number) as Array or Null {
        if (id == M_NONE) { return null; }

        // The pulse is written with a little heart instead of a word, and it
        // says "--" rather than vanishing when there's no reading yet.
        if (id == M_HR) {
            var hr = getHeartRate();
            return ["", (hr == null) ? "--" : hr.toString(), true];
        }
        if (id == M_MSGS) {
            var n = System.getDeviceSettings().notificationCount;
            return ["", (n == null || n == 0) ? "no msgs" : n.toString() + " msgs!", false];
        }

        if (id == M_STEPS) { return ["steps: ", formatSteps(getSteps()), false]; }
        if (id == M_CALS)  { return ["cals: ", formatSteps(getCalories()), false]; }
        if (id == M_BATT)  { return ["batt: ", getBattery().toString() + "%", false]; }

        if (id == M_DIST) {
            var d = getDistanceStr();
            return (d == null) ? null : ["dist: ", d, false];
        }
        if (id == M_FLOORS) {
            var f = getFloors();
            return (f == null) ? null : ["floors: ", f.toString(), false];
        }
        if (id == M_ACTIVE) {
            var a = getActiveMinutes();
            return (a == null) ? null : ["active: ", a.toString() + "m", false];
        }
        if (id == M_GOAL) {
            var g = getStepGoalPct();
            return (g == null) ? null : ["goal: ", g.toString() + "%", false];
        }
        if (id == M_ENERGY) {
            var bb = getBodyBattery();
            return (bb == null) ? null : ["energy: ", bb.toString() + "%", false];
        }
        if (id == M_STRESS) {
            var st = getStress();
            return (st == null) ? null : ["stress: ", st.toString(), false];
        }
        if (id == M_BREATH) {
            var br = getRespiration();
            return (br == null) ? null : ["breaths: ", br.toString(), false];
        }
        if (id == M_BATTDAYS) {
            var bd = getBatteryDays();
            return (bd == null) ? null : ["batt: ", bd.toString() + "d", false];
        }
        if (id == M_ALARMS) {
            var al = getAlarms();
            return (al == null) ? null : ["alarms: ", al.toString(), false];
        }
        if (id == M_ALT) {
            var alt = getAltitudeStr();
            return (alt == null) ? null : ["alt: ", alt, false];
        }
        return null;
    }

    // One pen per category, the way the note has always been written: the
    // activity numbers in black scrawl, the pulse and the phone note in red,
    // and everything to do with the watch or the body in blue cursive.
    private function metricInk(id as Number) as Number {
        if (id == M_HR || id == M_MSGS) {
            return mInkRed;
        }
        if (id == M_STEPS || id == M_CALS || id == M_DIST ||
            id == M_FLOORS || id == M_ACTIVE || id == M_GOAL) {
            return mInkBlack;
        }
        return mInkBlue;
    }

    // Weather on the two rules between the date and the time: the doodled
    // icon (dynamic, matches the conditions) + temperature in neat black
    // printing, then the condition word in blue cursive on the rule below.
    // Skipped when the watch has no weather data.
    private function drawWeather(dc as Dc, ruleY1 as Number, ruleY2 as Number) as Void {
        var wx = getWeather();
        if (wx == null) {
            return;
        }
        var temp = (wx[0] as Number).toString() + "°";
        var iconW = s(34);
        var gap = s(8);
        var tempW = dc.getTextWidthInPixels(temp, mFontDate as Graphics.FontType);
        var startX = mCenterX - (iconW + gap + tempW) / 2;
        drawWeatherIcon(dc, wx[2] as Number, startX + iconW / 2, ruleY1 - s(13));
        writeOn(dc, mFontDate, ASC_DATE, temp, startX + iconW + gap, ruleY1,
                Graphics.TEXT_JUSTIFY_LEFT, mInkBlack);
        writeOn(dc, mFontSmall, ASC_SMALL, wx[1] as String, mCenterX, ruleY2,
                Graphics.TEXT_JUSTIFY_CENTER, mInkBlue);
    }

    // --------------------------------------------------------------- doodles

    // Wavy underline squiggle (sine polyline).
    private function drawSquiggle(dc as Dc, x1 as Number, x2 as Number, y as Number, amp as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(inkPen(mWidth > 300 ? 3 : 2));
        var step = s(6);
        if (step < 2) { step = 2; }
        var px = x1;
        var py = y;
        var x = x1 + step;
        while (x <= x2) {
            var t = (x - x1).toFloat() / s(28);
            var ny = y + (amp * Math.sin(t * 6.2832)).toNumber();
            dc.drawLine(px, py, x, ny);
            px = x;
            py = ny;
            x += step;
        }
        dc.setPenWidth(1);
    }

    // Little doodle heart (two lobes + point).
    private function drawHeart(dc as Dc, x as Number, y as Number, r as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var lobe = (r * 0.55).toNumber();
        if (lobe < 2) { lobe = 2; }
        var lx = x - lobe;
        var rx = x + lobe;
        var ly = y - (r * 0.35).toNumber();
        dc.fillCircle(lx, ly, lobe);
        dc.fillCircle(rx, ly, lobe);
        dc.fillPolygon([[x - r, ly], [x + r, ly], [x, y + r]] as Array<[Numeric, Numeric]>);
    }

    // Weather icon kinds returned by getWeather().
    private const WX_SUN    = 0;
    private const WX_PARTLY = 1;
    private const WX_CLOUD  = 2;
    private const WX_RAIN   = 3;
    private const WX_SNOW   = 4;
    private const WX_STORM  = 5;

    // Doodled weather icon, blue ballpoint (red lightning for storms),
    // centered at (x, y).
    private function drawWeatherIcon(dc as Dc, kind as Number, x as Number, y as Number) as Void {
        dc.setPenWidth(inkPen(mWidth > 300 ? 2 : 1));

        if (kind == WX_SUN || kind == WX_PARTLY) {
            // sun: a circle with rays scribbled around it
            var sx = (kind == WX_PARTLY) ? x - s(5) : x;
            var sy = (kind == WX_PARTLY) ? y - s(5) : y;
            var r = (kind == WX_PARTLY) ? s(7) : s(9);
            dc.setColor(mInkBlue, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(sx, sy, r);
            for (var i = 0; i < 8; i++) {
                var ang = i * 0.7854;  // 45 degrees
                var c = Math.cos(ang);
                var sn = Math.sin(ang);
                dc.drawLine(sx + (c * (r + s(3))).toNumber(), sy + (sn * (r + s(3))).toNumber(),
                            sx + (c * (r + s(7))).toNumber(), sy + (sn * (r + s(7))).toNumber());
            }
        }

        if (kind == WX_SNOW) {
            // snowflake: three crossed strokes
            var fr = s(11);
            dc.setColor(mInkBlue, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(x, y - fr, x, y + fr);
            dc.drawLine(x - (fr * 0.87).toNumber(), y - fr / 2, x + (fr * 0.87).toNumber(), y + fr / 2);
            dc.drawLine(x - (fr * 0.87).toNumber(), y + fr / 2, x + (fr * 0.87).toNumber(), y - fr / 2);
        }

        if (kind == WX_PARTLY || kind == WX_CLOUD || kind == WX_RAIN || kind == WX_STORM) {
            // cloud: three bumps and a flat bottom, shifted down for rain/storm
            var cy = (kind == WX_RAIN || kind == WX_STORM) ? y - s(5) : y;
            var cx = (kind == WX_PARTLY) ? x + s(4) : x;
            dc.setColor(mInkBlue, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx - s(7), cy + s(2), s(5));
            dc.drawCircle(cx, cy - s(2), s(7));
            dc.drawCircle(cx + s(7), cy + s(2), s(5));
            dc.drawLine(cx - s(11), cy + s(7), cx + s(11), cy + s(7));
        }

        if (kind == WX_RAIN) {
            // three slanted rain strokes under the cloud
            dc.setColor(mInkBlue, Graphics.COLOR_TRANSPARENT);
            for (var i = -1; i <= 1; i++) {
                var rx = x + i * s(7);
                dc.drawLine(rx + s(2), y + s(5), rx - s(2), y + s(12));
            }
        }

        if (kind == WX_STORM) {
            // red lightning zigzag under the cloud
            dc.setColor(mInkRed, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(x + s(2), y + s(2), x - s(3), y + s(8));
            dc.drawLine(x - s(3), y + s(8), x + s(2), y + s(8));
            dc.drawLine(x + s(2), y + s(8), x - s(2), y + s(14));
        }

        dc.setPenWidth(1);
    }

    // ------------------------------------------------------------- always-on

    // Burn-in-safe AMOLED always-on page: black, just the time in dim blue
    // ink, nudged a little each minute.
    private function drawAlwaysOn(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var clock = System.getClockTime();
        var is24 = System.getDeviceSettings().is24Hour;
        var hour = clock.hour;
        if (!is24) {
            hour = hour % 12;
            if (hour == 0) { hour = 12; }
        }
        var timeStr = hour.toString() + ":" + clock.min.format("%02d");

        var dx = ((clock.min % 7) - 3) * s(2);
        var dy = (((clock.min / 7) % 5) - 2) * s(2);
        var fh = dc.getFontHeight(mFontTime as Graphics.FontType);
        dc.setColor(aodInkColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(mCenterX + dx, mCenterY - fh / 2 + dy, mFontTime as Graphics.FontType,
                    timeStr, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // -------------------------------------------------------------- plumbing

    // Draw text with its baseline sitting on a notebook rule. ascRatio is the
    // font's ascent as a fraction of its height (from the .fnt metrics).
    private function writeOn(dc as Dc, font as Graphics.FontType or Null, ascRatio as Float,
                             text as String, x as Number, ruleY as Number,
                             justify as Graphics.TextJustification, color as Number) as Void {
        if (font == null) {
            return;
        }
        var fh = dc.getFontHeight(font);
        var yTop = ruleY - (fh * ascRatio).toNumber();
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, yTop, font, text, justify);
    }

    // Half chord length of the screen circle at vertical offset dy from center.
    private function chordHalf(r as Number, dy as Number) as Number {
        var d = dy < 0 ? -dy : dy;
        if (d >= r) {
            return 0;
        }
        return Math.sqrt((r * r - d * d).toFloat()).toNumber();
    }

    // ------------------------------------------------------------------ data

    private function getSteps() as Number {
        var info = ActivityMonitor.getInfo();
        if (info != null && info.steps != null) {
            return info.steps as Number;
        }
        return 0;
    }

    // "8432" -> "8,432" (real notes always have the comma)
    private function formatSteps(n as Number) as String {
        if (n < 1000) {
            return n.toString();
        }
        return (n / 1000).toString() + "," + (n % 1000).format("%03d");
    }

    // Body Battery (0-100) from sensor history, or null when unsupported.
    private function getBodyBattery() as Number or Null {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            try {
                var it = SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
                if (it != null) {
                    var sample = it.next();
                    if (sample != null && sample.data != null) {
                        return (sample.data as Float).toNumber();
                    }
                }
            } catch (e) {
                // fall through
            }
        }
        return null;
    }

    private function getCalories() as Number {
        var info = ActivityMonitor.getInfo();
        if (info != null && (info has :calories) && info.calories != null) {
            return info.calories as Number;
        }
        return 0;
    }

    // Distance walked today in the watch's own units ("3.4mi" / "5.5km").
    // ActivityMonitor reports it in centimeters.
    private function getDistanceStr() as String or Null {
        var info = ActivityMonitor.getInfo();
        if (info == null || !(info has :distance) || info.distance == null) {
            return null;
        }
        var cm = (info.distance as Number).toFloat();
        var settings = System.getDeviceSettings();
        var metric = !(settings has :distanceUnits) || settings.distanceUnits == System.UNIT_METRIC;
        var v = metric ? cm / 100000.0 : cm / 160934.0;
        return v.format("%.1f") + (metric ? "km" : "mi");
    }

    private function getFloors() as Number or Null {
        var info = ActivityMonitor.getInfo();
        if (info != null && (info has :floorsClimbed) && info.floorsClimbed != null) {
            return info.floorsClimbed as Number;
        }
        return null;
    }

    private function getActiveMinutes() as Number or Null {
        var info = ActivityMonitor.getInfo();
        if (info != null && (info has :activeMinutesDay) && info.activeMinutesDay != null) {
            var am = info.activeMinutesDay as ActivityMonitor.ActiveMinutes;
            if (am.total != null) {
                return am.total as Number;
            }
        }
        return null;
    }

    // Progress toward today's step goal, as a percentage.
    private function getStepGoalPct() as Number or Null {
        var info = ActivityMonitor.getInfo();
        if (info == null || info.steps == null ||
            !(info has :stepGoal) || info.stepGoal == null) {
            return null;
        }
        var goal = info.stepGoal as Number;
        if (goal <= 0) {
            return null;
        }
        return ((info.steps as Number) * 100) / goal;
    }

    private function getStress() as Number or Null {
        var info = ActivityMonitor.getInfo();
        if (info != null && (info has :stressScore) && info.stressScore != null) {
            return info.stressScore as Number;
        }
        return null;
    }

    private function getRespiration() as Number or Null {
        var info = ActivityMonitor.getInfo();
        if (info != null && (info has :respirationRate) && info.respirationRate != null) {
            return info.respirationRate as Number;
        }
        return null;
    }

    // Whole days of watch battery left, as the watch estimates it.
    private function getBatteryDays() as Number or Null {
        var stats = System.getSystemStats();
        if (stats != null && (stats has :batteryInDays) && stats.batteryInDays != null) {
            return (stats.batteryInDays as Float).toNumber();
        }
        return null;
    }

    private function getAlarms() as Number or Null {
        var settings = System.getDeviceSettings();
        if (settings != null && (settings has :alarmCount) && settings.alarmCount != null) {
            return settings.alarmCount as Number;
        }
        return null;
    }

    // Current altitude in the watch's own units. Activity reports it in meters.
    private function getAltitudeStr() as String or Null {
        var info = Activity.getActivityInfo();
        if (info == null || !(info has :altitude) || info.altitude == null) {
            return null;
        }
        var m = (info.altitude as Float);
        var settings = System.getDeviceSettings();
        var metric = !(settings has :elevationUnits) || settings.elevationUnits == System.UNIT_METRIC;
        var v = metric ? m : m * 3.28084;
        return formatSteps(v.toNumber()) + (metric ? "m" : "ft");
    }

    private function getBattery() as Number {
        var stats = System.getSystemStats();
        if (stats != null && stats.battery != null) {
            return (stats.battery + 0.5).toNumber();
        }
        return 0;
    }

    // Current weather as [temp (display units), condition word, icon kind],
    // or null when unavailable. The condition words are kept short and
    // lowercase so they read like the rest of the note.
    private function getWeather() as Array or Null {
        try {
            if (Toybox has :Weather) {
                var cc = Weather.getCurrentConditions();
                if (cc != null && cc.temperature != null) {
                    var temp = cc.temperature as Numeric;
                    var settings = System.getDeviceSettings();
                    if ((settings has :temperatureUnits) && (settings.temperatureUnits != System.UNIT_METRIC)) {
                        temp = temp * 9.0 / 5.0 + 32.0;
                    }
                    var word = "nice out";
                    var kind = WX_SUN;
                    var cond = (cc.condition != null) ? cc.condition as Number : -1;
                    if (cond == 6 || cond == 12 || cond == 28 || cond == 32 ||
                        cond == 36 || cond == 41 || cond == 42) {
                        word = "storms!";
                        kind = WX_STORM;
                    } else if (cond == 4 || cond == 7 || cond == 16 || cond == 17 ||
                               cond == 18 || cond == 19 || cond == 21 || cond == 34 ||
                               cond == 43 || cond == 44 || cond == 46 || cond == 47 ||
                               cond == 48 || cond == 49 || cond == 50 || cond == 51) {
                        word = "snowy";
                        kind = WX_SNOW;
                    } else if (cond == 3 || cond == 11 || cond == 13 || cond == 14 ||
                               cond == 15 || cond == 24 || cond == 25 || cond == 26 ||
                               cond == 27 || cond == 31 || cond == 45) {
                        word = "rainy";
                        kind = WX_RAIN;
                    } else if (cond == 8 || cond == 9 || cond == 29 || cond == 30 ||
                               cond == 33 || cond == 35 || cond == 37 || cond == 38 ||
                               cond == 39) {
                        word = "foggy";
                        kind = WX_CLOUD;
                    } else if (cond == 2 || cond == 20 || cond == 52) {
                        word = "cloudy";
                        kind = WX_CLOUD;
                    } else if (cond == 5) {
                        word = "windy";
                        kind = WX_CLOUD;
                    } else if (cond == 1 || cond == 22) {
                        word = "sorta sunny";
                        kind = WX_PARTLY;
                    } else if (cond == 0 || cond == 23 || cond == 40) {
                        word = "sunny";
                        kind = WX_SUN;
                    }
                    return [Math.round(temp.toFloat()).toNumber(), word, kind];
                }
            }
        } catch (e) {
            // fall through
        }
        return null;
    }

    private function getHeartRate() as Number or Null {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        if (ActivityMonitor has :getHeartRateHistory) {
            var it = ActivityMonitor.getHeartRateHistory(1, true);
            if (it != null) {
                var sample = it.next();
                if (sample != null && sample.heartRate != null &&
                    sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                    return sample.heartRate;
                }
            }
        }
        return null;
    }
}
