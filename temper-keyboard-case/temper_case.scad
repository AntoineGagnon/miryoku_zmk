// Temper keyboard case, both halves, with the TPS43 trackpad on the right and an optional tent.
//
// Per half: a tray (floor, walls, screw bosses with heat-set inserts) and a Choc V1 switch
// plate. The PCB sits on the tray bosses, the plate sits on the PCB, and M2 x 8 screws go down
// through the plate posts and the PCB into the inserts. That clamps everything. Like a stock
// chocofi plate, the screw heads sit on the plate under the keycaps.
//
// Right half: the tray grows a wing under the trackpad overhang. Two posts on the wing and a
// spacer at h2 carry the hat, so the J2 pins carry only signals. Finger pressure on the pad
// goes pad -> tray -> hat -> posts -> desk.
//
// All geometry comes from Temper's KiCad file (temper_data.scad, made by gen_data.py).
// Frame: left half seen from above. The right half is the mirror image.
//
// Export one part at a time, for example:
//   openscad -D 'part="tray_left"' -o stl/tray_left.stl temper_case.scad
// Parts: tray_left, tray_right, plate_left, plate_right, hat_spacer, tent_left, tent_right,
//        test_align_left, test_align_right, test_plate, assembly_left, assembly_right

include <temper_data.scad>

part = "assembly_right";

/* [Stack] MEASURE under_h and hat_gap on your build */
floor_t = 2.0;
under_h = 2.5;       // PCB underside to tray floor (hot-swap sockets are ~1.85 mm)
pcb_t = 1.6;
plate_gap = 2.2;     // PCB top to plate underside, Choc V1. Check with test_plate
plate_t = 1.2;       // Choc V1 plate thickness
top_h = 6.0;         // tray wall height above the PCB top
hat_gap = 5.8;       // PCB top to the trackpad hat underside (set by the J2 pins and riser)

/* [Fit] */
clr = 0.4;           // PCB edge to wall
wall = 2.4;
corner = 1.0;        // outside corner rounding
plate_clr = 0.3;     // plate edge to wall
cut = 13.9;          // Choc V1 plate cutout (13.8 nominal + print tolerance)

/* [Hardware] M2 x 3.2 OD x 2 mm heat-set inserts */
insert_hole_d = 3.0;
insert_depth = 3.4;
screw_clear = 2.4;
head_d = 4.4;        // counterbore for the wing screws (from below)
head_h = 1.8;
boss_r = 2.6;        // tray bosses under the PCB (sockets are >= 2.9 mm away)
post_r = 2.6;        // plate posts above the PCB
post_r_tight = 1.95; // h5, h6, h7 sit 2.2 mm from a switch cutout
tight_posts = ["h5", "h6", "h7"];

/* [Openings] */
reset_d = 2.5;       // pinhole over the reset button
usb_w = 13;          // USB-C plug overmold clearance
usb_below = 2.5;     // notch depth below the PCB top
pwr_w = 8;           // power switch lever notch
pwr_h = 3.0;
win_m = 0.6;         // margin around the nice!nano

/* [Trackpad wing, right half] */
wing_r = 4.0;        // wing outline around the two hat posts
wing_post_r = 3.0;
wing_rim = 4.0;      // rim height; stays below the power switch lever
rib_w = 2.0;

/* [Tent] */
tent_angle = 10;     // degrees, inner edge up
tent_min = 3;        // thickness at the outer edge
tent_wall = 2.0;
tent_rim = 3.0;      // how far the rim rises around the tray
tent_clr = 0.4;

$fn = 40;

// ---- levels
z_pcb_bot = floor_t + under_h;
z_pcb_top = z_pcb_bot + pcb_t;
z_plate = z_pcb_top + plate_gap;
z_plate_top = z_plate + plate_t;
z_wall_top = z_pcb_top + top_h;
z_hat = z_pcb_top + hat_gap;

bx = max([for (p = board_outline) p[0]]);
by = max([for (p = board_outline) p[1]]);
h2 = holes[search(["h2"], hole_names)[0]];
pad_c = hat_holes[0] + [-23.4, -14.85];   // TPS43 centre, from the hat's H1

