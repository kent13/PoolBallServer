// "Pool Ball Server" - Unified Continuous Switchback Track
// Includes: Two 270mm Straight Tracks + 3-Degree Helical 180-Degree U-Turn (40mm radius, 55mm legs)
// Features: Base flat on table (Z=0), constant horizontal floor at Z=10mm everywhere, rails sloping at 3 degrees
// Ball Diameter: 57.15 mm

// ==========================================
// PARAMETERS
// ==========================================
sb_track_length = 270;  
slope_angle = 3;     
turn_radius = 40;       
u_turn_leg = 55;        
track_elevation = 5; 
floor_z = 10; // Constant horizontal floor height above Z = 0 everywhere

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

        // 3. Flat table base cut at Z = 0 along the entire length of the track
        translate([-200, -sb_track_length - u_turn_leg - turn_radius - 100, -200])
            cube([400, sb_track_length + u_turn_leg + turn_radius + 200, 200]);
    }
}

// Render the Unified Switchback Track
unified_switchback_track();
