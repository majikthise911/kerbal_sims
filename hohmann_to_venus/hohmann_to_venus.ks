// =====================================================================
// SPCE 5045 HW5 bonus -- Hohmann transfer Earth -> Venus
// =====================================================================
// Reference physics (Sun-centered):
//   μ_sun       = 1.32712440018e11 km^3/s^2
//   a_Earth     = 1.49598e8 km  (1 AU)
//   a_Venus     = 1.08208e8 km  (0.7233 AU)
//   T_Earth     = 365.256 days
//   T_Venus     = 224.701 days
//
//   Transfer:   a_t = (a_E + a_V) / 2 = 1.28903e8 km
//   t_transfer = π * sqrt(a_t^3 / μ_sun) = 146.08 days  (half-period)
//
// Phase-angle alignment at departure (Venus position - Earth position):
//   Venus travels:   360 / 224.7 * 146.08 = 234.04°
//   Earth travels:   360 / 365.26 * 146.08 = 143.97°
//   At arrival: spacecraft 180° ahead of departure Earth position
//   → Venus must be at θ_E + 180° at arrival
//   → Venus at departure: (θ_E + 180°) - 234.04° = θ_E - 54.04°
//   → φ_required = -54.04°  (Venus 54° behind Earth in heliocentric LON)
//
// ΔV budget (LEO 200 km circular):
//   v_circ@LEO        ≈ 7.788 km/s
//   v_transfer@Earth  ≈ 27.288 km/s (helio)
//   v_∞ at Earth      ≈ 2.495 km/s (retrograde — Venus is inside Earth)
//   v_burn@LEO        ≈ 11.288 km/s
//   ΔV_TVI            ≈ 3.500 km/s   ← departure burn
//
// At Venus (capture to 200 km circular, r_V = 6052 km, μ_V = 324858.6):
//   v_transfer@Venus  ≈ 37.727 km/s (helio)
//   v_∞ at Venus      ≈ 2.706 km/s
//   v_capture         ≈ 10.553 km/s
//   v_circ@Venus      ≈ 7.208 km/s
//   ΔV_VOI            ≈ 3.345 km/s   ← arrival capture burn
//   Total             ≈ 6.845 km/s
//
// Prerequisites:
//   - Ship in a low circular Earth orbit (RSS), ~200 km altitude
//   - SOI body is Earth at script start
//   - At least 7 km/s ΔV margin onboard
//
// Usage:
//   RUN hohmann_to_venus.
// =====================================================================

CLEARSCREEN.
PRINT "================================================".
PRINT "  Hohmann Earth → Venus (5045 HW5 bonus)".
PRINT "================================================".

// ---- Constants ------------------------------------------------------
SET MU_SUN TO 1.32712440018e11.   // km^3/s^2
SET A_EARTH TO 1.49598e8.          // km
SET A_VENUS TO 1.08208e8.          // km
SET T_EARTH TO 365.256.            // days
SET T_VENUS TO 224.701.            // days

SET TRANSFER_A TO (A_EARTH + A_VENUS) / 2.
SET T_TRANSFER_DAYS TO CONSTANT:PI
                        * SQRT(TRANSFER_A^3 / MU_SUN)
                        / 86400.

// Required phase angle (Venus - Earth) at departure in heliocentric frame
SET VENUS_TRAVEL TO 360 / T_VENUS * T_TRANSFER_DAYS.
SET PHI_REQUIRED TO 180 - VENUS_TRAVEL.   // negative = Venus behind Earth

PRINT " ".
PRINT "Transfer half-period: " + ROUND(T_TRANSFER_DAYS, 2) + " days".
PRINT "Required φ (Venus−Earth) at departure: "
       + ROUND(PHI_REQUIRED, 2) + " deg".

// ---- Sanity check: we're in Earth orbit ---------------------------
IF SHIP:BODY:NAME <> "Earth" {
    PRINT " ".
    PRINT "ERROR: SHIP must be orbiting Earth at script start.".
    PRINT "Current SOI body: " + SHIP:BODY:NAME.
    PRINT 1/0.
}

