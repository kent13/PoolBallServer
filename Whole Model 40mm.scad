// "Pool Ball Server" - 3-Piece Modular Switchback Track + 50mm Level Track + Off-Ramps (Straight, 23° & 45° Left/Right)
// Includes:
//   1. 3-Piece Switchback Track (all pieces <= 208mm long, reassembled via tapered drop-in dovetail wedges):
//      - Piece 1: Upper Straight Track (208mm incl. wedges)
//      - Piece 2: Helical 180° U-Turn Section (191mm)
//      - Piece 3: Lower Straight Track (208mm incl. wedges)
//   2. Separate 50mm Straight & Level Extension Track (with tapered dovetail wedges & sockets)
//   3. Separate 80mm Table Delivery Off-Ramps: Straight, 23° Left/Right, and 45° Left/Right (with tapered dovetail wedges)
// Features: Base flat on table (Z=0), constant horizontal floor at Z=10mm on track sections, 38mm gap, 2mm chamfers
//           Tapered vertical-wedge dovetails modeled from "Dovetail test .5 gap.stl" (8mm deep, 10mm tall, drop-in lock)
// Ball Diameter: 57.15 mm

// ==========================================
// RENDER SELECTION
// ==========================================
render_part = 10;
// 1  = Track Piece 1: Upper Straight Track Only (208mm incl. wedges)
// 2  = Track Piece 2: Helical U-Turn Section Only (191mm, sockets on both legs)
// 3  = Track Piece 3: Lower Straight Track Only (208mm incl. wedges, exit sockets at Y=0)
// 4  = 50mm Straight & Level Extension Track Only (wedges on entry, sockets on exit)
// 5  = 80mm Straight Off-Ramp Only (with dovetail wedges on entry)
// 6  = 80mm Curved Off-Ramp (23° Left) Only
// 7  = 80mm Curved Off-Ramp (23° Right) Only
// 8  = 80mm Curved Off-Ramp (45° Left) Only
// 9  = 80mm Curved Off-Ramp (45° Right) Only
// 10 = Full Assembly View: 3 Track Pieces + 50mm Level Track + All 5 Off-Ramps + All 3 Damper Ramps
// 11 = Separated Export Layout: All Printable Parts spaced >=17mm apart on Z=0 for Slicer "Split to Objects"
// 12 = Adjustable-Slope Damper Off-Ramp: 80mm Slotted Frame Only (dovetail wedges on entry)
// 13 = Adjustable-Slope Damper Off-Ramp: Hinged Floor Deck + 5-Step Wedge (print-flat pair)
// 14 = Adjustable-Slope Damper Off-Ramp: Assembled Preview (Frame + Deck + Wedge at Step 3 + ghost ball)
// 15 = Rubber-Band / O-Ring Brake Off-Ramp (Option #1): 80mm Single-Piece Ramp (5 band stations + bottom grooves)
// 16 = S-Jog "Catch & Trickle" Off-Ramp (Option #4): Main S-Jog Chute Body Only (dovetail wedges on entry)
// 17 = S-Jog "Catch & Trickle" Off-Ramp (Option #4): Drop-In Bumper Insert Pair (2x, print-flat)
// 18 = S-Jog "Catch & Trickle" Off-Ramp (Option #4): Assembled Preview (Body + 2 Inserts + ghost balls)

// ==========================================
// PARAMETERS
// ==========================================
sb_track_length = 270;  
slope_angle = 3;     
turn_radius = 40;       
u_turn_leg = 55;        
track_elevation = 5; 
floor_z = 10;              // Constant horizontal floor height above Z = 0 on main & level tracks
track_split_y = -200;      // Split plane dividing 391mm switchback into 3 pieces (208mm, 191mm, 208mm <= 250mm)
level_track_length = 50;   // 50mm straight and level track section between switchback exit and off-ramp
off_ramp_length = 80;      // Centerline arc length for both straight and curved off-ramps
curved_ramp_angle_23 = 23; // Deflection angle (degrees) for 23° Left and Right curved off-ramps
curved_ramp_angle_45 = 45; // Deflection angle (degrees) for 45° Left and Right curved off-ramps

// Tapered Dovetail Alignment Wedge Parameters (matched to "Dovetail test .5 gap.stl")
// Drop-in vertical wedge: narrower at Z=0 (table), wider at Z=10 (floor) by 1.0667x (~0.5mm width taper)
dovetail_x_offsets = [-11, 11]; // Dual wedges under 38mm floor (change to [0] for a single centered wedge)
dovetail_depth = 8.0;           // Male tongue protrusion length (mm)
dovetail_socket_depth = 8.1;    // Female socket depth (+0.1mm end clearance)
dovetail_z_scale = 1.0667;      // Vertical wedge taper ratio from Z=0 to Z=10mm (exact STL ratio)
dovetail_flank_slope = 0.1785;  // Horizontal dovetail flare slope at Z=0 (~10.12 deg per side)
dovetail_male_neck = 2.335;     // Male half-width at root (v=0, Z=0)
dovetail_female_neck = 2.371;   // Female half-width at root (v=0, Z=0) -> exact STL flank fit
dovetail_extra_gap = 0.0;       // Increase (e.g. 0.05 or 0.10) to loosen fit if needed for your printer/filament
dovetail_tip_r = 1.5;           // Male outer corner fillet radius & female entry mouth flare radius (mm)
dovetail_inner_r = 0.3;         // Female back corner fillet & male root fillet radius (mm)

// Precision drop height calculations for continuous 3-degree rail slope
drop_height = sb_track_length * sin(slope_angle);
leg_drop = u_turn_leg * sin(slope_angle);
turn_drop = 3.14159265 * turn_radius * sin(slope_angle);
total_u_turn_drop = (2 * leg_drop) + turn_drop;

// ==========================================
// 1. SWITCHBACK TRACK PROFILES
// ==========================================
// Top of rails at local Y = 20 with 2mm chamfers (19->21, 18->20).
// Outer base extends down to Y = -100 and is cleanly trimmed flat at Z = 0 (table level).
module sb_track_outer() {
    polygon(points=[
        [-26, -100], [26, -100], 
        [26, 20], [-26, 20]
    ]);
}

// Inner channel cuts (Split into three convex polygons to preserve the 2mm chamfers during hull)
// cut_main(z_pos) extends down to (floor_z - z_pos) so the floor sits at a constant Z = 10mm everywhere!
module cut_main(z_pos) {
    polygon(points=[[-19, 25], [19, 25], [19, floor_z - z_pos], [-19, floor_z - z_pos]]);
}
module cut_left() {
    polygon(points=[[-21, 25], [-19, 25], [-19, 18], [-21, 20]]);
}
module cut_right() {
    polygon(points=[[19, 25], [21, 25], [21, 20], [19, 18]]);
}

