// =====================================================================
// WRECKSAT -- draw every satellite's orbit ring at once
// =====================================================================
// KSP and Principia only draw the selected ship's orbit. This script
// draws one ring for every vessel named WRECKSAT-<plane><slot>, one
// colour per orbital plane, using kOS arrows (VECDRAW).
//
// Usage in kOS terminal:
//   SWITCH TO 0.
//   RUN draw_orbits.
// The rings stay pinned while the script runs. Ctrl+C stops it; then
// type CLEARVECDRAWS(). to remove them.
// =====================================================================
PARAMETER segments IS 36.

CLEARSCREEN.
CLEARVECDRAWS().
SET colours TO LIST(RED, GREEN, CYAN, YELLOW, MAGENTA, WHITE, BLUE, RGB(1, 0.5, 0)).

LIST TARGETS IN all.
SET sats TO LIST().
IF SHIP:NAME:STARTSWITH("WRECKSAT-") { sats:ADD(SHIP). }
FOR v IN all { IF v:NAME:STARTSWITH("WRECKSAT-") { sats:ADD(v). } }

// For each satellite: points around one lap, kept relative to Earth's
// centre so the rings stay put while this ship moves.
SET arrows TO LIST().
SET offsets TO LIST().
FOR v IN sats {
    SET plane TO v:NAME:SUBSTRING(9, 1):TONUMBER.
    SET colour TO colours[MOD(plane - 1, colours:LENGTH)].
    SET lap TO v:ORBIT:PERIOD.
    SET prev TO POSITIONAT(v, TIME:SECONDS) - BODY:POSITION.
    FROM { LOCAL i IS 1. } UNTIL i > segments STEP { SET i TO i + 1. } DO {
        SET here TO POSITIONAT(v, TIME:SECONDS + lap * i / segments) - BODY:POSITION.
        arrows:ADD(VECDRAW(BODY:POSITION + prev, here - prev, colour, "", 1, TRUE, 0.02)).
        offsets:ADD(prev).
        SET prev TO here.
    }
    // a label where the satellite was when the script started
    arrows:ADD(VECDRAW(v:POSITION, V(0, 0, 0), colour, v:NAME, 1, TRUE, 0.02)).
    offsets:ADD(POSITIONAT(v, TIME:SECONDS) - BODY:POSITION).
}

PRINT "Drawing " + sats:LENGTH + " WRECKSAT orbits, one colour per plane.".
PRINT "Plane 1 red, 2 green, 3 cyan, 4 yellow.".
PRINT "Ctrl+C to stop, then CLEARVECDRAWS(). to remove.".

// keep the rings pinned to Earth's centre as this ship moves
UNTIL FALSE {
    FROM { LOCAL i IS 0. } UNTIL i >= arrows:LENGTH STEP { SET i TO i + 1. } DO {
        SET arrows[i]:START TO BODY:POSITION + offsets[i].
    }
    WAIT 0.2.
}
