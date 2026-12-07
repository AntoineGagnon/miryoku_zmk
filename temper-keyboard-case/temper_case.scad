// Temper keyboard case, both halves, with the TPS43 trackpad on the right and an optional slide-in tent bar.
//
// Per half: a bottom shell (floor, low walls, bosses with heat-set inserts, tent slot) and a top
// shell (the Choc V1 switch plate is its top face, walls flush with it). The PCB sits on the
// bosses, the top shell sits on the PCB, and M2 x 8 screws go down through the top shell posts
// and the PCB into the inserts.
//
// Right half: a trackpad holder covers the hat, the riser and the nice!nano, and the pad slots
// into it from below, under a 0.2 mm skin. Past the board's inner edge it overhangs, like
// finestedm's. It sits on the top shell, hooks over the outside of the inner wall, and is screwed
// down at h2 and H1. A neck runs from the pad down onto the top shell beside the thumb key.
//
// All geometry comes from Temper's KiCad file (temper_data.scad, made by gen_data.py).
// Frame: left half seen from above. The right half is the mirror image.
//
// Export one part at a time, for example:
//   openscad -D 'part="top_left"' -o stl/top_left.stl temper_case.scad
// Parts: bottom_left, bottom_right, top_left, top_right, holder, hat_spacer,
//        tent_bar (print 2), test_align_left, test_align_right, test_plate, test_slot
// Renders: render_pair, render_tented, render_exploded, render_slot, assembly_left, assembly_right

include <temper_data.scad>

part = "assembly_right";

/* [Stack] */
floor_t = 2.0;
under_h = 2.5;       // PCB underside to the floor (hot-swap sockets are ~1.85 mm)
pcb_t = 1.6;
plate_gap = 2.2;     // PCB top to the switch plate underside, Choc V1. Check with test_plate
plate_t = 1.2;       // Choc V1 plate thickness
hat_gap = 7.5;       // PCB top to the trackpad hat underside: the M2 standoff that held it at h2

/* [Fit] */
clr = 0.4;           // PCB edge to wall
wall = 2.4;
corner = 1.0;        // outside corner rounding, seen from above
edge_r = 1.2;        // rounding on the top edges
h_edge_r = 1.5;      // rounding on the holder's top edge
cut = 13.9;          // Choc V1 plate cutout (13.8 nominal + print tolerance)
tongue_h = 1.0;      // bottom shell tongue into the top shell
tongue_clr = 0.15;

/* [Hardware] M2 x 3.2 OD x 2 mm heat-set inserts */
insert_hole_d = 3.0;
insert_depth = 3.8;  // deep enough for the M2 x 16 at h2 to bottom out past the insert
screw_clear = 2.4;
head_d = 4.4;        // counterbores for pan / button heads
head_h = 1.8;
boss_r = 2.6;        // bosses under the PCB (sockets are >= 2.9 mm away)
post_r = 2.6;        // top shell posts down to the PCB
post_r_tight = 1.95; // h5, h6, h7 sit 2.2 mm from a switch cutout
tight_posts = ["h5", "h6", "h7"];

/* [Openings] */
reset_d = 2.5;       // pinhole over the reset button
usb_w = 13;          // USB-C plug overmold clearance
usb_below = 2.5;     // notch depth below the PCB top
pwr_w = 8;           // power switch lever notch
pwr_h = 3.0;
win_m = 0.6;         // margin around the nice!nano

/* [Trackpad holder, right half] */
pad = [43.3, 40.3];  // Azoteq datasheet, +/- 0.2
pad_r = 3.0;
pad_t = 1.13;        // 1.0 mm PCB + 0.13 mm adhesive
pad_tol = 0.25;
pad_cavity = 2.1;    // under the pad: components and the FFC connector
skin = 0.2;          // one layer
hat_t = 1.6;
hat_clr = 0.3;
h_wall = 1.6;        // holder walls
h_wall_w = 1.0;      // west wall under the hat: the nice!nano is 1.4 mm inside the hat edge
h_wall_s = 0.9;      // south wall around the hat
h_r = 3.0;           // holder corner radius, seen from above
pilot_d = 1.7;       // M2 self-tapping, the hat's two overhang screws into the holder
h_lip = 0.8;         // the holder's rim comes this far down past the hat's underside
hook_t = 1.6;        // the holder hooks over the outside of the case's inner wall
neck_gap = 1.5;      // neck edge to the thumb keycap
neck_steps = 60;
neck_reach = 17;     // how far the fillet spreads from the lobe (the H1 screw needs it 3.1 mm thick)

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
slot_x_right = 100;  // same as the left, so one bar fits both halves
slot_end_right = 78;
bar_len_right = 62;

