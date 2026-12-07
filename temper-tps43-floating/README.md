# Temper TPS43 "Floating" (right half)

A trackpad hat for the Temper's **right half without a nice!view**. It plugs into Temper's empty
nice!view header (J2), and an Azoteq TPS43-201A-S sits on top of it in a 3D-printed tray, above the
nice!nano and overhanging the gap between the halves. The nice!nano stays in Temper's sockets
untouched. No interposer, no soldering to Temper.

| Hat, top (faces the trackpad) | Hat, bottom | Tray |
| --- | --- | --- |
| ![top](images/render-top.png) | ![bottom](images/render-bottom.png) | ![tray](images/tray.png) |

- **Hat PCB:** 49.1 x 43.3 mm, 2 layers, **1.6 mm**, plain KiCad 10 project. ERC 0, DRC 0 at all
  severities, 0 unconnected, 0 schematic parity issues.
- **Tray:** `tray/tps43_tray.scad` (OpenSCAD, parametric) and a ready `tray/tps43_tray.stl`.
- **Status:** not yet built. See [What is not verified](#what-is-not-verified).

## Why the nice!view header

With no nice!view on the right, Temper's J2 carries exactly what the trackpad needs, on better pins
than the interposer gets:

| Temper J2 | nice!nano | nRF52840 | Trackpad | TPS43 J1 pin |
| --- | --- | --- | --- | --- |
| 1 MOSI | D2 | P0.17 | SDA | 6 |
| 2 SCK | D3 | P0.20 | SCL | 5 |
| 3 VCC | VCC | | VDDHI (3.3 V) | 4 |
| 4 GND | GND | | GND | 3 |
| 5 CS | D1 | P0.06 | RDY | 1 |
| | | | NRST, held high by R3 | 2 |

- D2/D3 are the nice!nano's **default I2C pins** (`i2c0` in ZMK's nice!nano pinctrl), and all three
  are full-drive pins, not the "low frequency" ones the interposer has to use.
- There's no fifth GPIO on J2, so the trackpad's reset isn't under firmware control. R3 (10 k)
  holds NRST high and the pad resets at power-up. The driver treats reset as optional.
- J2 pin order was read from Temper's KiCad source for the right half (B-side jumpers). Your J2
  jumpers and socket must be fitted, as they are if a nice!view was ever used on that half.

## The stack

```
  tray skin, 0.2 mm      <- one printed layer, the touch surface, part of the tray
  TPS43                  <- slotted in from below, stuck to the skin with its own adhesive,
                            2.1 mm clear of the hat
  printed tray           <- 3.4 mm frame, screwed to the hat in three places
  hat PCB, 1.6 mm        <- the tray's floor; parts and the FFC connector on its underside
  5 Mill-Max pins        <- soldered in the hat, pointing down
  5-pin Mill-Max 310 strip (riser) <- lifts the hat clear of the nice!nano
  Temper's J2 socket
```

Approximate heights above Temper's PCB: hat underside ~5.8 mm, tray top ~10 mm. These depend on
how deep the socket tails seat, so **measure** before you fit the bumper or pick the standoff length.

It is held at three points:

1. **J2 pins** (electrical, and the main support).
2. **Temper's h2 standoff hole**, just south of J2: swap the bottom-plate screw there for an M2
   male-female standoff the height of the hat's underside, then one M2 x 6 screw comes down through
   the tray and the hat into it. The screw head sits in a counterbore in the tray's top face.
3. **A rubber bumper** under the hat, resting on the nice!nano's blank side (marked on the hat's
   bottom silkscreen), sized to the measured gap.

### Where it sits

Measured from Temper's KiCad source, mirrored for the right half:

| Keeps clear of | How |
| --- | --- |
| Inner key column (keycap edge) | tray stops 0.5 mm short of it |
| USB-C plug on the nice!nano | hat starts south of the plug; only the tray's thin north wall passes over it, ~0.5 mm above a standard plug |
| Reset button and power switch | tray covers only the north edge of the reset button, its centre stays open; the power switch lever stays reachable from the side |
| The gap between the halves | the pad overhangs Temper's inner edge by ~27 mm, so leave room between the halves |

## FFC cable