// ---- Build heliocentric phase-angle helper -------------------------
FUNCTION HELIO_PHASE_ANGLE {
    // Returns (Venus longitude − Earth longitude) in heliocentric frame,
    // wrapped to (-180, 180].
    LOCAL r_e TO BODY("Earth"):POSITION - BODY("Sun"):POSITION.
    LOCAL r_v TO BODY("Venus"):POSITION - BODY("Sun"):POSITION.
    // Project onto Earth's orbital plane (ecliptic-ish).
    LOCAL ang_e TO ARCTAN2(r_e:Z, r_e:X).
    LOCAL ang_v TO ARCTAN2(r_v:Z, r_v:X).
    LOCAL phi TO ang_v - ang_e.
    UNTIL phi <= 180 { SET phi TO phi - 360. }
    UNTIL phi > -180 { SET phi TO phi + 360. }
    RETURN phi.
}

// ---- Wait for alignment --------------------------------------------
PRINT " ".
PRINT "Current φ = " + ROUND(HELIO_PHASE_ANGLE(), 2) + " deg".
PRINT "Waiting for alignment within ±1° of " + ROUND(PHI_REQUIRED, 2) + " deg...".

UNTIL ABS(HELIO_PHASE_ANGLE() - PHI_REQUIRED) < 1.0 {
    PRINT "  φ = " + ROUND(HELIO_PHASE_ANGLE(), 2) + " deg  (need "
           + ROUND(PHI_REQUIRED, 2) + ")".
    WAIT 86400.   // step one game-day at a time
}

PRINT " ".
PRINT "Alignment reached. φ = " + ROUND(HELIO_PHASE_ANGLE(), 2) + " deg".

// ---- Compute trans-Venus injection ΔV ------------------------------
// Using the patched-conic approximation: burn prograde at periapsis of LEO
// to raise apoapsis above Earth's SOI in a direction that matches the
// heliocentric transfer ellipse (retrograde relative to Earth's orbital
// motion, since Venus is inside Earth -- we're "slowing down" wrt the Sun).

SET R_LEO TO SHIP:ORBIT:SEMIMAJORAXIS.   // m
SET MU_EARTH TO SHIP:BODY:MU.            // m^3/s^2

SET V_CIRC_LEO TO SQRT(MU_EARTH / R_LEO).
SET V_INF TO SQRT(MU_SUN * 1e9 * (2/(A_EARTH*1000) - 1/(TRANSFER_A*1000)))
              - SQRT(MU_SUN * 1e9 / (A_EARTH*1000)).
// v_∞ is negative (we slow heliocentrically); take magnitude for burn calc.
SET V_INF_MAG TO ABS(V_INF).
SET V_BURN TO SQRT(V_INF_MAG^2 + 2 * MU_EARTH / R_LEO).
SET DV_TVI TO V_BURN - V_CIRC_LEO.

PRINT " ".
PRINT "Trans-Venus Injection:".
PRINT "  v_circ@LEO  = " + ROUND(V_CIRC_LEO, 1) + " m/s".
PRINT "  |v_∞|       = " + ROUND(V_INF_MAG, 1) + " m/s".
PRINT "  v_burn      = " + ROUND(V_BURN, 1) + " m/s".
PRINT "  ΔV_TVI      = " + ROUND(DV_TVI, 1) + " m/s  (expected ≈ 3500 m/s)".

// ---- Schedule TVI burn at the next periapsis -----------------------
// For a circular orbit, "periapsis" is ill-defined; just burn at the orbit
// point that aligns the post-burn apoapsis with Earth's retrograde direction.
// Practically: wait until SHIP velocity vector is anti-parallel to Earth's
// velocity around the Sun (so prograde ship burn = retrograde heliocentric).

FUNCTION EARTH_HELIO_V {
    RETURN VELOCITYAT(BODY("Earth"), TIME:SECONDS):ORBIT.
}

PRINT " ".
PRINT "Waiting for retrograde alignment...".

UNTIL VECTORANGLE(SHIP:VELOCITY:ORBIT, -EARTH_HELIO_V()) < 1.0 {
    WAIT 1.
}

