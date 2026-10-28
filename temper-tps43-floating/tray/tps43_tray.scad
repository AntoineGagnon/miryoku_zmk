// Floating TPS43 tray for the Temper right half.
//
// Sits on the hat PCB (the hat is the tray's floor). The TPS43 is glued under a 1 mm cover
// with its own 3M adhesive; cover + pad drop into this tray as one piece and the cover rests
// on a ledge, so finger pressure goes cover -> ledge -> tray -> hat, never through the pad.
//
// Coordinates: origin at the pad centre, X east, Y north, seen from above (same view as the
// hat's top side). The pad centre sits at hat/KiCad (86.8, 101.85).
//
// Print upside down (top face on the bed), no supports needed. 0.2 mm layers are fine.

/* [Trackpad] */
pad = [43.3, 40.3];      // Azoteq datasheet: 43.30 x 40.30 mm +/- 0.2
pad_r = 3.0;             // corner radius (datasheet says "rounded corners", not dimensioned)
pad_t = 1.13;            // 1.0 mm PCB + 0.13 mm adhesive
tol = 0.25;              // clearance around the pad, per side

/* [Stack] */
cavity = 1.5;            // gap under the pad for its components, connector and the FFC
cover_t = 1.0;           // cover sheet thickness (Azoteq: up to 3 mm, optimised for 1 mm)
ledge = 1.0;             // how far the cover overlaps the tray all round
wall = 1.2;              // outer wall beyond the cover

/* [Fasteners] */
pilot_d = 1.7;           // M2 self-tapping into plastic, screws come up through the hat
clear_d = 2.4;           // M2 clearance at Temper's h2 hole
head_d = 4.2;            // counterbore for an M2 pan/button head
head_h = 1.4;            // head height to sink below the cover ledge
boss_r = 2.5;

// hole positions relative to the pad centre (from the hat PCB)
h1 = [-23.4, 14.85];     // H1, north-west, screw from below
h2 = [-23.4, -19.15];    // H2, south-west, screw from below
h3 = [19.93, -22.66];    // H3, Temper h2: screw from the top, into an M2 standoff

$fn = 64;

pocket = pad + [2 * tol, 2 * tol];
recess = pocket + [2 * ledge, 2 * ledge];
outer = recess + [2 * wall, 2 * wall];
H = cavity + pad_t + cover_t;
z_ledge = cavity + pad_t;

module rrect(size, r, h) {
    linear_extrude(h)
        offset(r = r) square([size[0] - 2 * r, size[1] - 2 * r], center = true);
}

difference() {
    union() {
        rrect(outer, pad_r + ledge + wall, H);
        for (p = [h1, h2, h3]) translate(p) cylinder(r = boss_r, h = H);
    }
    // pad pocket, open at the bottom: the hat is the floor
    translate([0, 0, -1]) rrect(pocket, pad_r, z_ledge + 1);
    // cover recess, the cover sits on the ledge flush with the top
    translate([0, 0, z_ledge]) rrect(recess, pad_r + ledge, cover_t + 1);
    // west screws from below
    for (p = [h1, h2]) translate([p[0], p[1], -1]) cylinder(d = pilot_d, h = H + 2);
    // h2 screw from the top; its head ends up hidden under the cover
    translate([h3[0], h3[1], -1]) cylinder(d = clear_d, h = H + 2);
    translate([h3[0], h3[1], z_ledge - head_h]) cylinder(d = head_d, h = H);
}

echo(str("tray outer ", outer, " mm, height ", H, " mm, cover sheet ",
         recess - [0.2, 0.2], " mm x ", cover_t, " mm"));
