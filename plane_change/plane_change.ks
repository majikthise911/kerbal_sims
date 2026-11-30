// =====================================================================
// SPCE 5025 HW15 Q1 + Q2 -- 5° plane change at GPS-class altitude
// =====================================================================
// Textbook expected results:
//   ΔV = 2 * V_orbit * sin(θ/2) = ~336 m/s for 5° at GPS altitude
//   At 20,200 km altitude (a ≈ 26,578 km), V_orbit ≈ 3870 m/s
//     ΔV = 2 * 3870 * sin(2.5°) = 337.6 m/s  ← target
//   Post-burn deltas: Δi = +5°, ΔSMA ≈ 0, Δe ≈ 0
//
// Prerequisites:
//   - kOS module installed
//   - SHIP is in a circular-ish orbit (e < 0.01) at ~20,200 km altitude
//     around Earth (RSS) with the kOS terminal in scope
//   - SHIP has enough ΔV margin (~400 m/s) and TWR > 0.05
//
// Usage in kOS terminal:
//   RUN plane_change.
// =====================================================================

CLEARSCREEN.
PRINT "================================================".
PRINT "  Plane Change Simulation -- SPCE 5025 HW15".
PRINT "================================================".

// ---- Inputs ---------------------------------------------------------
SET tilt_deg TO 5.0.    // desired inclination change [deg]
SET safety_lead TO 60.  // start aligning the ship 60 s before burn
SET burn_tol TO 0.5.    // throttle-off cutoff [m/s remaining]

// ---- Read pre-burn orbit -------------------------------------------
SET obt0 TO SHIP:ORBIT.
SET sma0 TO obt0:SEMIMAJORAXIS.
SET ecc0 TO obt0:ECCENTRICITY.
SET inc0 TO obt0:INCLINATION.
SET lan0 TO obt0:LAN.
SET arg0 TO obt0:ARGUMENTOFPERIAPSIS.

PRINT " ".
PRINT "Pre-burn orbit:".
PRINT "  SMA   = " + ROUND(sma0, 1) + " m".
PRINT "  ecc   = " + ROUND(ecc0, 6).
PRINT "  inc   = " + ROUND(inc0, 4) + " deg".
PRINT "  LAN   = " + ROUND(lan0, 3) + " deg".
PRINT "  ω     = " + ROUND(arg0, 3) + " deg".

// ---- Find the ascending node ---------------------------------------
// AN = orbit point where ship crosses the equatorial plane heading north.
// Scan ahead in 30-s steps for the z-coord (body frame) crossing 0 going up.
// (For an orbit at inc=0, every point is an AN -- we just pick "now+60 s".)

SET t_AN TO TIME:SECONDS + 60.

IF inc0 > 0.05 {
    SET t TO TIME:SECONDS.
    SET step TO 30.
    SET prev_z TO (POSITIONAT(SHIP, t) - SHIP:BODY:POSITION):Y.
    UNTIL FALSE {
        SET t TO t + step.
        SET cur_z TO (POSITIONAT(SHIP, t) - SHIP:BODY:POSITION):Y.
        IF prev_z < 0 AND cur_z >= 0 { BREAK. }
        SET prev_z TO cur_z.
    }
    // Refine to ~1 s
    SET t TO t - step.
    UNTIL (POSITIONAT(SHIP, t) - SHIP:BODY:POSITION):Y >= 0 {
        SET t TO t + 1.
    }
    SET t_AN TO t.
}

PRINT " ".
PRINT "Ascending-node time: UT " + ROUND(t_AN, 0)
       + "  (" + ROUND(t_AN - TIME:SECONDS, 0) + " s from now)".

// ---- Build the burn vector -----------------------------------------
// At the AN, rotate the velocity vector about the position vector (which
// lies along the line of nodes for an equatorial-AN crossing) by tilt_deg.
// This is a *true* plane change: speed preserved, only direction rotates.
// Naive "burn pure normal" leaks SMA -- this method does NOT.

SET r_AN TO POSITIONAT(SHIP, t_AN) - SHIP:BODY:POSITION.
SET v_AN TO VELOCITYAT(SHIP, t_AN):ORBIT.

// Rodrigues' rotation formula -- rotate v_AN about r_AN by tilt_deg
FUNCTION ROTATE_VEC {
    PARAMETER vec, axis, angle_deg.
    SET k TO axis:NORMALIZED.
    SET cos_a TO COS(angle_deg).
    SET sin_a TO SIN(angle_deg).
    RETURN vec * cos_a
         + VCRS(k, vec) * sin_a
         + k * (VDOT(k, vec)) * (1 - cos_a).
}

