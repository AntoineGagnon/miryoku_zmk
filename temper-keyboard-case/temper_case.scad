// Temper keyboard case, both halves, with the TPS43 trackpad on the right and an optional slide-in tent bar.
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
// Parts: tray_left, tray_right, plate_left, plate_right, hat_spacer, tent_bar_left, tent_bar_right,
//        test_align_left, test_align_right, test_plate, test_slot, assembly_left, assembly_right
// Renders: render_pair, render_tented, render_exploded, render_slot

include <temper_data.scad>

part = "assembly_right";

/* [Stack] */
floor_t = 2.0;
under_h = 2.5;       // PCB underside to tray floor (hot-swap sockets are ~1.85 mm)
pcb_t = 1.6;
plate_gap = 2.2;     // PCB top to plate underside, Choc V1. Check with test_plate
plate_t = 1.2;       // Choc V1 plate thickness
top_h = 6.0;         // tray wall height above the PCB top
hat_gap = 7.5;       // PCB top to the trackpad hat underside: the M2 standoff that held it at h2

/* [Fit] */
clr = 0.4;           // PCB edge to wall
wall = 2.4;
corner = 1.0;        // outside corner rounding
plate_clr = 0.3;     // plate edge to wall
cut = 13.9;          // Choc V1 plate cutout (13.8 nominal + print tolerance)

/* [Hardware] M2 x 3.2 OD x 2 mm heat-set inserts */
insert_hole_d = 3.0;
insert_depth = 3.8;  // deep enough for the M2 x 16 at h2 to bottom out past the insert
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

/* [Tent] slide-in bar under the inner edge */
tent_angle = 10;     // degrees, inner edge up
foot_h = 2.2;        // rubber feet (3M SJ5302 is 2.2 mm). Must be taller than rail_h
foot_inset = 5;      // outer feet, from the outer wall
rail_h = 1.5;        // dovetail rails under the floor
rail_w = 2.5;
slot_wo = 8;         // slot width at the rail bottoms (the opening)
slot_wi = 10;        // slot width at the floor (the undercut)
bar_clr = 0.2;       // per side, bar tongue in the slot
bar_tip = 0.3;       // gap between the tongue and the floor
bar_base = 26;       // bar width on the desk
slot_x_left = 100;   // under the inner edge, clear of the thumb cluster
slot_end_left = 78;  // the slot stops 5 mm short of the north wall
bar_len_left = 62;
slot_x_right = 127;  // under the trackpad wing, so pressing the pad can't tip the half
slot_end_right = 76;
bar_len_right = 37;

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
    slot_rails(right);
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

// ---- tent: a dovetail rail under the floor near the inner edge (under the wing on the right),
// open at the south end. A knife-rest bar slides in from the south and stops at the north end.
function slot_x(right) = right ? slot_x_right : slot_x_left;
function slot_end(right) = right ? slot_end_right : slot_end_left;
function bar_len(right) = right ? bar_len_right : bar_len_left;
x_pivot = -clr - wall + foot_inset;   // outer-edge feet, the tray tilts about them

module slot_rails(right) {
    xc = slot_x(right);
    difference() {
        translate([0, 0, -rail_h]) linear_extrude(rail_h + 0.01) intersection() {
            case2d(right);
            translate([xc - slot_wi / 2 - rail_w, -100]) square([slot_wi + 2 * rail_w, slot_end(right) + rail_w + 100]);
        }
        hull() {
            translate([xc - slot_wo / 2, -100, -rail_h - 0.01]) cube([slot_wo, slot_end(right) + 100, 0.01]);
            translate([xc - slot_wi / 2, -100, -0.01]) cube([slot_wi, slot_end(right) + 100, 0.02]);
        }
    }
}

// profile in the tray frame: x across the slot, z up. The desk plane passes under the outer feet.
function z_desk(x) = -foot_h - (x - x_pivot) * tan(tent_angle);
function bar_profile(right) = let (
    xc = slot_x(right),
    w0 = slot_wo - 2 * bar_clr,                                                   // tongue at the rail bottoms
    w1 = slot_wo + (slot_wi - slot_wo) * (rail_h - bar_tip) / rail_h - 2 * bar_clr, // tongue tip
    top = slot_wi / 2 + rail_w, base = bar_base / 2
) [
    [xc - base, z_desk(xc - base)], [xc + base, z_desk(xc + base)],
    [xc + top, -rail_h], [xc + w0 / 2, -rail_h], [xc + w1 / 2, -bar_tip],
    [xc - w1 / 2, -bar_tip], [xc - w0 / 2, -rail_h], [xc - top, -rail_h]
];

// in place, for the renders
module tent_bar_in_place(right) {
    translate([0, slot_end(right), 0]) rotate([90, 0, 0]) linear_extrude(bar_len(right)) polygon(bar_profile(right));
}
// print standing on its end, no supports
module tent_bar(right) {
    translate([-slot_x(right), 0, 0]) linear_extrude(bar_len(right)) polygon(bar_profile(right));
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
if (part == "tent_bar_left") tent_bar(false);
if (part == "tent_bar_right") tent_bar(true);
if (part == "test_slot") {
    // the last 20 mm of the left slot with its floor, and a 15 mm piece of the left bar
    intersection() {
        union() { linear_extrude(floor_t) outer2d(); slot_rails(false); }
        translate([slot_x_left - 12, slot_end_left - 15, -5]) cube([24, 20, 10]);
    }
    translate([slot_x_left + 30, slot_end_left, 0]) linear_extrude(15) translate([-slot_x_left, 0]) polygon(bar_profile(false));
}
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

// README renders: both halves side by side, flat or on the tents
module feet(right) {
    color("Black") for (p = [[x_pivot, 30], [x_pivot, 64], [slot_x_left - 14, 20], [slot_x_left - 14, 72]])
        translate([p[0], p[1], -foot_h]) cylinder(d = 7.9, h = foot_h);
}
module flat(right) { translate([0, 0, foot_h]) { assembly(right); feet(right); } }
module tented(right) {
    translate([x_pivot, 0, 0]) rotate([0, -tent_angle, 0]) translate([-x_pivot, 0, foot_h]) {
        assembly(right);
        feet(right);
        color("Peru") tent_bar_in_place(right);
    }
}
pair_dx = 300;
if (part == "render_pair") { flat(false); translate([pair_dx, 0, 0]) mirror([1, 0, 0]) flat(true); }
if (part == "render_tented") { tented(false); translate([pair_dx, 0, 0]) mirror([1, 0, 0]) tented(true); }
if (part == "render_slot") rotate([0, 180, 0]) {
    color("SlateGray") tray(false);
    color("Peru") translate([0, -80, 0]) tent_bar_in_place(false);
}
if (part == "render_exploded") mirror([1, 0, 0]) {
    color("SlateGray") tray(true);
    color("DarkGreen", 0.9) translate([0, 0, z_pcb_bot + 25]) linear_extrude(pcb_t) board2d();
    color("Gainsboro") translate([0, 0, 50]) plate(true);
    color("Orange") translate([h2[0], h2[1], z_plate_top + 70]) hat_spacer();
    color("DarkGreen", 0.9) translate([0, 0, z_hat + 75]) linear_extrude(1.6) hat2d();
    color("Ivory") translate([pad_c[0] - 23.1, pad_c[1] - 21.6, z_hat + 95]) cube([46.2, 43.2, 3.43]);
}

echo(str("levels: pcb ", z_pcb_bot, "-", z_pcb_top, ", plate ", z_plate, "-", z_plate_top,
         ", wall top ", z_wall_top, ", hat underside ", z_hat));
