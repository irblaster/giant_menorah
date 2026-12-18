// ============================================================================
// Parametric Junction Box for 2" Schedule 40 PVC Pipe (Box Only)
// ============================================================================

/* [Box Dimensions (mm)] */
outer_w      = 120.0;  // X-axis outer width
outer_l      = 120.0;  // Y-axis outer length
outer_h      = 50.0;  // Z-axis total height
wall_thick   = 3.0;   // Side wall thickness
floor_thick  = 4.5;   // Back floor thickness at outer flat
corner_r     = 4.0;   // Outer corner radius

/* [3/8" Cable Clamp Knockouts (1/2" Trade Size = 7/8" / 22.2mm)] */
knockout_dia       = 22.2; // Increase to ~22.5 for 3D print clearance
enable_back_hole   = true; // Dead center on back (-Z) wall
enable_bottom_hole = true; // Dead center on bottom (-Y) wall

/* [2" Schedule 40 PVC Pipe Saddle & Zip-Tie Slots] */
pvc_od           = 60.325; // 2" Sch 40 PVC actual OD (2.375" = 60.325mm)
saddle_depth     = 3.0;    // Recess depth into back face
zip_tie_width    = 6.0;    // Slot length along Y-axis (fits standard 4.8mm zip ties)
zip_tie_thick    = 2.2;    // Slot width along X-axis
zip_tie_y_offset = 26.0;   // Distance from center (Y=0) to upper & lower tie pairs
zip_tie_x_offset = 28.5;   // Distance from center (X=0) to left & right slots (flanking pipe)

/* [M2.5 Heat-Set Insert Corner Bosses] */
insert_hole_dia   = 3.6;  // 3.6mm bore for M2.5 brass heat-set inserts
insert_hole_depth = 5.5;  // Depth from top rim
boss_od           = 7.5;  // Boss outer diameter

/* [Render Settings] */
$fn = 64;

// ============================================================================
// Derived Dimensions
// ============================================================================
inner_w = outer_w - 2 * wall_thick;
inner_l = outer_l - 2 * wall_thick;
inner_r = max(1.0, corner_r - wall_thick);

// Z-height of the bottom (-Y) knockout center
bottom_hole_z = floor_thick + (outer_h - floor_thick) / 2;

// Corner boss XY centers (tangent to inner walls)
boss_x = inner_w / 2 - boss_od / 2 + 1.0;
boss_y = inner_l / 2 - boss_od / 2 + 1.0;

// ============================================================================
// Main Part
// ============================================================================
junction_box();

module rounded_rect_prism(w, l, h, r) {
    hull() {
        for (x = [-w/2 + r, w/2 - r]) {
            for (y = [-l/2 + r, l/2 - r]) {
                translate([x, y, 0])
                    cylinder(r = r, h = h);
            }
        }
    }
}

module junction_box() {
    difference() {
        // 1. Main Outer Shell
        rounded_rect_prism(outer_w, outer_l, outer_h, corner_r);

        // 2. Hollow Interior Cavity (preserves corner insert columns)
        difference() {
            translate([0, 0, floor_thick])
                rounded_rect_prism(inner_w, inner_l, outer_h - floor_thick + 1, inner_r);

            for (x = [-boss_x, boss_x]) {
                for (y = [-boss_y, boss_y]) {
                    translate([x, y, floor_thick - 0.1])
                        cylinder(d = boss_od, h = outer_h - floor_thick + 1.2);
                }
            }
        }

        // 3. Curved 2" Schedule 40 PVC Pipe Saddle on Back (-Z) Face
        translate([0, 0, -pvc_od / 2 + saddle_depth])
            rotate([-90, 0, 0])
                cylinder(d = pvc_od, h = outer_l + 2, center = true);

        // 4. Paired Left & Right Zip-Tie Slots Flanking the PVC Pipe
        for (x_sign = [-1, 1]) {
            for (y_sign = [-1, 1]) {
                translate([x_sign * zip_tie_x_offset, y_sign * zip_tie_y_offset, floor_thick / 2])
                    cube([zip_tie_thick, zip_tie_width, floor_thick + 2], center = true);
            }
        }

        // 5. Back Wall (-Z) 3/8" Cable Clamp Hole (Dead Center at X=0, Y=0)
        if (enable_back_hole) {
            translate([0, 0, -1])
                cylinder(d = knockout_dia, h = floor_thick + 2);
        }

        // 6. Bottom Wall (-Y) 3/8" Cable Clamp Hole (Circular hole on -Y wall)
        if (enable_bottom_hole) {
            translate([0, -outer_l / 2 + wall_thick / 2, bottom_hole_z])
                rotate([90, 0, 0])
                    cylinder(d = knockout_dia, h = wall_thick + 4, center = true);
        }

        // 7. M2.5 Heat-Set Insert Holes at Top of Corner Bosses
        for (x = [-boss_x, boss_x]) {
            for (y = [-boss_y, boss_y]) {
                translate([x, y, outer_h - insert_hole_depth])
                    cylinder(d = insert_hole_dia, h = insert_hole_depth + 1);
            }
        }
    }
}
