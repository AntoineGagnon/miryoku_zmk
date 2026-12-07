# Temper keyboard case (with the TPS43 trackpad)

A 3D-printed case for both Temper halves, for home FDM printing. The right half carries the
floating TPS43 trackpad hat from `../temper-tps43-floating` in a holder that hides the hat, the
riser and the nice!nano. An optional bar slides into a slot under each half to tent it.

![Both halves](img/case.png)

All positions come from Temper's own KiCad file (`raeedcho/temper`, `pcb/temper.kicad_pcb`):
the outline, the 7 M2 holes, the 18 switches, the reset button, the power switch and the
nice!nano. `gen_data.py` writes them to `temper_data.scad`.

## How it goes together

Each half is a **bottom shell** and a **top shell**:

```
  keycaps
  top shell      <- the 1.2 mm switch plate is its top face, walls flush with it, posts down to the PCB
  PCB
  bottom shell   <- floor, low walls up to the PCB underside, bosses with heat-set inserts, tent slot
```

M2 x 8 screws go down through the top shell posts and the PCB into the inserts. A 1 mm tongue
on the bottom shell's walls keys into the top shell. The top edges are rounded.

On the **right half**, the trackpad holder sits on the top shell:

- The pad slots into it from below, under a 0.2 mm skin (the same pocket as the old tray).
- Over the board its skirt sits on the top shell and hides the hat, the riser and the nice!nano.
- Past the board's inner edge it overhangs as a 5.8 mm slab, like finestedm's case. Nothing
  sits under it.
- Where it leaves the board, it hooks over the outside of the case's inner wall, down to the
  shell joint, and the hat rests on top of the hook.
- It's screwed down at h2 (through the hat and a spacer) and at H1 (through the neck), and the
  hat screws up into it from below. The J2 pins carry only signals.
- The neck flows from the holder's corner down onto the top shell, stopping 1.5 mm short of the
  thumb key. It covers the hat's tab, the h2 spacer and the H1 screw.

![Right half](img/holder.png)

![Exploded right half: bottom shell, PCB, top shell, spacer, hat, holder](img/exploded.png)

What's left open:

| Opening | Where |
| --- | --- |
| nice!nano and nice!view (left) | open in the top shell |
| Reset | 2.5 mm pinhole. Left in the top shell, right through the neck. Use a paperclip |
| USB-C | notch in the north wall (and in the holder on the right), 13 mm wide |
| Power switch | notch in the inner wall. On the right, it's just south of the holder's hook |

Without a reset button, a power cycle only reboots. To flash, use the `U_BOOT` key in your
Miryoku layers, or double-press reset through the pinhole if the firmware won't respond.

## Tenting

Each bottom shell has a dovetail slot under the floor, open at the south end. A knife-rest bar
slides in from the south and stops at the north end, lifting the inner edge to 10 degrees. Slide
it out and the half sits flat on its feet again.

The slot is in the same place on both halves, under the inner edge, so one bar design fits both.

![Tented](img/tented.png)

![The slot and the bar, from underneath](img/tent_slot.png)

## Parts

Export with `openscad -D 'part="NAME"' -o stl/NAME.stl temper_case.scad`. All of them are
already in `stl/`.

| Part | Print orientation | Notes |
| --- | --- | --- |
| `bottom_left`, `bottom_right` | as exported, floor down | no supports. The right one is the left one mirrored |
| `top_left`, `top_right` | as exported, top face down | supports under the rounded edge |
| `holder` | as exported, skin down | right half. Supports under the rounded edge, the neck and the overhang's rim. The skin is the first layer |
| `hat_spacer` | as exported | 1, right half, inside the neck |
| `tent_bar` | as exported, standing on its end | optional, print 2. No supports. 62 mm long, 21 mm tall |
| `test_align_left/right` | as exported | test print, see below |
| `test_plate` | as exported | test print, see below |
| `test_slot` | as exported | test print, see below |

PLA or PETG, 0.2 mm layers, 3 perimeters.

