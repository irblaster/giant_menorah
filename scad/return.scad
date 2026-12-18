// ==========================================
// 1.25" PVC to 18.2mm Bulb Holder Return (52 deg)
// Sharp Mitered Joint, Constant OD, Solid End Cap
// ==========================================

$fn = 96; // Smoothness of cylinders

// --- Dimensions (Matched to Wye Fitting) ---
pvc_1_25_od    = 42.16; // 1.25" nominal PVC OD
bulb_od        = 18.20; // Bulb holder OD

clearance      = 0.5;   // Extra diameter clearance for 3D printing fit
wall_thickness = 2.8;   // Wall thickness of the fitting

// --- Socket & Cap Parameters ---
pvc_socket_depth  = 30.0; // Depth the 1.25" pipe slides in
bend_offset       = 42.0; // Distance from Z=0 to the miter apex (keeps socket clear of bend)
top_arm_length    = 35.0; // Distance from miter apex to the flat top cap
cap_thickness     = 10.0; // Thickness of the solid top cap holding the bulb
bend_angle        = 52.0; // 180 - 128 = 52 degrees to return to vertical

// --- Calculated Diameters ---
pvc_id   = pvc_1_25_od + clearance;
outer_d  = pvc_id + (wall_thickness * 2);  // Constant OD (48.26 mm)
inner_d  = pvc_id - (wall_thickness * 1.2); // Internal bore & PVC pipe stop
bulb_id  = bulb_od + clearance;             // Hole for 18.2mm bulb holder

// --- Main Assembly ---
// Oriented with the 1.25" socket opening flat on Z = 0 for easy 3D printing
difference() {
    union() {
        // 1. Bottom Vertical Cylinder (1.25" Socket + Miter Corner)
        cylinder(h = bend_offset, d = outer_d, center = false);
        
        // Rounded sphere at the apex so the outer miter corner meets seamlessly
        translate([0, 0, bend_offset])
            sphere(d = outer_d);

        // 2. Angled Top Cylinder (Returns 52 deg back to vertical)
        translate([0, 0, bend_offset])
        rotate([0, bend_angle, 0])
            cylinder(h = top_arm_length, d = outer_d, center = false);
    }

    // 3. Bottom 1.25" PVC Inner Socket
    translate([0, 0, -1])
        cylinder(h = pvc_socket_depth + 1, d = pvc_id, center = false);

    // 4. Bottom Vertical Inner Bore (Connects socket to the miter corner)
    translate([0, 0, pvc_socket_depth - 1])
        cylinder(h = bend_offset - pvc_socket_depth + 1, d = inner_d, center = false);
        
    // Rounded inner corner at the apex
    translate([0, 0, bend_offset])
        sphere(d = inner_d);

    // 5. Angled Top Inner Bore (Stops short of the top to leave a solid end cap)
    translate([0, 0, bend_offset])
    rotate([0, bend_angle, 0])
        cylinder(h = top_arm_length - cap_thickness, d = inner_d, center = false);

    // 6. Bulb Holder Hole through the Solid End Cap
    translate([0, 0, bend_offset])
    rotate([0, bend_angle, 0])
    translate([0, 0, top_arm_length - cap_thickness - 1])
        cylinder(h = cap_thickness + 2, d = bulb_id, center = false);
}