// Helper to place a vertical (plumb) 2D slice at any point along the switchback path
module place_track_slice(x_pos, y_pos, z_pos, z_rot) {
    translate([x_pos, y_pos, z_pos])
    rotate([0, 0, z_rot])
    rotate([90, 0, 0])
    linear_extrude(0.01, center=true)
    children();
}

// Tapered Dovetail Alignment Wedges & Sockets (matched to "Dovetail test .5 gap.stl")
// Local 2D: X = width across track, Y = depth from joint face (0 to dovetail_depth)
module dovetail_male_2d() {
    w0 = dovetail_male_neck;
    w1 = dovetail_male_neck + dovetail_flank_slope * dovetail_depth;
    // Clip cleanly so male tongue only extends from v = -0.02 (watertight weld into face) to +dovetail_depth
    intersection() {
        translate([-15, -0.02]) square([30, dovetail_depth + 1]);
        // Small 0.3mm root fillet at v = 0 where neck joins the flat face
        offset(r = -dovetail_inner_r, $fn = 24)
        offset(r =  dovetail_inner_r, $fn = 24)
        union() {
            // Backing wall inside parent body for root fillet generation
            translate([-4, -3]) square([8, 3]);
            // Rounded-tip dovetail trapezoid (1.5mm outer tip corner fillets)
            offset(r =  dovetail_tip_r, $fn = 36)
            offset(r = -dovetail_tip_r, $fn = 36)
            polygon(points=[
                [-w0 - dovetail_flank_slope * (-2.0), -2.0],
                [ w0 + dovetail_flank_slope * (-2.0), -2.0],
                [ w1, dovetail_depth],
                [-w1, dovetail_depth]
            ]);
        }
    }
}

module dovetail_female_2d() {
    w0 = dovetail_female_neck + dovetail_extra_gap;
    w1 = w0 + dovetail_flank_slope * dovetail_socket_depth;
    // Clip cleanly from v = -0.5 (clean punch through mating face) to socket back wall
    intersection() {
        translate([-15, -0.5]) square([30, dovetail_socket_depth + 2]);
        // Generous 1.5mm entry mouth flare at v = 0 (exact STL entry profile)
        offset(r = -dovetail_tip_r, $fn = 36)
        offset(r =  dovetail_tip_r, $fn = 36)
        union() {
            // Wide exterior mouth block for entry flare generation
            translate([-12, -5]) square([24, 5]);
            // Socket cavity with 0.3mm back corner fillets
            offset(r =  dovetail_inner_r, $fn = 24)
            offset(r = -dovetail_inner_r, $fn = 24)
            polygon(points=[
                [-w0 - dovetail_flank_slope * (-0.5), -0.5],
                [ w0 + dovetail_flank_slope * (-0.5), -0.5],
                [ w1, dovetail_socket_depth],
                [-w1, dovetail_socket_depth]
            ]);
        }
    }
}

// Place vertically tapered dovetail wedges (male) or sockets (female) at any (x_center, y_joint) joint.
// Male wedges protrude toward -Y (into upstream socket); female sockets cut toward -Y (into track body).
module dovetail_wedges_at(y_joint = 0, is_socket = false, x_center = -turn_radius) {
    ds = (dovetail_z_scale - 1.0) / floor_z;
    for (dx = dovetail_x_offsets) {
        translate([x_center + dx, y_joint, 0])
        rotate([0, 0, 180]) {
            if (is_socket) {
                // Extend +/-0.2mm in Z with exact taper continuity to prevent coplanar boolean artifacts
                s_bot = 1.0 - 0.2 * ds;
                s_top = 1.0 + (floor_z + 0.2) * ds;
                translate([0, 0, -0.2])
                linear_extrude(height = floor_z + 0.4, scale = [s_top / s_bot, 1.0], convexity = 4)
                    scale([s_bot, 1.0])
                    dovetail_female_2d();
            } else {
                linear_extrude(height = floor_z, scale = [dovetail_z_scale, 1.0], convexity = 4)
                    dovetail_male_2d();
            }
        }
    }
}

// ==========================================
// 2. SWITCHBACK TRACK (3 MODULAR PIECES <= 250mm EACH)
// ==========================================
// Internal continuous geometry used to slice all 3 pieces with exact 3-degree slope continuity
module unified_switchback_track_body() {
    upper_start_z = track_elevation + 2*drop_height + total_u_turn_drop;
    uturn_start_z = track_elevation + drop_height + total_u_turn_drop;
    lower_end_z   = track_elevation;
    
    steps = 60;
    step_angle = 180 / steps;
    step_drop = turn_drop / steps;

    function u_slice_z(i) = uturn_start_z - leg_drop - i*step_drop;

    module place_u_slice(i) {
        translate([0, -sb_track_length - u_turn_leg, u_slice_z(i)])
        rotate([0, 0, -i * step_angle])
        translate([turn_radius, 0, 0])
        rotate([90, 0, 0])
        linear_extrude(0.01, center=true)
        children();
    }

    difference() {
        // 1. Continuous solid outer body from Upper Entry -> Leg 1 -> Helical Turn -> Leg 2 -> Lower Exit
        union() {
            // Upper Straight Track + U-Turn Leg 1 Outer
            hull() {
                place_track_slice(turn_radius, 0, upper_start_z, 0) sb_track_outer();
                place_u_slice(0) sb_track_outer();
            }
            // Helical 180-Degree Turn Outer
            for(i = [0 : steps - 1]) {
                hull() {
                    place_u_slice(i) sb_track_outer();
                    place_u_slice(i+1) sb_track_outer();
                }
            }
            // U-Turn Leg 2 + Lower Straight Track Outer
            hull() {
                place_u_slice(steps) sb_track_outer();
                place_track_slice(-turn_radius, 0, lower_end_z, 180) sb_track_outer();
            }
        }

        // 2. Continuous inner channel cut (Flat horizontal floor at Z = 10mm, rails sloping at 3 degrees)
        union() {
            upper_cut_z = upper_start_z + tan(slope_angle);
            lower_cut_z = lower_end_z - tan(slope_angle);

            // Upper Straight + Leg 1 Cut
            hull() {
                place_track_slice(turn_radius, 1, upper_cut_z, 0) cut_main(upper_cut_z);
                place_u_slice(0) cut_main(u_slice_z(0));
            }
            hull() {
                place_track_slice(turn_radius, 1, upper_cut_z, 0) cut_left();
                place_u_slice(0) cut_left();
            }
            hull() {
                place_track_slice(turn_radius, 1, upper_cut_z, 0) cut_right();
                place_u_slice(0) cut_right();
            }

            // Helical 180-Degree Cut
            for(i = [0 : steps - 1]) {
                hull() { place_u_slice(i) cut_main(u_slice_z(i)); place_u_slice(i+1) cut_main(u_slice_z(i+1)); }
                hull() { place_u_slice(i) cut_left(); place_u_slice(i+1) cut_left(); }
                hull() { place_u_slice(i) cut_right(); place_u_slice(i+1) cut_right(); }
            }

            // Leg 2 + Lower Straight Cut
            hull() {
                place_u_slice(steps) cut_main(u_slice_z(steps));
                place_track_slice(-turn_radius, 1, lower_cut_z, 180) cut_main(lower_cut_z);
            }
            hull() {
                place_u_slice(steps) cut_left();
                place_track_slice(-turn_radius, 1, lower_cut_z, 180) cut_left();
            }
            hull() {
                place_u_slice(steps) cut_right();
                place_track_slice(-turn_radius, 1, lower_cut_z, 180) cut_right();
            }
        }

        // 3. Flat table base cut at Z = 0 along the entire length of the track
        translate([-200, -sb_track_length - u_turn_leg - turn_radius - 100, -200])
            cube([400, sb_track_length + u_turn_leg + turn_radius + 200, 200]);
    }
}

