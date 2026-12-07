// Floating TPS43 tray for the Temper right half.
//
// Sits on the hat PCB (the hat is the tray's floor). The top of the tray is a thin printed skin
// (the touch surface). The TPS43 slots in from below, its own 3M adhesive sticks it to the
// underside of the skin, and finger pressure goes skin -> walls -> hat, never through the pad
// alone. No separate cover sheet.
//
// Coordinates: origin at the pad centre, X east, Y north, seen from above (same view as the
// hat's top side). The pad centre sits at hat/KiCad (86.8, 101.85).
//
// Print upside down (top face on the bed): the skin is the first layer. No supports needed.
// 0.2 mm layers, skin = one layer. Use M2 x 4 for the two west screws (blind holes) and
// M2 x 6 for the h3 screw from the top (the tray is 0.6 mm taller than before).

/* [Trackpad] */
pad = [43.3, 40.3];      // Azoteq datasheet: 43.30 x 40.30 mm +/- 0.2
pad_r = 3.0;             // corner radius (datasheet says "rounded corners", not dimensioned)
pad_t = 1.13;            // 1.0 mm PCB + 0.13 mm adhesive
tol = 0.25;              // clearance around the pad, per side

/* [Stack] */
cavity = 2.1;            // gap under the pad: components, the FFC connector (taller than the
                         // datasheet's 0.9 mm parts) and the FFC. Was 1.5 mm plus ~0.6 mm of M2 washers.
skin = 0.2;              // touch surface thickness (one layer). Datasheet: up to 3 mm, best at 1 mm
wall = 1.2;              // wall around the pad pocket

/* [Fasteners] */
pilot_d = 1.7;           // M2 self-tapping into plastic, screws come up through the hat
clear_d = 2.4;           // M2 clearance at Temper's h2 hole
head_d = 4.2;            // counterbore for an M2 pan/button head
head_h = 1.4;            // head height, sunk below the top face
boss_r = 2.5;

// hole positions relative to the pad centre (from the hat PCB)
h1 = [-23.4, 14.85];     // H1, north-west, screw from below
h2 = [-23.4, -19.15];    // H2, south-west, screw from below
h3 = [19.93, -22.66];    // H3, Temper h2: screw from the top, into an M2 standoff

$fn = 64;

pocket = pad + [2 * tol, 2 * tol];
outer = pocket + [2 * wall, 2 * wall];
z_skin = cavity + pad_t;     // underside of the skin, the pad's top rests here
H = z_skin + skin;

module rrect(size, r, h) {
    linear_extrude(h)
        offset(r = r) square([size[0] - 2 * r, size[1] - 2 * r], center = true);
}

difference() {
    union() {
        rrect(outer, pad_r + wall, H);
        for (p = [h1, h2, h3]) translate(p) cylinder(r = boss_r, h = H);
    }
    // pad pocket, open at the bottom: the pad slots in from below, the hat is the floor
    translate([0, 0, -1]) rrect(pocket, pad_r, z_skin + 1);
    // west screws from below, blind so the skin stays closed
    for (p = [h1, h2]) translate([p[0], p[1], -1]) cylinder(d = pilot_d, h = z_skin + 1);
    // h3 screw from the top, head sunk into the top face
    translate([h3[0], h3[1], -1]) cylinder(d = clear_d, h = H + 2);
    translate([h3[0], h3[1], H - head_h]) cylinder(d = head_d, h = head_h + 1);
}

echo(str("tray outer ", outer, " mm, height ", H, " mm, skin ", skin, " mm"));