$fn = 40;

// ---- levels
z_split = floor_t + under_h;          // bottom / top shell joint, at the PCB underside
z_pcb_bot = z_split;
z_pcb_top = z_pcb_bot + pcb_t;
z_plate = z_pcb_top + plate_gap;
z_deck = z_plate + plate_t;           // top face of the top shell
z_hat = z_pcb_top + hat_gap;
z_hat_top = z_hat + hat_t;
z_skin = z_hat_top + pad_cavity + pad_t;
z_holder = z_skin + skin;             // top face of the trackpad

bx = max([for (p = board_outline) p[0]]);
h2 = holes[search(["h2"], hole_names)[0]];
H1 = holes[search(["H1"], hole_names)[0]];
pad_c = hat_holes[0] + [-23.4, -14.85];   // TPS43 centre, from the hat's H1
pocket = pad + [2 * pad_tol, 2 * pad_tol];

hat_x0 = min([for (p = hat_outline) p[0]]);
hat_x1 = max([for (p = hat_outline) p[0]]);
hat_y1 = max([for (p = hat_outline) p[1]]);
hat_y0 = min([for (p = hat_outline) if (p[0] > hat_x0 + 10) p[1]]);     // south edge, east of the tab
tab_y0 = min([for (p = hat_outline) p[1]]);                             // the tab down to h2

// holder footprint: flush with the hat on the west (the keys are 0.8 mm away), a thin wall on the
// south (the power switch lever is just south of it), wrapping it on the north and the east
hx0 = hat_x0;
hx1 = hat_x1 + hat_clr + h_wall;
hy0 = hat_y0 - hat_clr - h_wall_s;
hy1 = max(hat_y1 + hat_clr + h_wall, pad_c[1] + pocket[1] / 2 + h_wall);

function is_tight(n) = len([for (t = tight_posts) if (t == n) 1]) > 0;
function prad(i) = is_tight(hole_names[i]) ? post_r_tight : post_r;

// ---- 2D
module board2d() { polygon(board_outline); }
module pocket2d() { offset(delta = clr) board2d(); }
module outer2d() { offset(r = corner) offset(delta = clr + wall - corner) board2d(); }
module hat2d() { polygon(hat_outline); }
module rrect2d(x0, y0, x1, y1, r) { translate([x0 + r, y0 + r]) offset(r = r) square([x1 - x0 - 2 * r, y1 - y0 - 2 * r]); }
module holder2d() { rrect2d(hx0, hy0, hx1, hy1, h_r); }
module pad_pocket2d() { translate(pad_c) offset(r = pad_r) square(pocket - [2 * pad_r, 2 * pad_r], center = true); }

module case2d(right) { outer2d(); }
module case_inner2d(right) { pocket2d(); }

module switch_cuts2d() {
    for (s = switches) translate([s[0], s[1]]) rotate(s[2]) square(cut, center = true);
}

// open the top over the nice!nano, J2 and the battery pads, inside the walls
module window2d() {
    intersection() {
        pocket2d();
        translate([mcu[0] - 9 - win_m, nv_header[1] - 2.0]) square([100, 100]);
    }
}

// extrude with the top edge rounded (stepped, prints fine with supports face down)
module round_top(z0, z1, r, n = 10) {
    translate([0, 0, z0]) linear_extrude(z1 - z0 - r) children();
    for (i = [0 : n - 1]) {
        a0 = 90 * i / n;
        a1 = 90 * (i + 1) / n;
        translate([0, 0, z1 - r + r * sin(a0) - 0.001])
            linear_extrude(r * (sin(a1) - sin(a0)) + 0.002) offset(r = -r * (1 - cos(a1))) children();
    }
}