// Piece 1: Upper Straight Track (X = +40, Y = 0 to -200, total length = 208mm incl. wedges)
module track_piece_1_upper() {
    union() {
        intersection() {
            unified_switchback_track_body();
            translate([0, track_split_y, -10])
                cube([200, -track_split_y + 20, 200]);
        }
        // Protruding male dovetail wedges at Y = -200 that drop into Piece 2 (U-Turn) upper sockets
        dovetail_wedges_at(track_split_y, is_socket = false, x_center = turn_radius);
    }
}

// Piece 2: Helical 180° U-Turn Section (Y = -200 to -391, total length = 191mm, width = 132mm)
module track_piece_2_uturn() {
    difference() {
        intersection() {
            unified_switchback_track_body();
            translate([-200, -500, -10])
                cube([400, 500 + track_split_y, 200]);
        }
        // Female dovetail sockets at Y = -200 on both Upper (+40) and Lower (-40) legs
        dovetail_wedges_at(track_split_y, is_socket = true, x_center =  turn_radius);
        dovetail_wedges_at(track_split_y, is_socket = true, x_center = -turn_radius);
    }
}

// Piece 3: Lower Straight Track (X = -40, Y = -200 to 0, total length = 208mm incl. wedges)
module track_piece_3_lower() {
    union() {
        difference() {
            intersection() {
                unified_switchback_track_body();
                translate([-200, track_split_y, -10])
                    cube([200, -track_split_y + 20, 200]);
            }
            // Female dovetail sockets at exit face (Y = 0) to accept 50mm Level Track or Off-Ramps
            dovetail_wedges_at(0, is_socket = true, x_center = -turn_radius);
        }
        // Protruding male dovetail wedges at Y = -200 that drop into Piece 2 (U-Turn) lower sockets
        dovetail_wedges_at(track_split_y, is_socket = false, x_center = -turn_radius);
    }
}

// ==========================================
// 3. SEPARATE 50mm STRAIGHT & LEVEL TRACK SECTION
// ==========================================
// Fits between the end of the Unified Switchback Track (Y = 0) and the 80mm Off-Ramp (Y = 50).
// Maintains a constant horizontal rail height (Z = 25mm), 38mm inner gap, 2mm chamfers,
// and constant horizontal floor (Z = 10mm), with dovetail wedges at Y = 0 and sockets at Y = 50.
module straight_level_track_50mm() {
    level_z = track_elevation; // Constant 5mm elevation -> rail top at Z=25mm, floor at Z=10mm

    union() {
        difference() {
            // 1. Outer body (constant level height from Y = 0 to Y = 50)
            hull() {
                place_track_slice(-turn_radius, 0, level_z, 180) sb_track_outer();
                place_track_slice(-turn_radius, level_track_length, level_z, 180) sb_track_outer();
            }

            // 2. Inner channel cut (constant Z = 10mm floor, 38mm inner gap, 2mm chamfers)
            union() {
                hull() {
                    place_track_slice(-turn_radius, -0.1, level_z, 180) cut_main(level_z);
                    place_track_slice(-turn_radius, level_track_length + 0.1, level_z, 180) cut_main(level_z);
                }
                hull() {
                    place_track_slice(-turn_radius, -0.1, level_z, 180) cut_left();
                    place_track_slice(-turn_radius, level_track_length + 0.1, level_z, 180) cut_left();
                }
                hull() {
                    place_track_slice(-turn_radius, -0.1, level_z, 180) cut_right();
                    place_track_slice(-turn_radius, level_track_length + 0.1, level_z, 180) cut_right();
                }
            }

            // 3. Tapered dovetail alignment sockets at the exit end (Y = 50) to accept any Off-Ramp
            dovetail_wedges_at(level_track_length, is_socket = true);

            // 4. Flat table base cut at Z = 0
            translate([-200, -50, -200])
                cube([400, level_track_length + 100, 200]);
        }

        // 5. Protruding dovetail wedges at the entry end (Y = 0) that drop into the Switchback Track sockets
        dovetail_wedges_at(0, is_socket = false);
    }
}

// ==========================================
// 4. SEPARATE 80mm TABLE DELIVERY OFF-RAMPS (STRAIGHT, 23° & 45° LEFT/RIGHT)
// ==========================================
// Mates to either the 50mm Straight Level Track exit or directly to the Lower Track exit
// (where rail top is Z = 25, floor is Z = 10) and slopes down over 80mm to deliver
// the ball smoothly onto the table surface (Z = 0).
module off_ramp_80mm() {
    ramp_len = off_ramp_length;
    start_z = track_elevation; // Matches level track exit (5mm -> rail top at 25mm, chamfer bottom at 23mm)
    // At exit (Y = ramp_len), rail top drops to Z = 4mm (side guide), and floor drops to Z = 0.8mm lip
    end_z = -16;               // Local Y=20 + (-16) = 4mm side guide wall height at table delivery end

    // Custom cut at the table exit end (Y = ramp_len): brings floor down to Z = 0.8mm
    module ramp_exit_cut_main() {
        polygon(points=[[-19, 25], [19, 25], [19, 0.8 - end_z], [-19, 0.8 - end_z]]);
    }

    union() {
        difference() {
            // 1. Outer body sloping from track exit profile height (Z=25) down to 4mm table delivery guides
            hull() {
                place_track_slice(-turn_radius, 0, start_z, 180) sb_track_outer();
                place_track_slice(-turn_radius, ramp_len, end_z, 180) sb_track_outer();
            }

            // 2. Inner channel & sloping floor cut (from Z = 10mm at Y = 0 down to Z = 0.8mm at Y = ramp_len)
            union() {
                hull() {
                    place_track_slice(-turn_radius, -0.1, start_z, 180) cut_main(start_z);
                    place_track_slice(-turn_radius, ramp_len + 0.1, end_z, 180) ramp_exit_cut_main();
                }
                hull() {
                    place_track_slice(-turn_radius, -0.1, start_z, 180) cut_left();
                    place_track_slice(-turn_radius, ramp_len + 0.1, end_z, 180) cut_left();
                }
                hull() {
                    place_track_slice(-turn_radius, -0.1, start_z, 180) cut_right();
                    place_track_slice(-turn_radius, ramp_len + 0.1, end_z, 180) cut_right();
                }
            }

            // 3. Flat table base cut at Z = 0
            translate([-200, -50, -200])
                cube([400, ramp_len + 100, 200]);
        }

