// "Pool Ball Server" - Unified Switchback Track + 80mm Straight Level Track + Interchangeable Off-Ramps
// Includes:
//   1. Unified Switchback Track (Two 270mm Straight Tracks + 3-Degree Helical 180-Degree U-Turn)
//   2. Separate 80mm Straight & Level Extension Track (with rear alignment pins and front alignment sockets)
//   3. Separate Interchangeable Table Delivery Off-Ramps (40mm, 80mm, 120mm) with alignment pins
// Features: Base flat on table (Z=0), constant horizontal floor at Z=10mm on track sections, 38mm gap, 2mm chamfers
// Ball Diameter: 57.15 mm

// ==========================================
// RENDER SELECTION
// ==========================================
render_part = 1;
// 1 = Unified Switchback Track Only (with alignment sockets at exit)
// 2 = 80mm Straight & Level Extension Track Only (pins on entry, sockets on exit)
// 3 = 40mm Off-Ramp Only (Short / Steep)
// 4 = 80mm Off-Ramp Only (Medium)
// 5 = 120mm Off-Ramp Only (Long / Gentle)
// 6 = Full Assembly View: Track + 80mm Level Track + All 3 Off-Ramps

// ==========================================
// PARAMETERS
// ==========================================
sb_track_length = 270;  
slope_angle = 3;     
turn_radius = 40;       
u_turn_leg = 55;        
track_elevation = 5; 
floor_z = 10;              // Constant horizontal floor height above Z = 0 on main & level tracks
level_track_length = 80;   // 80mm straight and level track section between switchback exit and off-ramp

// Alignment Peg / Socket Parameters (joins Track -> 80mm Level Track -> Off-Ramp along X = -40)
peg_diameter = 5.0;
peg_length = 12.0;         // 6mm embedded in upstream face, 6mm protruding into socket
peg_clearance = 0.25;      // Radial print clearance (5.5mm socket for 5.0mm pin)
peg_z = 5.0;               // Centered vertically in the 10mm solid floor base
peg_x_offset = 15.0;       // Placed at X = -15 and +15 relative to lower track centerline (X = -40)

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

// Alignment sockets / pegs at any Y joint along the Lower Track axis (X = -turn_radius)
module alignment_pegs_at(y_joint = 0, is_socket = false) {
    d = is_socket ? (peg_diameter + peg_clearance * 2) : peg_diameter;
    len = is_socket ? (peg_length + 1.0) : peg_length;
    for (dx = [-peg_x_offset, peg_x_offset]) {
        translate([-turn_radius + dx, y_joint, peg_z])
        rotate([90, 0, 0])
        cylinder(h = len, d = d, center = true, $fn = 36);
    }
}

// ==========================================
// 2. UNIFIED CONTINUOUS SWITCHBACK TRACK
// ==========================================
module unified_switchback_track() {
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

        // 3. Alignment sockets in the lower track exit face (X = -turn_radius, Y = 0)
        alignment_pegs_at(0, is_socket = true);

        // 4. Flat table base cut at Z = 0 along the entire length of the track
        translate([-200, -sb_track_length - u_turn_leg - turn_radius - 100, -200])
            cube([400, sb_track_length + u_turn_leg + turn_radius + 200, 200]);
    }
}

// ==========================================
// 3. SEPARATE 80mm STRAIGHT & LEVEL TRACK SECTION
// ==========================================
// Fits between the end of the Unified Switchback Track (Y = 0) and the Off-Ramp (Y = 80).
// Maintains a constant horizontal rail height (Z = 25mm), 38mm inner gap, 2mm chamfers,
// and constant horizontal floor (Z = 10mm), with alignment pins at Y = 0 and sockets at Y = 80.
module straight_level_track_80mm() {
    level_z = track_elevation; // Constant 5mm elevation -> rail top at Z=25mm, floor at Z=10mm

    union() {
        difference() {
            // 1. Outer body (constant level height from Y = 0 to Y = 80)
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

            // 3. Alignment sockets at the exit end (Y = 80) to accept any of the Off-Ramps
            alignment_pegs_at(level_track_length, is_socket = true);

            // 4. Flat table base cut at Z = 0
            translate([-200, -50, -200])
                cube([400, level_track_length + 100, 200]);
        }

        // 5. Protruding alignment pins at the entry end (Y = 0) that mate into the Switchback Track sockets
        alignment_pegs_at(0, is_socket = false);
    }
}

// ==========================================
// 4. SEPARATE TABLE DELIVERY OFF-RAMPS (40mm, 80mm, 120mm)
// ==========================================
// Parametric off-ramp module that mates to either the 80mm Straight Level Track exit
// or directly to the Lower Track exit (where rail top is Z = 25, floor is Z = 10)
// and slopes down over `ramp_len` to deliver the ball smoothly onto the table surface (Z = 0).
module off_ramp(ramp_len = 80) {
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

        // 4. Protruding alignment pins that slide into the 80mm Level Track (or Main Track) exit sockets
        alignment_pegs_at(0, is_socket = false);
    }
}

module off_ramp_40mm()  { off_ramp(40); }
module off_ramp_80mm()  { off_ramp(80); }
module off_ramp_120mm() { off_ramp(120); }

// ==========================================
// 5. RENDER OUTPUT
// ==========================================
if (render_part == 1) {
    unified_switchback_track();
} else if (render_part == 2) {
    straight_level_track_80mm();
} else if (render_part == 3) {
    off_ramp_40mm();
} else if (render_part == 4) {
    off_ramp_80mm();
} else if (render_part == 5) {
    off_ramp_120mm();
} else {
    // Full Assembly View:
    // 1. Unified Switchback Track (ends at Y = 0)
    unified_switchback_track();

    // 2. Separate 80mm Straight & Level Extension Track (Y = 0 to Y = 80)
    color("gold") translate([0, 0.2, 0]) straight_level_track_80mm();

    // 3. Separate Off-Ramps aligned at the end of the 80mm Level Track (Y = 80.4)
    color("orange")      translate([-70, level_track_length + 0.4, 0]) off_ramp_40mm();
    color("lightgreen")  translate([  0, level_track_length + 0.4, 0]) off_ramp_80mm();
    color("deepskyblue") translate([ 70, level_track_length + 0.4, 0]) off_ramp_120mm();
}