// ---- openings
module usb_cut(z1 = 50) {
    translate([mcu[0] - usb_w / 2, mcu[1] + 16.5 - 1, z_pcb_top - usb_below])
        cube([usb_w, 50, z1 - (z_pcb_top - usb_below)]);
}
module pwr_cut() {
    translate([power_sw[0], power_sw[1] - pwr_w / 2, z_pcb_top - 0.5])
        cube([bx + clr + wall + 0.5 - power_sw[0], pwr_w, pwr_h + 0.5]);
}

// ---- bottom shell: floor, walls up to the PCB underside, bosses, tent slot
module tongue2d(right) {
    intersection() {
        difference() { offset(delta = -wall / 2) outer2d(); pocket2d(); }
        difference() { case2d(right); case_inner2d(right); }
    }
}

module bottom(right) {
    difference() {
        union() {
            linear_extrude(floor_t) case2d(right);
            linear_extrude(z_split) difference() { case2d(right); case_inner2d(right); }
            translate([0, 0, z_split - 0.01]) linear_extrude(tongue_h + 0.01) tongue2d(right);
            for (h = holes) translate([h[0], h[1], floor_t - 0.01]) cylinder(r = boss_r, h = under_h + 0.01);
        }
        for (h = holes) translate([h[0], h[1], z_pcb_bot - insert_depth]) cylinder(d = insert_hole_d, h = insert_depth + 1);
        usb_cut();
    }
    slot_rails(right);
}

// ---- top shell: switch plate on top, walls down to the PCB underside, posts down to the PCB
module top(right) {
    difference() {
        union() {
            difference() {
                round_top(z_split, z_deck, edge_r) outer2d();
                translate([0, 0, z_split - 1]) linear_extrude(z_plate - z_split + 1) pocket2d();
            }
            for (i = [0 : len(holes) - 1])
                translate([holes[i][0], holes[i][1], z_pcb_top]) cylinder(r = prad(i), h = plate_gap + 0.01);
        }
        translate([0, 0, z_plate - 1]) linear_extrude(plate_t + 2) { switch_cuts2d(); window2d(); }
        translate([reset_sw[0], reset_sw[1], z_plate - 1]) cylinder(d = reset_d, h = plate_t + 2);
        for (h = holes) translate([h[0], h[1], z_pcb_top - 1]) cylinder(d = screw_clear, h = plate_gap + plate_t + 2);
        // the bottom shell's tongue
        translate([0, 0, z_split - 0.01]) linear_extrude(tongue_h + 0.2)
            offset(delta = tongue_clr) tongue2d(right);
        usb_cut();
        pwr_cut();
    }
}

// ---- trackpad holder (right half)
// The neck: a lobe at full height covers the hat's tab (h2 and its spacer), and a fillet flows
// from the lobe down onto the top shell toward the thumb key. Height drops with the distance from
// the lobe along a smoothstep, cut off neck_gap short of the thumb keycap.
thumb = switches[len(switches) - 1];
function rot(p, a) = [p[0] * cos(a) - p[1] * sin(a), p[0] * sin(a) + p[1] * cos(a)];
// point on the line neck_gap outside the thumb keycap's north-east edge, at local y = ly
function thumb_line(ly) = [thumb[0], thumb[1]] + rot([-8.75 - neck_gap, ly], thumb[2]);
function line_y_at(x) = let (p0 = thumb_line(0), p1 = thumb_line(1), t = (x - p0[0]) / (p1[0] - p0[0]))
    p0[1] + t * (p1[1] - p0[1]);
neck_x0 = hx0;
neck_x1 = bx + clr + wall;
lobe_y0 = tab_y0 - hat_clr - h_wall;     // south edge of the lobe, past the hat's tab
lobe_x1 = 103;                           // east end of the lobe
lobe_r = 3;
function smooth_inv(s) = 0.5 - sin(asin(1 - 2 * s) / 3);   // inverse of 3u^2 - 2u^3

