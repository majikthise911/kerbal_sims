// =====================================================================
// WRECKSAT constellation check -- are the satellites where Walker says?
// =====================================================================
// Finds every vessel named WRECKSAT-<plane><slot> (e.g. WRECKSAT-21 is
// plane 2, slot 1) and compares it to WRECKSAT-11:
//   LAN gap       should be 360 * (plane-1) / planes
//   phase gap     should be 360 * (slot-1) / per_plane
//                         + 360 * phasing * (plane-1) / total
// Phase = argument of periapsis + true anomaly (angle from the node),
// which is the right angle for near-circular orbits.
//
// Usage in kOS terminal (defaults are the locked 8/4/1 design):
//   RUN walker_check.
//   RUN walker_check(12, 6, 1).
// =====================================================================
PARAMETER total IS 8, planes IS 4, phasing IS 1.

CLEARSCREEN.
SET per_plane TO total / planes.

FUNCTION wrap {   // any angle into -180 .. +180
    PARAMETER x.
    SET x TO MOD(x, 360).
    IF x > 180 { SET x TO x - 360. }
    IF x < -180 { SET x TO x + 360. }
    RETURN x.
}

LIST TARGETS IN all.
SET sats TO LIST().
IF SHIP:NAME:STARTSWITH("WRECKSAT-") { sats:ADD(SHIP). }
FOR v IN all { IF v:NAME:STARTSWITH("WRECKSAT-") { sats:ADD(v). } }

SET found TO FALSE.
FOR v IN sats { IF v:NAME = "WRECKSAT-11" { SET ref TO v. SET found TO TRUE. } }
IF NOT found {
    PRINT "No vessel named WRECKSAT-11 found. Name the satellites first.".
    PRINT 1/0.
}
SET lan0 TO ref:ORBIT:LAN.
SET u0 TO ref:ORBIT:ARGUMENTOFPERIAPSIS + ref:ORBIT:TRUEANOMALY.

PRINT "Walker " + ROUND(ref:ORBIT:INCLINATION, 1) + ":" + total + "/" + planes + "/" + phasing
      + "   (" + sats:LENGTH + " WRECKSAT vessels found)".
PRINT "name          alt km   inc    dLAN err   phase err".
FOR v IN sats {
    SET p TO v:NAME:SUBSTRING(9, 1):TONUMBER.
    SET k TO v:NAME:SUBSTRING(10, 1):TONUMBER.
    SET want_lan TO 360 * (p - 1) / planes.
    SET want_u TO 360 * (k - 1) / per_plane + 360 * phasing * (p - 1) / total.
    SET lan_err TO wrap(v:ORBIT:LAN - lan0 - want_lan).
    SET u_err TO wrap(v:ORBIT:ARGUMENTOFPERIAPSIS + v:ORBIT:TRUEANOMALY - u0 - want_u).
    PRINT v:NAME:PADRIGHT(13) + ROUND(v:ALTITUDE / 1000, 1):TOSTRING:PADLEFT(7)
          + ROUND(v:ORBIT:INCLINATION, 2):TOSTRING:PADLEFT(7)
          + ROUND(lan_err, 2):TOSTRING:PADLEFT(11)
          + ROUND(u_err, 2):TOSTRING:PADLEFT(12).
}
PRINT " ".
PRINT "Errors are in degrees. Near 0 means the satellite sits where Walker puts it.".