        // 4. Protruding dovetail wedges at Y = 0 that drop into the 50mm Level Track (or Main Track) sockets
        dovetail_wedges_at(0, is_socket = false);
    }
}

// Parametric curved off-ramp:
//   curve_dir = -1 -> curves to the LEFT  (-X as ball exits along +Y)
//   curve_dir = +1 -> curves to the RIGHT (+X as ball exits along +Y)
module curved_off_ramp(angle_deg = curved_ramp_angle_23, curve_dir = 1, arc_len = off_ramp_length) {
    start_z = track_elevation; // 5mm -> rail top at Z = 25mm, floor at Z = 10mm
    end_z = -16;               // Rail top at Z = 4mm, floor at Z = 0.8mm at table exit
    exit_floor_z = 0.8;

    // Circular arc centerline radius so total centerline travel equals arc_len
    // (80mm @ 23° -> R ≈ 199.3mm; 80mm @ 45° -> R ≈ 101.9mm)
    rad = arc_len / (angle_deg * PI / 180);
    steps = max(24, ceil(angle_deg));

    function frac(i) = i / steps;
    function ang(i)  = frac(i) * angle_deg;
    function z_at(t) = start_z + t * (end_z - start_z);
    function flr_at(t) = floor_z + t * (exit_floor_z - floor_z);

    module cut_main_at(t) {
        z_cur = z_at(t);
        f_cur = flr_at(t);
        polygon(points=[[-19, 25], [19, 25], [19, f_cur - z_cur], [-19, f_cur - z_cur]]);
    }

    module place_arc_slice(i, extra_s = 0) {
        t = frac(i);
        a = ang(i);
        // Base point on circular arc starting tangent to +Y at (-turn_radius, 0)
        x_base = -turn_radius + curve_dir * rad * (1 - cos(a));
        y_base = rad * sin(a);
        // Optional tangent extension for clean boolean openings at entry (i=0) and exit (i=steps)
        tx = curve_dir * sin(a);
        ty = cos(a);
        place_track_slice(x_base + extra_s * tx, y_base + extra_s * ty, z_at(t), 180 - curve_dir * a)
            children();
    }

    union() {
        difference() {
            // 1. Curved outer body sloping smoothly from Z=25 down to Z=4 over the arc
            union() {
                for (i = [0 : steps - 1]) {
                    hull() {
                        place_arc_slice(i) sb_track_outer();
                        place_arc_slice(i + 1) sb_track_outer();
                    }
                }
            }

            // 2. Curved inner channel & floor cut (38mm gap + 2mm chamfers preserved via convex hulls)
            union() {
                for (i = [0 : steps - 1]) {
                    s0 = (i == 0) ? -0.2 : 0;
                    s1 = (i == steps - 1) ? 0.2 : 0;
                    hull() {
                        place_arc_slice(i, s0) cut_main_at(frac(i));
                        place_arc_slice(i + 1, s1) cut_main_at(frac(i + 1));
                    }
                    hull() {
                        place_arc_slice(i, s0) cut_left();
                        place_arc_slice(i + 1, s1) cut_left();
                    }
                    hull() {
                        place_arc_slice(i, s0) cut_right();
                        place_arc_slice(i + 1, s1) cut_right();
                    }
                }
            }

            // 3. Flat table base cut at Z = 0
            translate([-200, -50, -200])
                cube([400, arc_len + 100, 200]);
        }

        // 4. Protruding dovetail wedges at Y = 0 that drop into the 50mm Level Track (or Main Track) sockets
        dovetail_wedges_at(0, is_socket = false);
    }
}

module off_ramp_23deg_left()  { curved_off_ramp(curved_ramp_angle_23, -1, off_ramp_length); }
module off_ramp_23deg_right() { curved_off_ramp(curved_ramp_angle_23,  1, off_ramp_length); }
module off_ramp_45deg_left()  { curved_off_ramp(curved_ramp_angle_45, -1, off_ramp_length); }
module off_ramp_45deg_right() { curved_off_ramp(curved_ramp_angle_45,  1, off_ramp_length); }

// ==========================================
// 4B. ADJUSTABLE-SLOPE DAMPER OFF-RAMP: HINGED FLOOR DECK + 5-STEP SLIDING WEDGE (100% 3D-PRINTED)
// ==========================================
// Built on the 80mm Straight Off-Ramp (with dovetail wedges at Y = 0).
// A hinged ramp floor pivots at the table exit (Y = 74) and rests on a self-locking 5-step
// sliding wedge passing through a transverse tunnel (Y = 16..34):
//   Step 1 (1.5mm): Deck low -> ball clears freely at full speed
//   Step 2 (3.0mm): Light mid-ramp floor transition
//   Step 3 (4.5mm): Ball lifts onto shallow floor deck (moderate damping)
//   Step 4 (6.0mm): Gentle deceleration crest
//   Step 5 (7.5mm): Maximum deceleration crest / gentle roll-out (add felt strip on deck for extra drag)
adj_tunnel_y0 = 16;
adj_tunnel_y1 = 34;          // 18mm tunnel width along Y
adj_base_thick = 2.0;        // Solid bottom baseplate (Z = 0 to 2.0mm)
adj_tunnel_h = 8.0;          // Tunnel roof at Z = 10.0mm (leaves >=6mm solid rail wall above)
adj_hinge_y = 74;
adj_hinge_z = 3.0;
adj_wedge_steps = [1.5, 3.0, 4.5, 6.0, 7.5]; // 5 self-locking flat landings

module off_ramp_adj_slope_frame() {
    cx = -turn_radius;
    difference() {
        // Base 80mm Straight Off-Ramp (includes Y = 0 dovetail wedges)
        off_ramp_80mm();

        // 1. Open inner floor bay (Y = 12 to 76) down to solid 2.0mm baseplate (Z = 2.0)
        translate([cx - 19, 12, adj_base_thick])
            cube([38, 64, 30]);

        // 2. Transverse wedge tunnel through both side walls (Z = 2.0 to 10.0mm, Y = 16 to 34)
        translate([cx - 30, adj_tunnel_y0, adj_base_thick])
            cube([60, adj_tunnel_y1 - adj_tunnel_y0, adj_tunnel_h]);

        // 3. Open-top hinge pin cradles in both inner side walls at Y = 74, Z = 3.0
        for (sx = [-1, 1]) {
            px = cx + (sx > 0 ? 18.5 : -21.5);
            // Round hinge bearing pocket (d = 3.6mm for 3.0mm pin)
            translate([px, adj_hinge_y, adj_hinge_z])
                rotate([0, 90, 0]) cylinder(h = 3.0, d = 3.6, $fn = 24);
            // Open-top drop-in entry slot
            translate([px, adj_hinge_y - 1.8, adj_hinge_z])
                cube([3.0, 3.6, 15]);
        }
    }
}