function is_tight(n) = len([for (t = tight_posts) if (t == n) 1]) > 0;
function prad(i) = is_tight(hole_names[i]) ? post_r_tight : post_r;

// ---- 2D
module board2d() { polygon(board_outline); }
module pocket2d() { offset(delta = clr) board2d(); }
module outer2d() { offset(r = corner) offset(delta = clr + wall - corner) board2d(); }
module plate2d() { offset(delta = clr - plate_clr) board2d(); }
module hat2d() { polygon(hat_outline); }

module wing2d() {
    hull() {
        translate(hat_holes[0]) circle(r = wing_r);
        translate(hat_holes[1]) circle(r = wing_r);
        translate([bx, hat_holes[1][1] - wing_r])
            square([0.01, hat_holes[0][1] - hat_holes[1][1] + 2 * wing_r]);
    }
}

module case2d(right) { outer2d(); if (right) wing2d(); }

module switch_cuts2d() {
    for (s = switches) translate([s[0], s[1]]) rotate(s[2]) square(cut, center = true);
}

// open the plate over the nice!nano, J2 and the battery pads, out to the plate's edges
module window2d() {
    translate([mcu[0] - 9 - win_m, nv_header[1] - 2.0]) square([100, 100]);
}

// ---- tray
module usb_cut() {
    translate([mcu[0] - usb_w / 2, mcu[1] + 16.5 - 1, z_pcb_top - usb_below])
        cube([usb_w, 50, 50]);
}
module pwr_cut() {
    // only through the inner wall, so it never reaches the wing posts
    translate([power_sw[0], power_sw[1] - pwr_w / 2, z_pcb_top - 0.5])
        cube([bx + clr + wall + 0.5 - power_sw[0], pwr_w, pwr_h + 0.5]);
}

module wing() {
    difference() {
        union() {
            linear_extrude(floor_t) wing2d();
            linear_extrude(wing_rim) difference() { wing2d(); offset(delta = -1.6) wing2d(); }
            for (i = [0, 1]) {
                translate(hat_holes[i]) cylinder(r = wing_post_r, h = z_hat);
                // rib from each post back to the tray wall
                translate([bx, hat_holes[i][1] - rib_w / 2, 0])
                    cube([hat_holes[i][0] - bx, rib_w, z_pcb_top]);
            }
            // rib joining the two posts
            translate([hat_holes[0][0] - rib_w / 2, hat_holes[1][1], 0])
                cube([rib_w, hat_holes[0][1] - hat_holes[1][1], z_pcb_top]);
        }
        for (i = [0, 1]) {
            translate([hat_holes[i][0], hat_holes[i][1], -1]) cylinder(d = screw_clear, h = z_hat + 2);
            translate([hat_holes[i][0], hat_holes[i][1], -1]) cylinder(d = head_d, h = head_h + 1);
        }
    }
}

module tray(right) {
    difference() {
        union() {
            difference() {
                linear_extrude(z_wall_top) outer2d();
                translate([0, 0, floor_t]) linear_extrude(z_wall_top) pocket2d();
            }
            for (h = holes) translate([h[0], h[1], floor_t - 0.01]) cylinder(r = boss_r, h = under_h + 0.01);
        }
        for (h = holes) translate([h[0], h[1], z_pcb_bot - insert_depth]) cylinder(d = insert_hole_d, h = insert_depth + 1);
        usb_cut();
        pwr_cut();
        // under the hat the walls stop short of it
        if (right) translate([0, 0, z_hat - 0.4]) linear_extrude(50) offset(r = 0.6) hat2d();
    }
    // the wing goes on after the cuts, so its posts keep their full height
    if (right) difference() {
        wing();
        translate([0, 0, floor_t]) linear_extrude(z_wall_top) pocket2d();
    }
}

