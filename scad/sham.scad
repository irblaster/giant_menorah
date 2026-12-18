// ==========================================
// 2" Schedule 40 PVC to 18.2mm Bulb Holder Cap
// ==========================================

$fn = 120; // Cylinder smoothness

// --- Primary Controls ---
total_length   = 50.0;  // Overall height of the entire piece (mm)
socket_depth   = 32.0;  // How far the 2" PVC pipe slides inside (mm)

// --- Fixed Part Dimensions ---
pvc_2_od       = 60.33; // 2" Schedule 40 PVC OD (mm)
bulb_od        = 18.20; // Bulb holder OD (mm)
clearance      = 0.45;  // Slip-fit tolerance (mm)
wall_thickness = 3.0;   // Outer wall thickness (mm)

// --- Calculated Dimensions ---
pvc_id   = pvc_2_od + clearance;
outer_d  = pvc_id + (wall_thickness * 2);
bulb_id  = bulb_od + clearance;

// --- Main Assembly ---
// Prints flat on Z = 0 with no supports needed
difference() {
    // 1. Main Outer Cylinder
    cylinder(h = total_length, d = outer_d);

    // 2. 2" PVC Pipe Socket
    translate([0, 0, -0.1])
        cylinder(h = socket_depth + 0.1, d = pvc_id);

    // 3. Lead-in Chamfer (Helps pipe slide in smoothly)
    translate([0, 0, -0.1])
        cylinder(h = 1.3, d1 = pvc_id + 2.4, d2 = pvc_id);

    // 4. Bulb Holder Hole through the Top End
    translate([0, 0, -0.1])
        cylinder(h = total_length + 0.2, d = bulb_id);
}