// Separate Hinged Floor Deck:
// Narrow 12mm centerline contact tongue over the wedge tunnel (Y = 12.5..35.5) guarantees
// the deck rides cleanly on ONLY ONE selected wedge landing at a time, then widens to
// 36.8mm (Y = 35.5..78) with integral 3.0mm pivot pins at Y = 74.
module adj_slope_floor_deck() {
    cx = -turn_radius;
    deck_t = 3.5;

    union() {
        // 1. Narrow 12mm centerline contact tongue over wedge zone (Y = 12.5 to 36)
        //    (Ball is centered at X = 0 by the 38mm side rails)
        translate([cx - 6.0, 12.5, 0])
            cube([12.0, 24.0, deck_t]);

        // 2. Smooth flared transition into full-width ramp deck (Y = 35 to 74)
        hull() {
            translate([cx - 6.0, 35.0, 0]) cube([12.0, 1.0, deck_t]);
            translate([cx - 18.4, 41.0, 0]) cube([36.8, 1.0, deck_t]);
        }
        translate([cx - 18.4, 41.0, 0])
            cube([36.8, 33.0, deck_t]);

        // 3. Tapered exit toe-lip (Y = 74 to 78.5) stays smooth near table level
        hull() {
            translate([cx - 18.4, 73.5, 0]) cube([36.8, 0.5, deck_t]);
            translate([cx - 18.4, 78.5, 0]) cube([36.8, 0.5, 0.8]);
        }

        // 4. Integral 3.0mm Pivot Pins at Y = 74 (centered at Z = 1.5 so bottom touches Z = 0 flat on print bed)
        translate([cx, adj_hinge_y, 1.5])
            rotate([0, 90, 0]) cylinder(h = 41.6, d = 3.0, center = true, $fn = 24);

        // 5. Subtle 0.4mm transverse grip/friction ribs along rolling face (also anchors felt tape)
        for (ry = [16 : 6 : 68]) {
            rw = (ry < 38) ? 10.0 : 32.0;
            translate([cx - rw/2, ry, deck_t])
                cube([rw, 1.2, 0.4]);
        }
    }
}

// Separate 5-Step Self-Locking Sliding Adjustment Wedge:
// Width = 17.2mm (slides smoothly in 18mm tunnel). Each landing is 14mm wide (+2mm ramp = 16mm pitch).
module adj_slope_wedge() {
    wedge_w = 17.2;     // Fits inside 18.0mm Y tunnel (0.4mm clearance per side)
    step_flat = 14.0;   // Wider than 12mm deck tongue so tongue sits squarely on 1 step only
    step_ramp = 2.0;    // Smooth transition between steps
    pitch = step_flat + step_ramp; // 16mm per step -> 5 steps = 80mm active span
    lead_len = 8.0;     // Thin entry lead-in
    grip_len = 18.0;    // Finger pull/push handle on the right (+X)

    // 2D side profile in (X = travel, Y = height), then extruded along Y (width = 17.2mm)
    pts = [
        [0, 0],
        [lead_len + 5 * pitch + grip_len, 0],
        // Finger grip handle with raised stop tab at far right
        [lead_len + 5 * pitch + grip_len, 10.5],
        [lead_len + 5 * pitch + grip_len - 4, 10.5],
        [lead_len + 5 * pitch + grip_len - 4, adj_wedge_steps[4]],
        // Step 5 (7.5mm)
        [lead_len + 4 * pitch + step_ramp, adj_wedge_steps[4]],
        // Step 4 (6.0mm)
        [lead_len + 4 * pitch, adj_wedge_steps[3]],
        [lead_len + 3 * pitch + step_ramp, adj_wedge_steps[3]],
        // Step 3 (4.5mm)
        [lead_len + 3 * pitch, adj_wedge_steps[2]],
        [lead_len + 2 * pitch + step_ramp, adj_wedge_steps[2]],
        // Step 2 (3.0mm)
        [lead_len + 2 * pitch, adj_wedge_steps[1]],
        [lead_len + 1 * pitch + step_ramp, adj_wedge_steps[1]],
        // Step 1 (1.5mm)
        [lead_len + 1 * pitch, adj_wedge_steps[0]],
        [lead_len, adj_wedge_steps[0]],
        // Thin entry bevel
        [0, 0.8]
    ];

    // Extrude along Y centered on tunnel midpoint (Y = 25), resting flat on Z = 0
    translate([0, adj_tunnel_y0 + (adj_tunnel_y1 - adj_tunnel_y0)/2 + wedge_w/2, 0])
    rotate([90, 0, 0])
    linear_extrude(height = wedge_w)
        polygon(points = pts);
}

// Reusable assembled view for the Adjustable-Slope Damper Off-Ramp (used in Full Assembly & preview)
module off_ramp_adj_slope_assembled(show_ball = false) {
    color("mediumaquamarine") off_ramp_adj_slope_frame();
    // Hinged floor deck tilted around hinge (Y = 74, Z = 3.0) resting on Step 3 (Z_bot = 2.0 + 4.5 = 6.5mm at Y = 25)
    tilt_ang = atan2((adj_base_thick + adj_wedge_steps[2]) - (adj_hinge_z - 1.5), adj_hinge_y - 25);
    color("gold")
        translate([0, adj_hinge_y, adj_hinge_z])
        rotate([-tilt_ang, 0, 0])
        translate([0, -adj_hinge_y, -1.5])
            adj_slope_floor_deck();
    // 5-Step wedge centered with Step 3 (center at X_local = 8 + 2*16 + 9 = 49mm) under X = -turn_radius
    color("coral")
        translate([-turn_radius - 49, 0, adj_base_thick])
            adj_slope_wedge();
    if (show_ball) {
        %color("white", 0.45) translate([-turn_radius, 25, 38.6]) sphere(d = 57.15, $fn = 48);
    }
}

// ==========================================
// 4C. OPTION #1 — RUBBER-BAND / O-RING "SPEED-STRIP" BRAKE OFF-RAMP (SINGLE PIECE)
// ==========================================
// Built on the 80mm Straight Off-Ramp (with dovetail wedges at Y = 0).
// Features 5 transverse band stations (Y = 20, 32, 44, 56, 68mm):
//   - Rail notches cut down to exact (ball_bottom + 1.2mm) so each stretched rubber band/O-ring
//     deflects cleanly under the 170g pool ball and absorbs kinetic energy with ZERO sidespin.
//   - 1.2mm underside recess grooves along Z = 0 so wrapped bands sit flush without rocking on the table.
//   - Outer tie-off cleats at X = +/-26 so shorter bands can also be hooked directly side-to-side.
// Tune exit speed in seconds: 0 bands (fast), 1-2 bands (medium), 3-5 bands (gentle crawl).
rb_stations_y = [20, 32, 44, 56, 68];
rb_notch_w = 2.6;
rb_bottom_groove_d = 1.2;

