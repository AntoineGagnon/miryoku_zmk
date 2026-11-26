# Floating BOM (Mouser.ca)

Quantities are for one build. **Mouser #** is filled in only where it was seen in a source; every
other line links a mouser.ca search by manufacturer part number. To order everything at once,
upload `BOM.csv` with Mouser's BOM tool (it matches on the MPN column), then check each match.

If JLCPCB assembles the hat (see the README), skip J2, R1, R2, R3 and C1 here.

| Ref | Qty | Manufacturer | MPN | Mouser # | Notes |
| --- | --- | --- | --- | --- | --- |
| (none) | 1 | Azoteq | TPS43-201A-S | 957-TPS43-201A | Mouser drops the `-S`. Seen on Mouser's regional sites; Canadian stock unknown. [search](https://www.mouser.ca/c/?q=TPS43-201A) |
| J2 | 1 | Hirose | FH12-6S-0.5SH(55) | 798-FH12-6S-0.5SH55 | 6-pin 0.5 mm FFC connector, bottom contact. Mouser # from an aggregator listing. [search](https://www.mouser.ca/c/?q=FH12-6S-0.5SH%2855%29) |
| (none) | 1 | Mill-Max | 310-93-105-41-001000 | not confirmed | 5-pin 310 riser. If Mouser lacks the 5-pin, any 310-93-1xx-41-001000 cuts to length (e.g. -106 or -108). [search](https://www.mouser.ca/c/?q=310-93-105-41-001000) |
| J1 | 5 | Mill-Max | 3320-0-00-15-00-00-03-0 | not confirmed | 0.020" pins: fit a 310 socket (0.015" to 0.025") and the hat's 1.0 mm holes. Any Mill-Max pin you use to socket a nice!nano works. [search](https://www.mouser.ca/c/?q=3320-0-00-15-00-00-03-0) |
| R1, R2 | 2 | Yageo | RC0603FR-074K7L | not confirmed | 4.7 k 0603. Any 0603 4.7 k 1% works. [search](https://www.mouser.ca/c/?q=RC0603FR-074K7L) |
| R3 | 1 | Yageo | RC0603FR-0710KL | not confirmed | 10 k 0603. [search](https://www.mouser.ca/c/?q=RC0603FR-0710KL) |
| C1 | 1 | Murata | GRM188R71C105KA12D | not confirmed | 1 uF 0603 X7R 16 V. Two aggregators flag this MPN as end-of-life; any 1 uF 0603 X7R 10 V+ works. [search](https://www.mouser.ca/c/?q=1uF+0603+X7R) |
| (none) | 1 | Molex | 15166-0053 | not confirmed | 6-pin 0.5 mm FFC, 51 mm, contacts on the same side (Type A). [search](https://www.mouser.ca/c/?q=15166-0053) |
| (none) | 1 | Molex | 15166-0054 | not confirmed | 6-pin 0.5 mm FFC, 51 mm, contacts on opposite sides (Type D). [search](https://www.mouser.ca/c/?q=15166-0054) |
| (none) | 1 | 3M | SJ5302 | not confirmed | Clear Bumpon, 7.9 mm x 2.2 mm. Check the measured gap first. [search](https://www.mouser.ca/c/?q=SJ5302) |

The A/D cable designations and the 51 mm length come from reseller listings. The 15166 series is
the 0.5 mm pitch one; 15167 is 1.0 mm and won't fit.

## Not from Mouser

| Qty | Part | Where |
| --- | --- | --- |
| 1 | Hat PCB, 2 layers, 1.6 mm | upload `fab/temper-tps43-floating-gerbers.zip` to JLCPCB / PCBWay |
| 1 | Printed tray | `tray/tps43_tray.stl`, PLA or PETG |
| 1 | Cover sheet 45.6 x 42.6 x 1.0 mm | 1 mm acrylic or glass cut to size, or order a 1.0 mm FR4 PCB with no copper (matte black mask looks good) |
| 3 | M2 x 5 screws (pan or button head) | any hardware assortment |
| 1 each | M2 male-female standoff, 5 mm and 6 mm | any hardware assortment; pick after measuring at h2 |

Mouser does stock M2 hardware (Würth, Keystone, Harwin), but I couldn't confirm specific M2
male-female standoff part numbers, and hobby assortments are far cheaper for a handful.
