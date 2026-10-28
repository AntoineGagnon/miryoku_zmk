# Temper TPS43 interposer (right half)

A 0.8 mm board that sits between the Temper's MCU sockets and the nice!nano v2 on the **right
half**, and breaks four free GPIOs, 3.3 V and GND out to a 6-pin 0.5 mm FFC connector for an
Azoteq TPS43-201A-S trackpad. All 24 controller pins pass straight through.

![top view render](images/render-top.png)

- **Board:** 30.75 x 32.3 mm, 2 layers, 0.8 mm FR-4, ENIG recommended
- **Project:** plain KiCad 10. Open `temper-tps43-interposer.kicad_pro` and edit it like any
  other project. Nothing is generated; the schematic and board are the source of truth.
- **Checks:** ERC 0 errors / 0 warnings. DRC 0 violations at all severities, 0 unconnected,
  0 schematic parity issues.
- **Status:** not yet built. See [What is not verified](#what-is-not-verified).

## How it fits

The nice!nano no longer plugs into Temper directly. Instead:

```
  nice!nano v2 (blank side up, its own Mill-Max pins)
        |  plugs into
  2x 12-pin Mill-Max 310 socket strips, soldered on top of this board
        |  the strips' 0.51 mm solder tails pass through the board and plug into
  Temper's own Mill-Max 310 sockets
```

That is one part per hole. A 310 socket's tail is 0.020" (0.51 mm) and a 310 socket accepts
0.015" to 0.025" (0.38 to 0.64 mm) leads (Mill-Max datasheet), so a 310 strip stacks directly
into another 310 strip. The holes are 0.8 mm for that tail. The board is 0.8 mm thick, which
leaves 2.4 mm of tail below the board to seat in Temper's sockets.

The outline was measured from the Temper KiCad source (`raeedcho/temper`, `pcb/temper.kicad_pcb`),
mirrored for the right half:

| Constraint (right half, top view) | Where | Margin |
| --- | --- | --- |
| Temper U1 holes | columns 15.24 mm apart, rows 2.54 mm | holes match 1:1 |
| Top plate cutout edge (east) | 1.9 mm past the board's east edge | plate never overlaps the board |
| nice!view header J2 socket body (south) | 1.27 mm past the board's south edge | clear |
| Temper's inner board edge (west) | 11.3 mm in from the wing's west edge | wing overhangs the gap between halves |
| Temper's north board edge | 2.3 mm past the board's north edge | board stays on Temper |

The **wing** carrying J1, R1, R2 and C1 hangs past Temper's inner edge, into the gap between the
halves, which is where the trackpad goes. No component sits under the nice!nano: the controller is
blank side up, so its own parts (and the underside of its USB-C) face this board with ~2.4 mm of
clearance, exactly as they faced Temper before.

**The nice!nano rises by about 3.2 mm**, so the nice!view must rise by the same amount or it will
hit the controller. Plug one extra 5-pin Mill-Max 310 strip into Temper's J2 socket and the
nice!view into that. Both stacks are then "a 310 tail in Temper's socket, then a 310 socket
body", so they rise by the same amount.

## Pinout

Temper leaves D0, D8, D9, D10, D14 and D16 unconnected (its netlist marks them so). Used here:

| Signal | nice!nano | nRF52840 | U1 pin | J1 pin | TPS43 J1 pin |
| --- | --- | --- | --- | --- | --- |
| RDY (data ready, interrupt) | D14 | P1.11 | 15 | 1 | 1 |
| NRST (trackpad reset) | D0 | P0.08 | 2 | 2 | 2 |
| GND | GND | | 3, 4, 23 | 3, MP | 3 |
| VDDHI (3.3 V) | VCC | | 21 | 4 | 4 |
| SCL | D8 | P1.04 | 11 | 5 | 5 |
| SDA | D9 | P1.06 | 12 | 6 | 6 |

- Pin numbers come from ZMK's `nice_nano/arduino_pro_micro_pins.dtsi`. The TPS43 pinout is the
  Azoteq *Trackpad Module Datasheet* v1.06 (Aug 2025), Table 2.1. The 2016 v1.02 datasheet has a
  **different** table (`RDY, SDA, GND, VDDHI, SCL, NRST`); do not use it.
- **NFC pins D10/D16 (P0.09/P0.10) are deliberately unused**, so there is no NFC-as-GPIO setting to
  get right (it moved from Kconfig to devicetree between Zephyr versions).
- **Trade-off:** SCL and SDA are on P1.04/P1.06, which Nordic lists as "low frequency I/O" pins.
  They work for I2C, and most nice!nano trackpad builds use them, but if the trackpad is flaky,
  drop the bus to `I2C_BITRATE_STANDARD` (100 kHz) before suspecting the board.
- R1/R2 are 4.7 k pull-ups. C1 (1 uF) decouples the TPS43 supply. VCC is the nice!nano's switched
  3.3 V rail, the same one the nice!view uses. The TPS43 maximum is 3.6 V.

## The FFC cable: check it before you power anything

J1 is wired so that **J1 pin N carries TPS43 J1 pin N**. Your cable has to join pin 1 to pin 1.
The board can't guarantee that, because it depends on how you mount the trackpad.

- J1 here is a Hirose FH12 (bottom contact): the cable's contacts face **down** at this end.
  Pin 1 is the north pad, marked `1` on the silkscreen.
- The TPS43's own ZIF connector is on the **underside** of the module and mounted at **45
  degrees** (see the module photos in the datasheet), so the cable will have a fold near the
  trackpad.
- Every fold or twist can flip which face the contacts are on and which end pin 1 lands on.
  Same-side ("Type A") and opposite-side ("Type B", Molex "Type D") cables differ in exactly
  this. For what it's worth, the Paicorea keyboard wires the same FH12 connector the other way
  round (its pin 1 is SDA), which is what its own mounting needs.

So buy both cable types (they cost about a dollar), route the one that seats properly at both ends,
and then **check it with a meter before the nice!nano goes in**:

1. Cable plugged in at both ends, nice!nano **out**.
2. Beep from the J1 pad marked `1` here to the pin-1 solder tail of the TPS43's connector.
3. It beeps: correct. Also check pad 3 (GND) here against the TPS43's pin-3 tail.
4. It beeps on the TPS43's pin **6** instead: the run is mirrored. Use the other cable type with a
   half twist (180 degrees about its length) in the run. Do not power it as is: mirrored puts 3.3 V
   on the trackpad's GND pin.

## BOM

| Ref | Qty | Part | Notes |
| --- | --- | --- | --- |
| U1 | 2 | Mill-Max 310-93-112-41-001000 (12-pin 310 socket strip) | soldered on top, tails into Temper |
| | 1 | Mill-Max 310-93-105-41-001000 (5-pin 310 strip), or 5 pins cut from a longer 310 strip | nice!view riser, no soldering |
| J1 | 1 | Hirose FH12-6S-0.5SH(55) | 6-pos 0.5 mm FFC, bottom contact, right angle |
| R1, R2 | 2 | 4.7 kOhm, 0603 | I2C pull-ups |
| C1 | 1 | 1 uF, 0603, X7R, 10 V or more | |
| | 1 | Azoteq TPS43-201A-S | the `2` in `201A` is the ZIF connector variant |
| | 1 each | 6-pos 0.5 mm FFC, same-side and opposite-side contacts, length to suit | see the cable section |
| | 1 | this PCB | `fab/temper-tps43-interposer-gerbers.zip` |

**Do not use square 2.54 mm header pins anywhere in this stack.** They are 0.64 mm square and will
ruin a 310 socket.

## Assembly

1. **SMD first:** J1 (flux, drag solder, then check the 0.5 mm pins for bridges; solder both
   mounting tabs, they are the only mechanical retention), then R1, R2, C1.
2. **Socket strips:** push the two 12-pin 310 strips into the top of the board. Plug the nice!nano
   into them to hold them square, turn it all over, and solder the tails on the **bottom**. Use
   very little solder: anything that wicks down a tail makes it too fat for Temper's sockets.
   Keep the fillet within ~0.5 mm of the board and check that the tails are still clean below that.
3. **nice!view riser:** plug the 5-pin 310 strip into Temper's J2 socket and the nice!view into it.
4. **Install:** unplug the nice!nano from Temper. Dress the battery wires flat under the controller
   area (the board's bottom ground plane sits over them, as the nice!nano did). Plug the interposer
   into Temper's sockets with the silkscreen `USB` arrow pointing at Temper's USB end. Then plug in
   the nice!nano, **blank side up**.
5. **Cable:** connect and ring it out (previous section) before applying power.

## Ordering the PCB

Upload `fab/temper-tps43-interposer-gerbers.zip` (or the `.kicad_pcb`).

- 2 layers, **0.8 mm** thickness, 1 oz copper
- ENIG recommended (0.5 mm pitch connector); HASL works if you are careful
- Minimum track / gap 0.2 / 0.2 mm, minimum drill 0.3 mm (vias), plated holes 0.8 mm

## ZMK firmware

Driver: [`AYM1607/zmk-driver-azoteq-iqs5xx`](https://github.com/AYM1607/zmk-driver-azoteq-iqs5xx).
With this repo's workflow, add it via the `modules` input: `AYM1607/zmk-driver-azoteq-iqs5xx/main`.
Keep `CONFIG_ZMK_POINTING=y` (already in your `kconfig` input) for both halves.

The trackpad goes on **i2c1**. On this build i2c0 is Temper's OLED bus (disabled by
`nice_view_adapter`), spi0 is the nice!view and spi3 is Temper's underglow, so i2c1 is free.

`config/temper_right.overlay` (peripheral, where the trackpad is):

```dts
&pinctrl {
    i2c1_default: i2c1_default {
        group1 {
            psels = <NRF_PSEL(TWIM_SDA, 1, 6)>,   /* D9 */
                    <NRF_PSEL(TWIM_SCL, 1, 4)>;   /* D8 */
        };
    };
    i2c1_sleep: i2c1_sleep {
        group1 {
            psels = <NRF_PSEL(TWIM_SDA, 1, 6)>,
                    <NRF_PSEL(TWIM_SCL, 1, 4)>;
            low-power-enable;
        };
    };
};

&i2c1 {
    compatible = "nordic,nrf-twim";
    status = "okay";
    clock-frequency = <I2C_BITRATE_FAST>;
    pinctrl-0 = <&i2c1_default>;
    pinctrl-1 = <&i2c1_sleep>;
    pinctrl-names = "default", "sleep";

    tps43: iqs5xx@74 {
        compatible = "azoteq,iqs5xx";
        reg = <0x74>;
        rdy-gpios = <&pro_micro 14 GPIO_ACTIVE_HIGH>;   /* D14 */
        reset-gpios = <&pro_micro 0 GPIO_ACTIVE_LOW>;   /* D0 */
        one-finger-tap;
        two-finger-tap;
        press-and-hold;
        scroll;
    };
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

`config/temper_left.overlay` (central):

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

ZMK's external-power control switches the nice!nano VCC rail, so turning ext power off (or ZMK
doing it on sleep) also powers the trackpad down, as it does the nice!view.

## What is not verified

Checked against sources: Temper's footprint geometry and netlist, ZMK's pin map, the Azoteq v1.06
pinout, Mill-Max 310 dimensions, and the driver's devicetree binding. Not checked, because it needs
the parts in hand:

- **The cable mapping.** The TPS43 ZIF connector's contact side is inferred, not documented. That
  is why the meter check above is mandatory.
- **Seating depth.** How far a 310 tail sinks into Temper's 310 socket sets the final height. The
  nice!view riser is designed to rise by the same amount, but check the gap above the nice!nano
  before you close anything up.
- **BLE range.** The board adds a ground plane under the nice!nano at about the distance Temper's
  own plane used to be. On top, copper is only poured on the wing, not under the controller.
  It should be no worse than stock, but that hasn't been measured.

## Files

| Path | What |
| --- | --- |
| `temper-tps43-interposer.kicad_pro/.kicad_sch/.kicad_pcb` | the project |
| `lib/temper_tps43.kicad_sym`, `lib/temper_tps43.pretty/` | project-local nice!nano pass-through symbol and Mill-Max 310 footprint (0.8 mm holes, pins in Pro Micro order, mirrored for blank-side-up) |
| `fab/` | gerbers, drill files, zip for the fab, schematic PDF |
| `images/` | 3D renders |