function rb_rail_top_z(y) = 25 - (y / off_ramp_length) * 21;
function rb_floor_z(y)    = 10 - (y / off_ramp_length) * 9.2;
function rb_ball_bot_z(y) = max((rb_rail_top_z(y) - 1.0) - 8.17, rb_floor_z(y));
function rb_band_seat_z(y) = rb_ball_bot_z(y) + 1.2; // +1.2mm positive engagement into ball bottom

module off_ramp_80mm_rubber_band_brake() {
    cx = -turn_radius;
    difference() {
        union() {
            // Base 80mm Straight Off-Ramp (includes Y = 0 dovetail wedges)
            off_ramp_80mm();

            // Outer side tie-off cleats at each station (100% mirror-symmetric, prints support-free)
            for (sy = rb_stations_y) {
                cz = min(rb_band_seat_z(sy), rb_rail_top_z(sy) - 2.2);
                for (sx = [-1, 1]) {
                    hull() {
                        translate([cx + sx * 25.5, sy, max(1.6, cz - 2.2) + 1.6])
                            cube([1.4, 5.2, 3.2], center = true);
                        translate([cx + sx * 28.8, sy, max(2.2, cz - 0.8) + 1.0])
                            cube([1.4, 3.6, 2.0], center = true);
                    }
                    // Small retention lip on outer cleat tip
                    translate([cx + sx * 29.6, sy, max(2.0, cz - 1.2) + 1.3])
                        cube([1.2, 4.8, 2.6], center = true);
                }
            }
        }

        // Transverse rail notches (exact ball-bottom + 1.2mm) & underside Z=0 band recess grooves
        for (sy = rb_stations_y) {
            bz = rb_band_seat_z(sy);
            // 1. Left & right rail top notches seating the stretched rubber band across the 38mm channel
            for (sx = [-1, 1]) {
                nx = cx + (sx > 0 ? 18.5 : -27.5);
                // Rounded bottom notch cradle
                translate([nx, sy, bz + rb_notch_w/2])
                    rotate([0, 90, 0]) cylinder(h = 9.0, d = rb_notch_w, $fn = 20);
                // Open top slot through rail crest
                translate([nx, sy - rb_notch_w/2, bz + rb_notch_w/2])
                    cube([9.0, rb_notch_w, 25]);
            }

            // 2. Underside recessed groove (Z = 0 to 1.2mm) so full-wrap rubber bands never rock the ramp
            translate([cx - 32, sy - 2.2, -0.1])
                cube([64, 4.4, rb_bottom_groove_d + 0.1]);
        }
    }
}

// ==========================================
// 4D. OPTION #4 — S-JOG "CATCH & TRICKLE" SOFT-BUMPER OFF-RAMP (JOGS LEFT)
// ==========================================
// Built with matching Y = 0 dovetail wedges. Ball rolls off the track's 38mm chamfered rails
// cleanly into a 63mm-wide walled S-jog chute that jogs to the LEFT (-X) and exits straight (+Y):
//   - Open 63mm upper entry corridor above the sloping rails (Y = 0..54): zero obstruction
//   - Bumper #1 (angled ~43 deg at Y=64): absorbs 75-85% of drop momentum & redirects LEFT (-X)
//   - Gentle 1.9-deg downhill jog floor (Z = 3.2 -> 1.6mm): guarantees zero stalling
//   - Bumper #2 (on left wall at X=-76, Y=98): absorbs sideways velocity & aligns ball straight (+Y)
//   - Gentle 1.4-deg exit chute (Y = 98 -> 140, Z = 1.6 -> 0.6mm): soft crawl onto table
// Both bumpers have vertical drop-in slots accepting identical Bumper Pad Inserts (wrap rubber bands
// around the inserts OR stick 2-3mm craft foam / adhesive felt / neoprene to dial exit speed).
sjog_r_in  = 31.5;   // 63mm inner chute width (57.15mm ball + 5.85mm clearance -> zero corner binding)
sjog_wall  = 6.0;
sjog_r_out = sjog_r_in + sjog_wall; // 37.5mm outer wall radius
sjog_wall_h = 36.0;  // Equator height (~31mm) + 5mm lip so ball impacts squarely and never hops out

// Centerline waypoints [x, y, z_floor] — jogs 36mm to the LEFT (-X) as ball travels along +Y
sjog_p1 = [-turn_radius,      54, 3.5];
sjog_p2 = [-turn_radius,      64, 3.2];
sjog_p3 = [-turn_radius - 36, 98, 1.6];
sjog_p4 = [-turn_radius - 36, 140, 0.6];

// Jog direction geometry (P2 -> P3, up-and-left) for Bumper #1 alignment
sjog_dx = sjog_p3[0] - sjog_p2[0];            // -36
sjog_dy = sjog_p3[1] - sjog_p2[1];            // +34
sjog_len = sqrt(sjog_dx*sjog_dx + sjog_dy*sjog_dy);
sjog_nx  =  sjog_dy / sjog_len;               // Outward normal at Bumper #1 (+0.687, +X side)
sjog_ny  = -sjog_dx / sjog_len;               // Outward normal at Bumper #1 (+0.727, +Y side)
sjog_b1_rot = -atan2(sjog_nx, sjog_ny);       // ~ -43.36 deg -> maps local +Y to outward normal (nx, ny)

// Helper placing the Bumper #1 or Bumper #2 frame (local X = width, local Y = thickness outward, Z = height)
module place_sjog_bumper_1() {
    translate([sjog_p2[0] + sjog_r_in * sjog_nx, sjog_p2[1] + sjog_r_in * sjog_ny, sjog_p2[2]])
    rotate([0, 0, sjog_b1_rot])
        children();
}

module place_sjog_bumper_2() {
    // Left (-X) outer wall at P3: rotate +90 maps local +Y to outward (-1, 0), front face looks +X inward
    translate([sjog_p3[0] - sjog_r_in, sjog_p3[1] + 2, sjog_p3[2]])
    rotate([0, 0, 90])
        children();
}

// Drop-in Bumper Pad Carrier Plate (print 2x flat on Z = 0, zero supports).
// Wrap 1-3 rubber bands vertically in the top/bottom notches OR stick adhesive foam/felt on the front face!
module sjog_bumper_insert(print_flat = true) {
    bw = 34.0;   // Plate width
    bh = 31.0;   // Plate height (covers ball equator cleanly)
    bt = 3.0;    // Plate thickness

