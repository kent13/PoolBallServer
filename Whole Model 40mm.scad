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
// 10 = Full Assembly View: All 3 Track Pieces + 50mm Level Track + All 5 Off-Ramps (aligned in position)
// 11 = Separated Export Layout: All 9 Pieces spaced >=17mm apart on Z=0 for Slicer "Split to Objects"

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

    // 3. Separate 80mm Off-Ramps: Straight aligned at exit, 23° & 45° Left/Right displayed alongside
    color("tomato")       translate([-160, level_track_length + 0.4, 0]) off_ramp_45deg_left();
    color("orange")       translate([ -75, level_track_length + 0.4, 0]) off_ramp_23deg_left();
    color("lightgreen")   translate([   0, level_track_length + 0.4, 0]) off_ramp_80mm();
    color("deepskyblue")  translate([  75, level_track_length + 0.4, 0]) off_ramp_23deg_right();
    color("mediumpurple") translate([ 160, level_track_length + 0.4, 0]) off_ramp_45deg_right();
} else {
    // render_part == 11: Separated Export Layout (all 9 pieces flat on Z = 0, >=17mm gap between all parts)
    // Export once as STL/3MF from OpenSCAD, then use "Split -> To Objects" in your slicer.
    color("steelblue")      translate([  10,   0, 0]) track_piece_1_upper();
    color("cadetblue")      translate([   0, -25, 0]) track_piece_2_uturn();
    color("cornflowerblue") translate([ -10,   0, 0]) track_piece_3_lower();
    color("gold")           translate([   0,  25, 0]) straight_level_track_50mm();

    color("tomato")         translate([-165, 100, 0]) off_ramp_45deg_left();
    color("orange")         translate([ -80, 100, 0]) off_ramp_23deg_left();
    color("lightgreen")     translate([   0, 100, 0]) off_ramp_80mm();
    color("deepskyblue")    translate([  80, 100, 0]) off_ramp_23deg_right();
    color("mediumpurple")   translate([ 165, 100, 0]) off_ramp_45deg_right();
}