module lobe2d() {
    hull() {
        translate([neck_x0, lobe_y0]) square([0.01, hy0 + 3 - lobe_y0]);
        translate([lobe_x1 - lobe_r, lobe_y0 + lobe_r]) circle(r = lobe_r);
        translate([lobe_x1 - lobe_r, hy0 + 3 - 0.01]) square([lobe_r, 0.01]);
    }
}
module neck_bound2d() {
    intersection() {
        polygon([[neck_x0, line_y_at(neck_x0)], [neck_x1, line_y_at(neck_x1)], [neck_x1, hy0 + 3], [neck_x0, hy0 + 3]]);
        offset(delta = -0.4) outer2d();
    }
}
module neck() {
    for (k = [1 : neck_steps]) {
        zk = z_deck + (z_holder - z_deck) * k / neck_steps;
        d = neck_reach * (1 - smooth_inv(k / neck_steps));
        translate([0, 0, z_deck - 1]) linear_extrude(zk - z_deck + 1)
            intersection() { offset(r = max(d, 0.001)) lobe2d(); neck_bound2d(); }
    }
}

module hook2d() {
    intersection() {
        holder2d();
        difference() { offset(delta = 0.1 + hook_t) outer2d(); offset(delta = 0.1) outer2d(); }
        translate([0, power_sw[1] + pwr_w / 2 + 0.6]) square([500, 500]);   // clear of the power switch notch
    }
}
module holder_inner2d() { rrect2d(hx0 + h_wall_w, hy0 + h_wall_s, hx1 - h_wall, hy1 - h_wall, h_r - 1); }

module holder() {
    difference() {
        union() {
            // the slab: pad pocket over the hat, with a rim down past the hat's underside
            round_top(z_hat - h_lip, z_holder, h_edge_r) holder2d();
            // over the board: the skirt down to the top shell, hiding the riser and the nice!nano
            translate([0, 0, z_deck]) linear_extrude(z_hat - z_deck + 0.01) intersection() { holder2d(); outer2d(); }
            // past the board: hooks over the outside of the inner wall, down to the shell joint
            translate([0, 0, z_split]) linear_extrude(z_hat - z_split + 0.01) hook2d();
            neck();
        }
        translate([0, 0, z_split - 1]) linear_extrude(z_deck - z_split + 1) offset(delta = 0.1) outer2d();
        // hollow up to the hat underside: over the board all the way down, past it only the rim
        translate([0, 0, z_deck - 1]) linear_extrude(z_hat - z_deck + 1) intersection() { holder_inner2d(); offset(delta = 0.1) outer2d(); }
        translate([0, 0, z_hat - h_lip - 1]) linear_extrude(h_lip + 1) difference() { holder_inner2d(); offset(delta = 0.1 + hook_t) outer2d(); }
        translate([h2[0], h2[1], z_deck - 1]) cylinder(r = post_r + 0.3, h = z_hat - z_deck + 1);
        translate([0, 0, z_deck - 1]) linear_extrude(z_hat - z_deck + 1) offset(delta = -h_wall) lobe2d();
        // the hat, the pad pocket (the hat is its floor), the screws
        translate([0, 0, z_hat - 0.01]) linear_extrude(hat_t + 0.02) offset(delta = hat_clr) hat2d();
        translate([0, 0, z_hat_top - 0.01]) linear_extrude(z_skin - z_hat_top + 0.01) pad_pocket2d();
        for (i = [0, 1]) translate([hat_holes[i][0], hat_holes[i][1], z_hat_top - 1]) cylinder(d = pilot_d, h = z_skin - z_hat_top + 1);
        translate([hat_holes[2][0], hat_holes[2][1], 0]) cylinder(d = screw_clear, h = 50);
        translate([hat_holes[2][0], hat_holes[2][1], z_hat_top + 2.0]) cylinder(d = head_d, h = 50);
        translate([H1[0], H1[1], 0]) cylinder(d = screw_clear, h = 50);
        translate([H1[0], H1[1], z_deck + 1.5]) cylinder(d = head_d, h = 50);
        translate([reset_sw[0], reset_sw[1], 0]) cylinder(d = reset_d, h = 50);
        usb_cut(z_hat_top - 0.01);
    }
}

// ---- hat spacer at h2 (right half): top shell to hat underside, inside the holder
module hat_spacer() {
    difference() {
        cylinder(r = post_r, h = z_hat - z_deck);
        translate([0, 0, -1]) cylinder(d = screw_clear, h = 20);
    }
}