PRINT "Aligned. Adding TVI node at TIME:SECONDS + 30.".
SET tvi_node TO NODE(TIME:SECONDS + 30, 0, 0, DV_TVI).
ADD tvi_node.

// ---- Execute TVI burn ----------------------------------------------
SAS OFF.
LOCK STEERING TO tvi_node:DELTAV.

WAIT UNTIL VECTORANGLE(SHIP:FACING:VECTOR, tvi_node:DELTAV) < 0.5.
WAIT UNTIL TIME:SECONDS >= tvi_node:TIME.

LOCK THROTTLE TO 1.0.
WAIT UNTIL tvi_node:DELTAV:MAG < 0.5.
LOCK THROTTLE TO 0.
UNLOCK STEERING.
REMOVE tvi_node.

PRINT "TVI burn complete. Coasting...".

// ---- Coast until Venus SOI ----------------------------------------
PRINT " ".
PRINT "Waiting for Venus SOI capture...".

UNTIL SHIP:BODY:NAME = "Venus" {
    WAIT 86400 * 7.   // step a week at a time during cruise
}

PRINT " ".
PRINT "*** Entered Venus SOI at UT " + ROUND(TIME:SECONDS, 0) + " ***".

// ---- Venus orbit insertion -----------------------------------------
// Wait until periapsis of the hyperbolic flyby, then burn retrograde to
// drop into a circular orbit at the periapsis altitude.

SET MU_VENUS TO SHIP:BODY:MU.
SET R_PERI_V TO SHIP:ORBIT:PERIAPSIS + SHIP:BODY:RADIUS.

SET V_PERI_HYP TO SQRT(MU_VENUS * (2/R_PERI_V - 1/SHIP:ORBIT:SEMIMAJORAXIS)).
SET V_CIRC_V TO SQRT(MU_VENUS / R_PERI_V).
SET DV_VOI TO V_PERI_HYP - V_CIRC_V.

PRINT "Venus Orbit Insertion:".
PRINT "  Periapsis r  = " + ROUND(R_PERI_V/1000, 1) + " km".
PRINT "  v_hyp@peri   = " + ROUND(V_PERI_HYP, 1) + " m/s".
PRINT "  v_circ@peri  = " + ROUND(V_CIRC_V, 1) + " m/s".
PRINT "  ΔV_VOI       = " + ROUND(DV_VOI, 1) + " m/s  (expected ≈ 3345 m/s)".

WAIT UNTIL ETA:PERIAPSIS < 60.
SET voi_node TO NODE(TIME:SECONDS + ETA:PERIAPSIS, 0, 0, -DV_VOI).
ADD voi_node.

SAS OFF.
LOCK STEERING TO voi_node:DELTAV.
WAIT UNTIL VECTORANGLE(SHIP:FACING:VECTOR, voi_node:DELTAV) < 0.5.
WAIT UNTIL TIME:SECONDS >= voi_node:TIME.

LOCK THROTTLE TO 1.0.
WAIT UNTIL voi_node:DELTAV:MAG < 0.5.
LOCK THROTTLE TO 0.
UNLOCK STEERING.
SAS ON.
REMOVE voi_node.

// ---- Final report --------------------------------------------------
WAIT 2.
SET obtV TO SHIP:ORBIT.

PRINT " ".
PRINT "================================================".
PRINT "Final orbit around Venus:".
PRINT "  SMA   = " + ROUND(obtV:SEMIMAJORAXIS / 1000, 1) + " km".
PRINT "  ecc   = " + ROUND(obtV:ECCENTRICITY, 5).
PRINT "  Apo   = " + ROUND(obtV:APOAPSIS / 1000, 1) + " km".
PRINT "  Peri  = " + ROUND(obtV:PERIAPSIS / 1000, 1) + " km".
PRINT "  inc   = " + ROUND(obtV:INCLINATION, 3) + " deg".
PRINT "================================================".
PRINT " ".
PRINT "Done. Verify ΔV_TVI ≈ 3500 m/s and ΔV_VOI ≈ 3345 m/s.".
