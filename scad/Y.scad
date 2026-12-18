// ==========================================
// 2" Vertical to Dual 1.5" (128 deg) PVC Wye
// Upside-Down Print Version (Flush Top Plane)
// ==========================================

$fn = 96; // Smoothness of cylinders

// --- Pipe Dimensions (Standard US Schedule 40 OD in mm) ---
pvc_2_od   = 60.33; // 2" nominal PVC = 2.375"
//pvc_1_5_od = 48.26; // 1.5" nominal PVC = 1.900"
pvc_1_5_od = 42.16; // 1.5" nominal PVC = 1.900"  // try 1.25" pvc

// --- Fit & Print Parameters ---
clearance      = 0.5;  // Extra diameter clearance for 3D printing fit
wall_thickness = 2.8;  // Wall thickness of the fitting
socket_depth   = 35.0; // Minimum guaranteed full-circle depth for 1.5" pipes
branch_offset  = 45.0; // Distance from center axis to where the 1.5" socket stop begins
bottom_len     = 2.0; // Length of 2" trunk below branch junction (min ~23 mm)

// --- Geometry Angles ---
// 128 degrees from the bottom vertical = 52 degrees from the top vertical
branch_angle = 180 - 128; // 52 degrees

// --- Calculated Dimensions ---
main_id    = pvc_2_od + clearance;
main_od    = main_id + (wall_thickness * 2);

branch_id  = pvc_1_5_od + clearance;
branch_od  = branch_id + (wall_thickness * 2);

// Calculate the exact horizontal cut plane (top_z) so the 1.5" sockets 
// still have at least 'socket_depth' of full-circumference engagement before the angled cut begins
min_branch_len = branch_offset + socket_depth;
top_z          = min_branch_len * cos(branch_angle) + (branch_od / 2) * sin(branch_angle);

// Extend branches slightly past top_z before slicing so they reach the plane cleanly
raw_branch_len = (top_z + (branch_od / 2) * sin(branch_angle)) / cos(branch_angle) + 5;
total_height   = bottom_len + top_z;

// --- Main Assembly (Flipped upside down onto Z = 0 for 3D printing) ---
translate([0, 0, top_z])
rotate([180, 0, 0])
intersection() {
    // Bounding cylinder/box to slice everything cleanly at z = top_z and z = -bottom_len
    translate([0, 0, -bottom_len])
        cylinder(h = total_height, d = 500, center = false);

    difference() {
        union() {
            // 1. Main Vertical 2" Outer Body
            translate([0, 0, -bottom_len])
                cylinder(h = total_height + 10, d = main_od, center = false);
            
            // 2. Left & Right 1.5" Outer Branches
            for (side = [-1, 1]) {
                rotate([0, side * branch_angle, 0])
                    cylinder(h = raw_branch_len, d = branch_od, center = false);
            }
        }
        
        // 3. Main Vertical 2" Inner Bore (Pass-through)
        translate([0, 0, -bottom_len - 1])
            cylinder(h = total_height + 20, d = main_id, center = false);
        
        // 4. Left & Right 1.5" Inner Bores & Sockets
        for (side = [-1, 1]) {
            rotate([0, side * branch_angle, 0]) {
                // Smaller through-hole connecting into the 2" trunk (creates a pipe stop)
                cylinder(h = raw_branch_len + 1, d = branch_id - (wall_thickness * 1.2), center = false);
                
                // Outer socket where the 1.5" PVC pipe slides in
                translate([0, 0, branch_offset])
                    cylinder(h = raw_branch_len, d = branch_id, center = false);
            }
        }
    }
}