SET v_new TO ROTATE_VEC(v_AN, r_AN, tilt_deg).
SET dv_vec TO v_new - v_AN.

PRINT " ".
PRINT "ΔV vector magnitude: " + ROUND(dv_vec:MAG, 2) + " m/s".
PRINT "  (expected ≈ 2*V*sin(θ/2) = " + ROUND(2 * v_AN:MAG * SIN(tilt_deg / 2), 2) + " m/s)".

// ---- Project ΔV into the node frame (radial, normal, prograde) -----
SET prograde_hat TO v_AN:NORMALIZED.
SET normal_hat TO VCRS(r_AN, v_AN):NORMALIZED.
SET radial_hat TO VCRS(normal_hat, prograde_hat).

SET dv_prograde TO VDOT(dv_vec, prograde_hat).
SET dv_normal TO VDOT(dv_vec, normal_hat).
SET dv_radial TO VDOT(dv_vec, radial_hat).

PRINT "ΔV components:  prograde = " + ROUND(dv_prograde, 2)
                    + "  normal = " + ROUND(dv_normal, 2)
                    + "  radial = " + ROUND(dv_radial, 2).

// ---- Create the maneuver node --------------------------------------
SET burn_node TO NODE(t_AN, dv_radial, dv_normal, dv_prograde).
ADD burn_node.
PRINT " ".
PRINT "Maneuver node added. Estimated burn ΔV: "
       + ROUND(burn_node:DELTAV:MAG, 2) + " m/s".

// ---- Estimate burn duration ----------------------------------------
SET accel TO SHIP:AVAILABLETHRUST / SHIP:MASS.
IF accel <= 0 {
    PRINT "ERROR: zero available thrust. Stage and try again.".
    PRINT 1/0.
}
SET burn_duration TO burn_node:DELTAV:MAG / accel.
SET burn_start TO t_AN - burn_duration / 2.
PRINT "Burn duration: " + ROUND(burn_duration, 1) + " s".
PRINT "Burn start UT:  " + ROUND(burn_start, 0).

// ---- Execute the burn ----------------------------------------------
PRINT " ".
PRINT "Waiting for alignment window...".
WAIT UNTIL TIME:SECONDS > burn_start - safety_lead.

SAS OFF.
LOCK STEERING TO burn_node:DELTAV.

PRINT "Aligning to burn vector...".
WAIT UNTIL VECTORANGLE(SHIP:FACING:VECTOR, burn_node:DELTAV) < 0.5.

PRINT "Aligned. Waiting for ignition (UT " + ROUND(burn_start, 0) + ")...".
WAIT UNTIL TIME:SECONDS >= burn_start.

PRINT "BURN!".
LOCK THROTTLE TO 1.0.
WAIT UNTIL burn_node:DELTAV:MAG < burn_tol.
LOCK THROTTLE TO 0.
UNLOCK STEERING.
SAS ON.

PRINT "Burn complete.".

// ---- Post-burn report ----------------------------------------------
WAIT 2.
SET obt1 TO SHIP:ORBIT.

PRINT " ".
PRINT "================================================".
PRINT "Post-burn orbit:".
PRINT "  SMA   = " + ROUND(obt1:SEMIMAJORAXIS, 1) + " m"
       + "   ΔSMA = " + ROUND(obt1:SEMIMAJORAXIS - sma0, 2) + " m".
PRINT "  ecc   = " + ROUND(obt1:ECCENTRICITY, 6)
       + "   Δecc = " + ROUND(obt1:ECCENTRICITY - ecc0, 6).
PRINT "  inc   = " + ROUND(obt1:INCLINATION, 4) + " deg"
       + "   Δinc = " + ROUND(obt1:INCLINATION - inc0, 4) + " deg".
PRINT "  LAN   = " + ROUND(obt1:LAN, 3) + " deg"
       + "   ΔLAN = " + ROUND(obt1:LAN - lan0, 3) + " deg".
PRINT "================================================".

// ---- Verification --------------------------------------------------
SET inc_err TO ABS((obt1:INCLINATION - inc0) - tilt_deg).
SET sma_err TO ABS(obt1:SEMIMAJORAXIS - sma0).

PRINT " ".
IF inc_err < 0.1 {
    PRINT "✓ Inclination change matches target within 0.1 deg.".
} ELSE {
    PRINT "✗ Inclination change off by " + ROUND(inc_err, 3) + " deg.".
}
IF sma_err < 5000 {
    PRINT "✓ SMA preserved within 5 km (no leak).".
} ELSE {
    PRINT "✗ SMA leaked by " + ROUND(sma_err, 1) + " m. Check burn-vector projection.".
}

REMOVE burn_node.
PRINT " ".
PRINT "Script done.".