The holder replaces `../temper-tps43-floating/tray/tps43_tray.stl` for this case. The pad pocket
is the same.

## Hardware

| Qty | Part |
| --- | --- |
| 14 | M2 heat-set inserts, 3.2 mm OD x 2 mm (holes are 3.0 mm, 3.8 mm deep) |
| 12 | M2 x 8 pan or button head (7 left, 5 right: every hole except h2 and H1) |
| 1 | M2 x 16 (right, down at h2 through the holder, the hat and the spacer) |
| 1 | M2 x 10 (right, down at H1 through the neck) |
| 2 | M2 x 4 (right, up through the hat's two overhang holes into the holder) |
| 8 | small adhesive rubber feet, at least 2.2 mm tall (taller than the 1.5 mm rails), e.g. 3M SJ5302. Keep them off the slot |

On the right, h2 and H1 hold the holder as well as the top shell, so they get the longer screws.

## Test prints first

1. **`test_align_left`** (and `_right`): a thin floor, a low rim, and pins at the 7 holes. Drop
   the bare PCB on it, sockets down. Every pin should go through a hole, and the board should sit
   inside the rim with a little play. This checks the outline and the hole positions.
2. **`test_plate`**: column 1 of the left top shell (two switches, posts h5 and h6). Rest it on
   the PCB and push two switches through it into their sockets. They should click into the plate
   *and* bottom out in the sockets. If they float, change `plate_gap` (2.2 mm).
3. **`test_slot`**: the north end of the left slot and a 15 mm piece of the bar. The bar should
   slide in with light friction and not drop out when you turn it over. Too tight or too loose,
   change `bar_clr` (0.2 mm per side).

## Parameters

At the top of `temper_case.scad`:

| Parameter | Default | What it sets |
| --- | --- | --- |
| `hat_gap` | 7.5 | PCB top to the hat's underside, from the M2 standoff that used to hold the hat at h2. Sets the holder height and the spacer (4.1 mm) |
| `under_h` | 2.5 | PCB underside to the floor. The hot-swap sockets need ~1.85 mm |
| `plate_gap` | 2.2 | from `test_plate` |
| `tent_angle` | 10 | sets the bar heights. Re-export `tent_bar_left` and `tent_bar_right` for another angle, or print a few |
| `bar_clr` | 0.2 | from `test_slot` |
| `neck_reach`, `neck_gap` | 17, 1.5 | how far the neck spreads, and how close it gets to the thumb key |

## Assembly

1. Press the inserts into the bottom shell bosses, flush with the boss tops.
2. Clip the switches into the top shell, plug them into the PCB's sockets, drop the PCB into the
   bottom shell and close the top shell over it. M2 x 8 through every post (on the right, every
   post except h2 and H1).
3. Right half:
   1. Put the spacer on the top shell at h2.
   2. Turn the holder over, drop the pad into its pocket, lay the hat on it with the FFC
      connected, and drive the two M2 x 4 through the hat's overhang holes into the holder.
   3. Turn the pair back over and lower it onto the half, so the J2 pins go into the riser, the
      skirt seats on the top shell and the hook slides down the outside of the inner wall.
   4. One M2 x 16 goes down through the holder's counterbore at h2, the hat, the spacer, the top
      shell post and the PCB into the h2 insert. One M2 x 10 goes down through the neck at H1.
4. Keycaps.
5. Feet: two along the outer edge and two near the inner edge, clear of the slot. To tent, slide
   the bar in from the south until it stops.

## Regenerating the data

```
python3 gen_data.py path/to/temper.kicad_pcb ../temper-tps43-floating/temper-tps43-floating.kicad_pcb
```

The images in `img/` come from the `render_pair`, `render_right`, `render_tented`,
`render_exploded` and `render_slot` parts, for example:

```
openscad --render -D 'part="render_pair"' --imgsize=1600,850 --camera=150,40,0,38,0,0,470 -o img/case.png temper_case.scad
```
