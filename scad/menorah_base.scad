// ==========================================
// 2" Vertical PVC Menorah Base (6-Leg Parametric)
// Fits on a 250x250mm Build Plate
// ==========================================

$fn = 96; // Smoothness of cylinders

// --- Pipe Dimensions (Matched to your Wye fitting) ---
pvc_2_od       = 60.33; // 2" nominal Schedule 40 PVC OD in mm
clearance      = 0.5;   // Diameter clearance for 3D printing fit

// --- Base & Socket Parameters ---
base_span      = 240.0; // Total tip-to-tip width (fits 250x250mm build plate)
socket_depth   = 100.0;  // Deep engagement to keep the vertical trunk rigid
floor_thick    = 3.6;   // Solid bottom thickness under the pipe
wall_thickness = 3;   // Extra-thick socket wall for structural strength

// --- Foot & Gusset Parameters ---
num_legs       = 8;     // Adjustable number of legs (e.g., 4, 5, 6, 8)
foot_width     = 40.0;  // Width of each stabilizer leg (widened to fit flanking holes)
foot_height    = 3.0;   // Thickness of the flat feet
gusset_thick   = 3.0;   // Thickness of vertical support ribs

// --- Flanking Screw Hole Parameters ---
add_bolt_holes = true;  // Set to false for smooth feet
bolt_hole_d    = 5.2;   // Mounting holes (fits #10 wood screws or M5 bolts)
hole_side_offset = 11.5; // Distance from leg centerline to each flanking hole

// --- Calculated Dimensions ---
socket_id      = pvc_2_od + clearance;
socket_od      = socket_id + (wall_thickness * 2);
total_height   = floor_thick + socket_depth;
leg_reach      = (base_span / 2) - (foot_width / 2);

// Place holes along the flat outer section of the leg, clear of the hub & edge
hole_radial_pos = leg_reach - 2.0;

// --- Main Assembly ---
difference() {
    union() {
        // 1. Center Vertical Socket Hub
        cylinder(h = total_height, d = socket_od, center = false);
        
        // 2. Stabilizer Legs & Support Gussets
        for (i = [0 : num_legs - 1]) {
            rotate([0, 0, i * (360 / num_legs)]) {
                // Rounded Leg Pad
                hull() {
                    cylinder(h = foot_height, d = socket_od, center = false);
                    translate([leg_reach, 0, 0])
                        cylinder(h = foot_height, d = foot_width, center = false);
                }
                
                // Structural Gusset Rib
                hull() {
                    // Top against the socket hub
                    translate([0, -gusset_thick / 2, total_height - 6])
                        cube([socket_od / 2, gusset_thick, 6]);
                    // Bottom extending out toward the foot tip
                    translate([0, -gusset_thick / 2, 0])
                        cube([leg_reach + (foot_width * 0.25), gusset_thick, foot_height]);
                }
            }
        }
    }
    
    // 3. Inner Bore for 2" PVC Pipe (Stops at floor_thick)
    translate([0, 0, floor_thick])
        cylinder(h = socket_depth + 1, d = socket_id, center = false);
        
    // 4. Slight Top Chamfer for Easy Pipe Insertion
    translate([0, 0, total_height - 2])
        cylinder(h = 2.1, d1 = socket_id, d2 = socket_id + 2.5, center = false);
        
    // 5. Flanking Mounting Holes (One on each side of the gusset)
    if (add_bolt_holes) {
        for (i = [0 : num_legs - 1]) {
            rotate([0, 0, i * (360 / num_legs)]) {
                for (side = [-1, 1]) {
                    translate([hole_radial_pos, side * hole_side_offset, -1])
                        cylinder(h = foot_height + 2, d = bolt_hole_d, center = false);
                }
            }
        }
    }
}