The cable runs from the TPS43's connector (underside of the pad, mounted at 45 degrees), lies flat
in the 2.1 mm cavity, drops through the slot in the hat, and plugs into J2 (the FFC connector on the
hat's underside, Hirose FH12, contacts facing up). J2 is wired **pin N = TPS43 J1 pin N**, but
whether a given cable joins pin 1 to pin 1 depends on its type and folds. The closest published
build, the [SoflePlus2 trackpad](https://xcmkb-docs.gitbook.io/doc/user-manual/sofleplus2/trackpad-assembly)
(TPS43 above the PCB, cable through a slot), uses a 6-pin 0.5 mm, 5-6 cm "forward direction"
(same-side, Type A) cable with the blue stiffener facing the same way at both ends, so try the
same-side cable first. Their board's connector and pin numbering aren't published, so buy an
opposite-side cable too, and **check with a meter before power**. **On this hat the opposite-side
cable is the one that works** (verified on a built unit: the same-side cable gave no trackpad
response, the opposite-side one worked right away):

1. Cable in at both ends, hat **not** plugged into Temper.
2. Beep from the hat's J2 pin marked `1` (bottom silkscreen) to the TPS43 connector's pin-1 tail.
3. It beeps: good. If it beeps on pin 6 instead, the run is mirrored: use the other cable type with a
   half twist. Mirrored puts 3.3 V on the trackpad's GND pin.

## BOM

See the Mouser.ca BOM in `BOM.md`. Summary:

| Ref | Qty | Part |
| --- | --- | --- |
| J1 | 5 | Mill-Max pins (as used to socket a nice!nano), soldered into the hat |
| | 1 | 5-pin Mill-Max 310 socket strip (riser in Temper's J2) |
| J2 | 1 | Hirose FH12-6S-0.5SH(55) |
| R1, R2 | 2 | 4.7 k 0603 |
| R3 | 1 | 10 k 0603 |
| C1 | 1 | 1 uF 0603 X7R |
| | 1 | Azoteq TPS43-201A-S |
| | 1 each | 6-pin 0.5 mm FFC, same-side and opposite-side, ~50 mm |
| | 1 | M2 male-female standoff, length to suit (buy 5 and 6 mm) |
| | 2 | M2 x 4 screws (west corners, blind holes in the tray) |
| | 1 | M2 x 6 screw (h2 boss, from the top) |
| | 1 | adhesive rubber bumper, ~2 mm tall |
| | 1 | hat PCB (`fab/temper-tps43-floating-gerbers.zip`), printed tray |

### Ordering it assembled (JLCPCB)

`fab/jlc/` has everything JLCPCB's assembly service needs for the five SMD parts (J2, R1, R2, R3,
C1). The J1 pins stay hand-soldered.

| File | Upload as |
| --- | --- |
| `temper-tps43-floating-gerbers.zip` | Gerber |
| `temper-tps43-floating-bom.csv` | BOM |
| `temper-tps43-floating-cpl.csv` | CPL (pick and place) |

1. Upload the gerbers: 2 layers, 1.6 mm, any colour. Turn on **PCB Assembly**, choose **Economic**,
   and set the assembly side to **Bottom**.
2. Upload the BOM and CPL. All four LCSC numbers match the BOM: C202118 (FH12), C23162 (4.7 k),
   C25804 (10 k), C15849 (1 uF). The FH12 is an extended part, which adds a small setup fee.
3. **Check the placement preview before paying.** Look hardest at J2: its cable opening should face north
   (toward the FFC slot), with pin 1 at the west end, next to the `1` on the bottom silkscreen. JLC
   often gets connector rotations wrong, so if it's off, rotate it in the preview. The 0603 parts
   can go either way round.

Fitted for you: J2, R1, R2, R3 and C1. You do steps 2 onward below.

## Assembly

1. **Hat, underside:** J2 (the FFC connector) first: flux, drag solder, check the 0.5 mm pins, and
   solder both mounting tabs. Then R1, R2, R3, C1.
2. **Hat pins:** push 5 Mill-Max pins through J1 from the underside, so they point down. To keep
   them straight, plug them into the 310 riser strip while soldering. Solder on the top side, then
   **trim them flush**: the pad sits only 2.1 mm above that face.
3. **Pad into the tray:** peel the TPS43's liner and press the pad into the tray's pocket from
   below, touch side against the skin. This bond is effectively permanent, so line it up first.
4. **Cable and hat:** plug the FFC into the TPS43, pass it through the hat's slot, plug it into J2.
   Ring it out (above). Screw the tray to the hat with two M2 x 4 from underneath (west corners,
   self-tapping into the blind holes in the bosses). M2 x 5 would push through the skin.
5. **Fit:** plug the riser into Temper's J2 socket and the hat into the riser. Measure the gap from
   the hat's underside to the nice!nano and to the top of Temper's h2 hole. Fit the standoff at h2 and
   the bumper.
6. **Third screw:** M2 x 6 from the top through the tray's h2 boss and the hat into the standoff.

**Printing the tray:** upside down (top face on the bed, so the skin is the first layer), no
supports, PLA or PETG, 0.2 mm layers. All dimensions are parameters at the top of the `.scad`: pad
tolerance, cavity height, skin thickness. Re-export with
`openscad -o tray/tps43_tray.stl tray/tps43_tray.scad`.

## ZMK firmware

Driver: [`AYM1607/zmk-driver-azoteq-iqs5xx`](https://github.com/AYM1607/zmk-driver-azoteq-iqs5xx).
With this repo's workflow, add `AYM1607/zmk-driver-azoteq-iqs5xx/main` to the `modules` input and
keep `CONFIG_ZMK_POINTING=y` and add `CONFIG_I2C=y` (without the nice!view nothing else enables I2C,
so the driver is silently skipped and the link fails with `undefined reference to __device_dts_ord_N`).
Build the right half **without** `nice_view_adapter nice_view`:
`shield="temper_right, temper_left nice_view_adapter nice_view"`.

`config/temper_right.overlay` (peripheral):

```dts
/* Temper's i2c0 (pro_micro_i2c) is already enabled on D2/D3; the trackpad joins it. */
&pro_micro_i2c {
    status = "okay";
    clock-frequency = <I2C_BITRATE_FAST>;

    tps43: iqs5xx@74 {
        compatible = "azoteq,iqs5xx";
        reg = <0x74>;
        rdy-gpios = <&pro_micro 1 GPIO_ACTIVE_HIGH>;   /* D1, J2's CS pin */
        one-finger-tap;
        two-finger-tap;
        press-and-hold;
        scroll;
    };
};

/* temper.dtsi declares an SSD1306 OLED on this bus; there is none */
&oled {
    status = "disabled";
};

/* Temper's underglow SPI claims P0.06 (D1), which is RDY here */
&spi3 {
    status = "disabled";
};

/ {
    split_inputs {
        #address-cells = <1>;
        #size-cells = <0>;
        tps43_split: tps43_split@0 {
            compatible = "zmk,input-split";
            reg = <0>;
            device = <&tps43>;
        };
    };
};
```

`config/temper_left.overlay` (central, keeps its nice!view):

```dts
/ {
    split_inputs {
        #address-cells = <1>;
        #size-cells = <0>;
        tps43_split: tps43_split@0 {
            compatible = "zmk,input-split";
            reg = <0>;
        };
    };

    tps43_listener: tps43_listener {
        compatible = "zmk,input-listener";
        device = <&tps43_split>;
    };
};
```

## What is not verified

- **Heights.** The riser height, the nice!nano's top surface, and therefore the bumper and standoff
  lengths, all come from datasheet numbers, not a built board. Measure at step 5.
- **The TPS43's corner radius and connector position.** The datasheet doesn't dimension them. The
  tray pocket allows 0.25 mm per side and a 3 mm corner radius; adjust `pad_r` / `tol` if the pad
  doesn't drop in.
- **Cable mapping.** See the FFC section. The meter check is mandatory.
- **Stiffness.** A press on the part overhanging the gap tries to tip the whole thing over the J2
  pins and the bumper, and it is held down mainly by the h2 screw (plus the pins' grip in the
  socket). That should be fine for touches and taps; don't lean on it.
- **Keycap height.** The pad sits roughly level with choc keycap tops. I couldn't confirm Temper's
  exact keycap height.

## Files

| Path | What |
| --- | --- |
| `temper-tps43-floating.kicad_pro/.kicad_sch/.kicad_pcb` | the hat (stock KiCad libraries only) |
| `tray/tps43_tray.scad`, `tray/tps43_tray.stl` | the printed tray |
| `fab/` | gerbers, drill, zip for the fab, schematic PDF |
| `fab/jlc/` | JLCPCB assembly upload: gerbers, BOM, CPL |
| `images/` | renders |