    module insert_upright() {
        difference() {
            union() {
                // Main carrier plate (sits in wall slot from local Y = -1.2 proud to +1.8 inside slot)
                translate([-bw/2, -1.2, 0])
                    cube([bw, bt, bh]);
                // Top finger pull lip (extends outward into +Y wall top for easy swap)
                translate([-bw/2, -1.2, bh - 2.0])
                    cube([bw, bt + 3.0, 2.0]);
            }
            // Top & bottom vertical rubber-band notches so bands wrap neatly without catching slot edges
            for (nx = [-9, 0, 9]) {
                translate([nx - 1.5, -2.0, -0.5]) cube([3.0, bt + 5.0, 2.5]);
                translate([nx - 1.5, -2.0, bh - 2.5]) cube([3.0, bt + 5.0, 3.0]);
            }
        }
    }

    if (print_flat) {
        // Rotate front face (local Y = -1.2) dead-flat onto Z = 0 -> zero overhangs, zero supports!
        translate([0, 0, 1.2])
        rotate([90, 0, 0])
            insert_upright();
    } else {
        insert_upright();
    }
}

module off_ramp_sjog_body() {
    cx = -turn_radius;
    y_trans = 28;
    z_trans = track_elevation - (y_trans / off_ramp_length) * 21; // -2.35 -> rail top at 17.65mm
    flr_trans = 6.8;

    module cut_main_trans() {
        polygon(points=[[-19, 25], [19, 25], [19, flr_trans - z_trans], [-19, flr_trans - z_trans]]);
    }

    module chute_cyl(p, r, h_top, z_bot = 0) {
        translate([p[0], p[1], z_bot])
            cylinder(h = h_top - z_bot, r = r, $fn = 48);
    }

    module bumper_housing_block() {
        // Reinforced flat backing housing behind each drop-in bumper slot
        translate([-21, -0.5, -4]) cube([42, 7.5, sjog_wall_h + 4]);
    }

    module bumper_slot_cut() {
        // Vertical drop-in slot (34.8mm wide x 3.6mm thick) + 30mm wide open front window for foam/band pad
        translate([-17.4, -1.5, 0.4]) cube([34.8, 3.6, sjog_wall_h + 5]);
        translate([-15.0, -4.0, 0.4]) cube([30.0, 4.0, sjog_wall_h + 5]);
    }

    union() {
        difference() {
            // 1. Unified Outer Body: Entry rail section (Y=0..28) + S-Jog Chute (P1->P2->P3->P4) + Bumper Housings
            union() {
                // Entry section matching track profile at Y = 0 (Z_rail=25, W=52) sloping to Y = 28 (Z_rail=17.65)
                hull() {
                    place_track_slice(cx, 0, track_elevation, 180) sb_track_outer();
                    place_track_slice(cx, y_trans, z_trans, 180) sb_track_outer();
                }
                // Flared outer transition from Y = 28 into the 63mm-ID S-jog chute at P1 (Y = 54)
                hull() {
                    place_track_slice(cx, y_trans, z_trans, 180) sb_track_outer();
                    chute_cyl(sjog_p1, sjog_r_out, sjog_wall_h, 0);
                }

                // S-Jog Chute Outer Walls (tapered gently down toward exit lip at P4)
                hull() {
                    chute_cyl(sjog_p1, sjog_r_out, sjog_wall_h, 0);
                    chute_cyl(sjog_p2, sjog_r_out, sjog_wall_h, 0);
                }
                hull() {
                    chute_cyl(sjog_p2, sjog_r_out, sjog_wall_h, 0);
                    chute_cyl(sjog_p3, sjog_r_out, sjog_wall_h, 0);
                }
                hull() {
                    chute_cyl(sjog_p3, sjog_r_out, sjog_wall_h, 0);
                    chute_cyl(sjog_p4, sjog_r_out, 10.0, 0);
                }

                // Reinforced Flat Bumper Housings at Bumper #1 and Bumper #2
                place_sjog_bumper_1() bumper_housing_block();
                place_sjog_bumper_2() bumper_housing_block();
            }

            // 2. Continuous Inner Channel & Open 63mm Ball Entry Corridor
            union() {
                // 2a. Entry 38mm chamfered rail cut (Y = 0 to 28, floor Z = 10 -> 6.8)
                hull() {
                    place_track_slice(cx, -0.2, track_elevation, 180) cut_main(track_elevation);
                    place_track_slice(cx, y_trans, z_trans, 180) cut_main_trans();
                }
                hull() {
                    place_track_slice(cx, -0.2, track_elevation, 180) cut_left();
                    place_track_slice(cx, y_trans, z_trans, 180) cut_left();
                }
                hull() {
                    place_track_slice(cx, -0.2, track_elevation, 180) cut_right();
                    place_track_slice(cx, y_trans, z_trans, 180) cut_right();
                }

                // 2b. Full-width 63mm upper ball entry clearance ABOVE the sloping rails (Y = -5 to 54)
                //     Guarantees no outer chute wall ever blocks or pinches the 57.15mm ball entering from the track!
                hull() {
                    translate([cx - sjog_r_in, -5, 25.05]) cube([sjog_r_in * 2, 0.5, 50]);
                    translate([cx - sjog_r_in, y_trans, 20 + z_trans + 0.05]) cube([sjog_r_in * 2, 0.5, 50]);
                }
                hull() {
                    translate([cx - sjog_r_in, y_trans, 20 + z_trans + 0.05]) cube([sjog_r_in * 2, 0.5, 50]);
                    chute_cyl(sjog_p1, sjog_r_in, 70, 10.0);
                }

                // 2c. Lower floor transition from 38mm channel at Y = 28 (floor 6.8) into 63mm chute at P1 (floor 3.5)
                hull() {
                    translate([cx - 19, y_trans - 0.2, flr_trans]) cube([38, 0.4, 55]);
                    chute_cyl(sjog_p1, sjog_r_in, 70, sjog_p1[2]);
                }

                // 2d. Swept 63mm S-Jog Ball Channel (continuous downhill floor: 3.5 -> 3.2 -> 1.6 -> 0.6mm)
                hull() {
                    chute_cyl(sjog_p1, sjog_r_in, 70, sjog_p1[2]);
                    chute_cyl(sjog_p2, sjog_r_in, 70, sjog_p2[2]);
                }
                hull() {
                    chute_cyl(sjog_p2, sjog_r_in, 70, sjog_p2[2]);
                    chute_cyl(sjog_p3, sjog_r_in, 70, sjog_p3[2]);
                }
                hull() {
                    chute_cyl(sjog_p3, sjog_r_in, 70, sjog_p3[2]);
                    chute_cyl(sjog_p4, sjog_r_in, 70, sjog_p4[2]);
                }

                // 2e. Open exit mouth & clean flat trim at Y = 140 so ball rolls unobstructed onto table
                translate([sjog_p4[0] - sjog_r_in, sjog_p4[1] - 1, sjog_p4[2]])
                    cube([sjog_r_in * 2, 50, 70]);
                translate([-200, sjog_p4[1], -10])
                    cube([400, 100, 80]);
            }

            // 3. Vertical Drop-In Slots for Bumper Pad Inserts #1 and #2
            place_sjog_bumper_1() bumper_slot_cut();
            place_sjog_bumper_2() bumper_slot_cut();

            // 4. Flat Table Base Cut at Z = 0
            translate([-200, -50, -200])
                cube([400, 300, 200]);
        }

