# Temper keyboard case (with the TPS43 trackpad)

A 3D-printed case for both Temper halves, for home FDM printing. The right half carries the
floating TPS43 trackpad hat from `../temper-tps43-floating`. An optional tent raises the inner
edges.

All positions come from Temper's own KiCad file (`raeedcho/temper`, `pcb/temper.kicad_pcb`):
the outline, the 7 M2 holes, the 18 switches, the reset button, the power switch and the
nice!nano. `gen_data.py` writes them to `temper_data.scad`.

## How it goes together

Each half is a **tray** and a **switch plate**:

```
  keycaps
  switch plate, 1.2 mm  <- Choc V1 clips, posts down to the PCB at every M2 hole
  PCB
  tray                  <- floor, walls, bosses with heat-set inserts under the PCB
```

M2 x 8 screws go down through the plate posts and the PCB into the inserts, which clamps all
three. The screw heads sit on the plate under the keycaps, like a stock chocofi plate.

The **right tray** has a wing under the part of the trackpad that hangs past the inner edge.
Two posts on the wing and a printed spacer at h2 carry the hat, so finger pressure goes
pad > tray > hat > posts > desk. The J2 pins and riser only carry signals, and there's no
standoff to break.

What's left open:

| Opening | Where |
| --- | --- |
| nice!nano, J2, battery | the plate is open over the controller (nice!view on the left, the hat on the right) |
| Reset | 2.5 mm pinhole in the plate. Use a paperclip. On the right it sits 2.8 mm outside the hat |
| USB-C | notch in the north wall, 13 mm wide |
| Power switch | notch in the inner wall. On the right, reach it from the south, under the hat's edge |

Without a reset button, a power cycle only reboots. To flash, use the `U_BOOT` key in your
Miryoku layers, or double-press reset through the pinhole if the firmware won't respond.

## Parts

Export with `openscad -D 'part="NAME"' -o stl/NAME.stl temper_case.scad`. All of them are
already in `stl/`.

| Part | Print orientation | Notes |
| --- | --- | --- |
| `tray_left`, `tray_right` | as exported, floor down | no supports |
| `plate_left`, `plate_right` | as exported, top face down, posts up | no supports |
| `hat_spacer` | as exported | 1, right half only |
| `tent_left`, `tent_right` | as exported | optional, 10 degrees; the tray drops in, the rim holds it |
| `test_align_left/right` | as exported | test print, see below |
| `test_plate` | as exported | test print, see below |

PLA or PETG, 0.2 mm layers, 3 perimeters.

## Hardware

| Qty | Part |
| --- | --- |
| 14 | M2 heat-set inserts, 3.2 mm OD x 2 mm (holes are 3.0 mm, 3.4 mm deep) |
| 13 | M2 x 8 pan or button head (7 left, 6 right) |
| 3 | M2 x 14 (right: two up through the wing into the trackpad tray, one down at h2) |
| 8 | small adhesive rubber feet (under the trays or the tents) |

The M2 male-female standoff and the old M2 x 4 / M2 x 6 trackpad screws aren't needed anymore.

## Test prints first

1. **`test_align_left`** (and `_right`): a thin floor, a low rim, and pins at the 7 holes. Drop
   the bare PCB on it, sockets down. Every pin should go through a hole, and the board should sit
   inside the rim with a little play. This checks the outline and the hole positions.
2. **`test_plate`**: column 1 of the left plate (two switches, posts h5 and h6). Rest it on the
   PCB and push two switches through it into their sockets. They should click into the plate
   *and* bottom out in the sockets. If they float, change `plate_gap` (2.2 mm).

## Before the full print, check these numbers

At the top of `temper_case.scad`:

| Parameter | Default | What to measure |
| --- | --- | --- |
| `hat_gap` | 5.8 | PCB top to the hat's underside, with the riser fully seated. Sets the wing posts and the spacer |
| `under_h` | 2.5 | PCB underside to the floor. The hot-swap sockets need ~1.85 mm. Raise it if anything else hangs under the PCB |
| `plate_gap` | 2.2 | from `test_plate` |
| `tent_angle` | 10 | 10 degrees makes the tent ~24 mm tall at the inner edge on the left, ~29 mm on the right |

## Assembly

1. Press the inserts into the tray bosses, flush with the boss tops.
2. Clip the switches into the plate, plug them into the PCB's sockets, and drop the PCB into
   the tray. M2 x 8 through every plate post (on the right, every post except h2).
3. Right half: put the spacer on the plate at h2 and seat the hat on the riser, resting on the
   two wing posts and the spacer. Two M2 x 14 go up from under the wing, through the posts and
   the hat, into the trackpad tray's blind holes. One M2 x 14 goes down through the trackpad
   tray's counterbore, the hat, the spacer, the plate post and the PCB into the h2 insert.
4. Keycaps.

## Regenerating the data

```
python3 gen_data.py path/to/temper.kicad_pcb ../temper-tps43-floating/temper-tps43-floating.kicad_pcb
```