// ---- tent: a dovetail rail under the floor near the inner edge,
// open at the south end. A knife-rest bar slides in from the south and stops at the north end.
function slot_x(right) = right ? slot_x_right : slot_x_left;
function slot_end(right) = right ? slot_end_right : slot_end_left;
function bar_len(right) = right ? bar_len_right : bar_len_left;
x_pivot = -clr - wall + foot_inset;   // outer-edge feet, the half tilts about them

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

// profile in the case frame: x across the slot, z up. The desk plane passes under the outer feet.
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

// a column-1 section of the left top shell (SW1, SW6, posts h5 and h6) with the wall next to it
module test_plate() {
    intersection() {
        top(false);
        translate([-10, 36, 0]) cube([31, 40, 50]);
    }
}

// ---- output
module face_down(z) { rotate([180, 0, 0]) translate([0, 0, -z]) children(); }

if (part == "bottom_left") bottom(false);
if (part == "bottom_right") mirror([1, 0, 0]) bottom(true);
if (part == "top_left") face_down(z_deck) top(false);
if (part == "top_right") mirror([1, 0, 0]) face_down(z_deck) top(true);
if (part == "holder") mirror([1, 0, 0]) face_down(z_holder) holder();
if (part == "hat_spacer") hat_spacer();
if (part == "tent_bar") tent_bar(false);
if (part == "test_align_left") test_align();
if (part == "test_align_right") mirror([1, 0, 0]) test_align();
if (part == "test_plate") face_down(z_deck) test_plate();
if (part == "test_slot") {
    // the last 20 mm of the left slot with its floor, and a 15 mm piece of the left bar
    intersection() {
        union() { linear_extrude(floor_t) outer2d(); slot_rails(false); }
        translate([slot_x_left - 12, slot_end_left - 15, -5]) cube([24, 20, 10]);
    }
    translate([slot_x_left + 30, slot_end_left, 0]) linear_extrude(15) translate([-slot_x_left, 0]) polygon(bar_profile(false));
}

// ---- renders
c_case = "#34383c";
c_caps = "#e4e2dc";
module keycaps() {
    color(c_caps) for (s = switches)
        translate([s[0], s[1], z_deck + 2.0]) rotate(s[2]) translate([-8.75, -8.25, 0])
            linear_extrude(3.0, scale = 0.94) square([17.5, 16.5]);
}
module assembly(right) {
    color(c_case) bottom(right);
    color("DarkGreen") translate([0, 0, z_pcb_bot]) linear_extrude(pcb_t) board2d();
    color(c_case) top(right);
    keycaps();
    if (!right) color("#111") translate([mcu[0] - 9, mcu[1] - 16.5, z_deck + 2]) cube([18, 33, 1.6]);
    if (right) {
        color("Orange") translate([h2[0], h2[1], z_deck]) hat_spacer();
        color("DarkGreen") translate([0, 0, z_hat]) linear_extrude(hat_t) hat2d();
        color(c_case) holder();
    }
}
if (part == "assembly_left") assembly(false);
if (part == "assembly_right") mirror([1, 0, 0]) assembly(true);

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
if (part == "render_right") mirror([1, 0, 0]) flat(true);
if (part == "render_slot") rotate([0, 180, 0]) {
    color(c_case) bottom(false);
    color("Peru") translate([0, -80, 0]) tent_bar_in_place(false);
}
if (part == "render_exploded") mirror([1, 0, 0]) {
    color(c_case) bottom(true);
    color("DarkGreen") translate([0, 0, z_pcb_bot + 20]) linear_extrude(pcb_t) board2d();
    color(c_case) translate([0, 0, 40]) top(true);
    color("Orange") translate([h2[0], h2[1], z_deck + 60]) hat_spacer();
    color("DarkGreen") translate([0, 0, z_hat + 65]) linear_extrude(hat_t) hat2d();
    color(c_case) translate([0, 0, 90]) holder();
}

echo(str("levels: pcb ", z_pcb_bot, "-", z_pcb_top, ", deck ", z_plate, "-", z_deck,
         ", hat ", z_hat, "-", z_hat_top, ", holder top ", z_holder));
echo(str("holder footprint x ", hx0, "-", hx1, ", y ", hy0, "-", hy1, ", lobe south y ", lobe_y0,
         ", neck south y at west/east ", line_y_at(neck_x0), " / ", line_y_at(neck_x1)));