        // 5. Protruding Dovetail Alignment Wedges at Y = 0 (mates into 50mm Level Track or Main Track)
        dovetail_wedges_at(0, is_socket = false);
    }
}

module off_ramp_sjog_assembled(show_balls = false) {
    color("cornflowerblue") off_ramp_sjog_body();
    color("orange") place_sjog_bumper_1() sjog_bumper_insert(print_flat = false);
    color("orange") place_sjog_bumper_2() sjog_bumper_insert(print_flat = false);
    if (show_balls) {
        %color("white", 0.35) translate([-turn_radius, 12, 41.2]) sphere(d = 57.15, $fn = 40);
        %color("white", 0.35) translate([sjog_p2[0], sjog_p2[1], sjog_p2[2] + 28.575]) sphere(d = 57.15, $fn = 40);
        %color("white", 0.35) translate([sjog_p3[0], sjog_p3[1], sjog_p3[2] + 28.575]) sphere(d = 57.15, $fn = 40);
        %color("white", 0.45) translate([sjog_p4[0], sjog_p4[1], sjog_p4[2] + 28.575]) sphere(d = 57.15, $fn = 40);
    }
}

// ==========================================
// 5. RENDER OUTPUT
// ==========================================
if (render_part == 1) {
    track_piece_1_upper();
} else if (render_part == 2) {
    track_piece_2_uturn();
} else if (render_part == 3) {
    track_piece_3_lower();
} else if (render_part == 4) {
    straight_level_track_50mm();
} else if (render_part == 5) {
    off_ramp_80mm();
} else if (render_part == 6) {
    off_ramp_23deg_left();
} else if (render_part == 7) {
    off_ramp_23deg_right();
} else if (render_part == 8) {
    off_ramp_45deg_left();
} else if (render_part == 9) {
    off_ramp_45deg_right();
} else if (render_part == 10) {
    // Full Assembly View (aligned in position with 0.2mm visual seams):
    // 1. 3-Piece Switchback Track (distinct colors + 0.2mm visual seam at Y = -200)
    color("steelblue")      track_piece_1_upper();
    color("cadetblue")      translate([0, -0.2, 0]) track_piece_2_uturn();
    color("cornflowerblue") track_piece_3_lower();

    // 2. Separate 50mm Straight & Level Extension Track (Y = 0 to Y = 50)
    color("gold") translate([0, 0.2, 0]) straight_level_track_50mm();

    // 3. Separate Off-Ramps: Straight aligned at exit, curved & all damper ramps displayed alongside
    translate([-350, level_track_length + 0.4, 0]) off_ramp_sjog_assembled(show_balls = false);
    color("hotpink")      translate([-255, level_track_length + 0.4, 0]) off_ramp_80mm_rubber_band_brake();
    color("tomato")       translate([-160, level_track_length + 0.4, 0]) off_ramp_45deg_left();
    color("orange")       translate([ -75, level_track_length + 0.4, 0]) off_ramp_23deg_left();
    color("lightgreen")   translate([   0, level_track_length + 0.4, 0]) off_ramp_80mm();
    color("deepskyblue")  translate([  75, level_track_length + 0.4, 0]) off_ramp_23deg_right();
    color("mediumpurple") translate([ 160, level_track_length + 0.4, 0]) off_ramp_45deg_right();
    translate([ 280, level_track_length + 0.4, 0]) off_ramp_adj_slope_assembled(show_ball = false);
} else if (render_part == 11) {
    // Separated Export Layout (all printable parts flat on Z = 0, >=17mm gap between all parts)
    // Export once as STL/3MF from OpenSCAD, then use "Split -> To Objects" in your slicer.
    color("steelblue")      translate([  10,   0, 0]) track_piece_1_upper();
    color("cadetblue")      translate([   0, -25, 0]) track_piece_2_uturn();
    color("cornflowerblue") translate([ -10,   0, 0]) track_piece_3_lower();
    color("gold")           translate([   0,  25, 0]) straight_level_track_50mm();

    color("cornflowerblue") translate([-360, 100, 0]) off_ramp_sjog_body();
    color("orange")         translate([-360 - 95, 270, 0]) sjog_bumper_insert(print_flat = true);
    color("orange")         translate([-360 - 50, 270, 0]) sjog_bumper_insert(print_flat = true);

    color("hotpink")        translate([-260, 100, 0]) off_ramp_80mm_rubber_band_brake();

    color("tomato")         translate([-165, 100, 0]) off_ramp_45deg_left();
    color("orange")         translate([ -80, 100, 0]) off_ramp_23deg_left();
    color("lightgreen")     translate([   0, 100, 0]) off_ramp_80mm();
    color("deepskyblue")    translate([  80, 100, 0]) off_ramp_23deg_right();
    color("mediumpurple")   translate([ 165, 100, 0]) off_ramp_45deg_right();

    color("mediumaquamarine") translate([280, 100, 0]) off_ramp_adj_slope_frame();
    color("gold")             translate([280, 200, 0]) adj_slope_floor_deck();
    color("coral")            translate([280 - turn_radius - 53, 280, 0]) adj_slope_wedge();
} else if (render_part == 12) {
    // Adjustable-Slope Damper Off-Ramp: Slotted Frame Only
    off_ramp_adj_slope_frame();
} else if (render_part == 13) {
    // Adjustable-Slope Damper Off-Ramp: Hinged Floor Deck + 5-Step Wedge (print-flat pair)
    color("gold") adj_slope_floor_deck();
    color("coral") translate([-turn_radius - 50, -30, 0]) adj_slope_wedge();
} else if (render_part == 14) {
    // Adjustable-Slope Damper Off-Ramp: Assembled Preview (Wedge set to Step 3 = 4.5mm)
    off_ramp_adj_slope_assembled(show_ball = true);
} else if (render_part == 15) {
    // Option #1: 80mm Rubber-Band / O-Ring Brake Off-Ramp (single piece)
    off_ramp_80mm_rubber_band_brake();
} else if (render_part == 16) {
    // Option #4: S-Jog "Catch & Trickle" Off-Ramp Body Only
    off_ramp_sjog_body();
} else if (render_part == 17) {
    // Option #4: S-Jog Drop-In Bumper Insert Pair (2x, print-flat)
    color("orange") translate([-22, 0, 0]) sjog_bumper_insert(print_flat = true);
    color("orange") translate([ 22, 0, 0]) sjog_bumper_insert(print_flat = true);
} else {
    // render_part == 18: S-Jog "Catch & Trickle" Off-Ramp Assembled Preview (with ghost balls)
    off_ramp_sjog_assembled(show_balls = true);
}