// ---- plate, modelled in place (z_plate .. z_plate_top, posts down to the PCB)
module plate(right) {
    difference() {
        union() {
            translate([0, 0, z_plate]) linear_extrude(plate_t) plate2d();
            for (i = [0 : len(holes) - 1])
                translate([holes[i][0], holes[i][1], z_pcb_top]) cylinder(r = prad(i), h = plate_gap + 0.01);
        }
        translate([0, 0, z_plate - 1]) linear_extrude(plate_t + 2) { switch_cuts2d(); window2d(); }
        translate([reset_sw[0], reset_sw[1], z_plate - 1]) cylinder(d = reset_d, h = plate_t + 2);
        for (h = holes) translate([h[0], h[1], z_pcb_top - 1]) cylinder(d = screw_clear, h = plate_gap + plate_t + 2);
    }
}

// ---- hat spacer at h2 (right half): plate top to hat underside
module hat_spacer() {
    difference() {
        cylinder(r = post_r, h = z_hat - z_plate_top);
        translate([0, 0, -1]) cylinder(d = screw_clear, h = 20);
    }
}

// ---- tent: a cradle, inner edge up. The tray drops in; the rim stops it sliding.
module below_plane(a) {
    s = tan(tent_angle);
    x0 = -clr - wall - tent_clr - tent_wall;
    multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [s, 0, 1, a - s * x0], [0, 0, 0, 1]])
        translate([x0 - 50, -100, -400]) cube([400, 400, 400]);
}
module tent(right) {
    outer = 400;
    intersection() {
        linear_extrude(outer) offset(delta = tent_clr + tent_wall) case2d(right);
        below_plane(tent_min);
    }
    intersection() {
        linear_extrude(outer) difference() {
            offset(delta = tent_clr + tent_wall) case2d(right);
            offset(delta = tent_clr) case2d(right);
        }
        below_plane(tent_min + tent_rim);
    }
}

// ---- tests
module test_align() {
    // thin floor, low rim, and pins at the 7 holes: drop the bare PCB (sockets down) onto it
    linear_extrude(1.0) outer2d();
    linear_extrude(3.0) difference() { outer2d(); pocket2d(); }
    for (h = holes) translate([h[0], h[1], 0]) cylinder(d = 2.0, h = 5.5);
}

// a column-1 section of the left plate (SW1, SW6, posts h5 and h6) and the tray wall next to it
module test_plate() {
    intersection() {
        union() { plate(false); }
        translate([-10, 36, 0]) cube([31, 40, 50]);
    }
}

// ---- output
module mirror_if(m) { if (m) mirror([1, 0, 0]) children(); else children(); }
module plate_print(right) { rotate([180, 0, 0]) translate([0, 0, -z_plate_top]) plate(right); }

if (part == "tray_left") tray(false);
if (part == "tray_right") mirror([1, 0, 0]) tray(true);
if (part == "plate_left") plate_print(false);
if (part == "plate_right") mirror([1, 0, 0]) plate_print(true);
if (part == "hat_spacer") hat_spacer();
if (part == "tent_left") tent(false);
if (part == "tent_right") mirror([1, 0, 0]) tent(true);
if (part == "test_align_left") test_align();
if (part == "test_align_right") mirror([1, 0, 0]) test_align();
if (part == "test_plate") rotate([180, 0, 0]) translate([0, 0, -z_plate_top]) test_plate();

module assembly(right) {
    color("SlateGray") tray(right);
    color("DarkGreen", 0.9) translate([0, 0, z_pcb_bot]) linear_extrude(pcb_t) board2d();
    color("Gainsboro") plate(right);
    color("DimGray", 0.8) for (s = switches)
        translate([s[0], s[1], z_pcb_top]) rotate(s[2]) translate([-8.75, -8.25, 5.0]) cube([17.5, 16.5, 2.5]);
    if (right) {
        color("Orange") translate([h2[0], h2[1], z_plate_top]) hat_spacer();
        color("DarkGreen", 0.9) translate([0, 0, z_hat]) linear_extrude(1.6) hat2d();
        color("Ivory") translate([pad_c[0] - 23.1, pad_c[1] - 21.6, z_hat + 1.6]) cube([46.2, 43.2, 3.43]);
    }
}
if (part == "assembly_left") assembly(false);
if (part == "assembly_right") mirror([1, 0, 0]) assembly(true);

echo(str("levels: pcb ", z_pcb_bot, "-", z_pcb_top, ", plate ", z_plate, "-", z_plate_top,
         ", wall top ", z_wall_top, ", hat underside ", z_hat));
