// Storage case for both Temper halves, keys facing each other, held shut with a rubber band.
// The right half keeps its trackpad on.
//
// Two shells. Each holds one half, bottom plate down, keycaps up. The right shell is the mirror
// of the left, so flipping it over onto the left one lines the pockets up exactly. The shells
// meet at their rims, with `gap` between the two sets of keycaps.
//
// The trackpad hangs ~28 mm past Temper's inner edge. Flipped onto the left shell it ends up
// past the left half's footprint, not over its keys, so each shell just gets a bay there
// (same shape in both, so the closed case is one sealed box with a bulge on the inner side).
//
// Outline: Temper's PCB outline (raeedcho/temper) and the trackpad hat outline, both in the
// left-half-from-above frame, see outline_pts.scad.
//
// Export one part at a time:
//   openscad -D 'part="left"'  -o case_left.stl  temper_case.scad
//   openscad -D 'part="right"' -o case_right.stl temper_case.scad
//   openscad -D 'part="test_outline"' -o test_outline.stl temper_case.scad

include <outline_pts.scad>

part = "left";           // left, right, test_outline

/* [Half] GUESSED, measure and adjust */
half_h = 18.0;           // bottom of the bottom plate to the top of the keycaps (and the tray)
clr = 0.6;               // pocket clearance around the outline, per side
gap = 0.6;               // air gap between the two sets of keycaps when closed

/* [Shell] */
wall = 2.0;
floor_t = 1.6;
corner = 1.0;            // outside corner rounding

/* [Rubber band] */
groove_w = 7;
groove_d = 1.2;
groove_x = [28, 90];     // x positions of the two grooves, along the outline's X axis

/* [Trackpad tray, from tps43_tray.scad] */
tray_outer = [46.2, 43.2];
tray_r = 4.2;            // pad_r + wall
boss_r = 2.5;

$fn = 48;

all_x = concat([for (p = temper_outline) p[0]], [for (p = hat_outline) p[0]]);
all_y = concat([for (p = temper_outline) p[1]], [for (p = hat_outline) p[1]]);
max_x = max(all_x);
max_y = max(all_y);
depth = half_h + gap / 2;          // pocket depth in each shell

module rrect2d(size, r) {
    offset(r = r) square([size[0] - 2 * r, size[1] - 2 * r], center = true);
}

// everything that has to fit: the board, plus the trackpad hat, its tray and its screw bosses
module footprint2d() {
    polygon(temper_outline);
    polygon(hat_outline);
    translate(tp_center) rrect2d(tray_outer, tray_r);
    for (b = tp_bosses) translate(b) circle(r = boss_r);
}

module pocket2d() { offset(delta = clr) footprint2d(); }
module outer2d() { offset(r = corner) offset(delta = clr + wall - corner) footprint2d(); }

module shell() {
    difference() {
        linear_extrude(floor_t + depth) outer2d();
        translate([0, 0, floor_t]) linear_extrude(depth + 1) pocket2d();
        // rubber band grooves across the outside of the floor, running along Y
        for (gx = groove_x)
            translate([gx - groove_w / 2, -10, -0.01])
                cube([groove_w, max_y + 40, groove_d + 0.01]);
    }
}

if (part == "left") shell();
if (part == "right") mirror([1, 0, 0]) shell();

// Quick fit check: a thin ring with no floor. Drop a half (trackpad on) into it.
if (part == "test_outline")
    linear_extrude(4) difference() { offset(delta = clr + 1.2) footprint2d(); pocket2d(); }

echo(str("shell footprint ", max_x + 2 * (clr + wall), " x ", max_y + 2 * (clr + wall),
         " mm, shell height ", floor_t + depth, " mm, closed stack ", 2 * (floor_t + depth), " mm"));
