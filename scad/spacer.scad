// ==========================================
// 60mm Spacer Sleeve for 2" Schedule 40 PVC
// ==========================================

$fn = 120;

// --- Your Primary Setting ---
spacer_height = 30.0; // Total height of the spacer (mm)

// --- Standard Dimensions (Matched to Bulb Cap) ---
pvc_2_od       = 60.33; // 2" Schedule 40 PVC outer diameter (mm)
clearance      = 0.45;  // 3D printing slip-fit tolerance (mm)
wall_thickness = 2.8;   // Wall thickness (mm)

// --- Calculated Sizes ---
pvc_id  = pvc_2_od + clearance;
outer_d = pvc_id + (wall_thickness * 2);

// --- 3D Model ---
difference() {
    // Outer cylinder
    cylinder(h = spacer_height, d = outer_d);

    // Through-hole for 2" PVC pipe
    translate([0, 0, -0.1])
        cylinder(h = spacer_height + 0.2, d = pvc_id);
}
