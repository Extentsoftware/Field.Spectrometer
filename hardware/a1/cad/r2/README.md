# A-1 leaf-transmission clamp - CAD R2 (draft)

R2 corrects assembly faults in [R1](../r1/README.md). **It is a review draft: rendered and exported with OpenSCAD 2021.01, but not printed or fitted.** Do not energise a lamp in any printed part.

## Fixes

| R1 fault | R2 change |
|---|---|
| Hinge barrels overlapped the opposite jaw by about 3.7 mm | Hinge axis moved 5 mm behind the rear face, on short webs |
| Jaw hinge axes were 0.8 mm apart | One shared axis at mid leaf gap (z = 0.4) |
| No pin retention or knuckle side clearance | Left bore 2.9 press, others 3.3, right end blind; 0.4 side clearance; pin 58 mm |
| Gaskets sat below both faces | 1.5 mm sponge silicone in 1.1 pockets: 0.4 protrusion each side |
| Diffuser seat was cut away by the source socket | Seat below the socket floor; cartridge spigot retains the diffuser |
| Cartridge flanges could not enter sockets; collector had no fixings | Spigot enters socket, flange lands on boss; two M3 inserts per cartridge |
| Hard stops overhung magnet pockets | Stops moved to x = +/-29, y = -18 and 14 |

Also changed: diffuser seat now fits the selected 12.5 x 1.6 mm Edmund 63-224; the collector split slot is replaced by a self-tapped M3 grub screw.

## Checks done

In OpenSCAD 2021.01:

- lower, upper, source and collector each export as one simple solid;
- `part="clash"` is empty, and jaw-to-jaw intersection is empty at 0, 1, 5, 15, 30, 60 and 90 degrees open (a -3 degree control does overlap);
- source and collector cartridges, the diffuser, the pin in the upper bore and the magnets show no intersection with their seats;
- review images inspected.

These are model checks. They say nothing about printed tolerances or forces.

## Checks still needed

1. Fit coupons: pin press and free bores, 4.0 mm insert holes, 6.2 mm magnet pockets.
2. Gasket compression, leaf marking, light leakage, and whether four magnets hold the jaws on their stops.
3. Magnet polarity before gluing.

## Unchanged and still provisional

- The source cartridge keeps the R1 MR8 envelope (25.4 mm) for cool fit only. The selected G4 capsule, ceramic holder and thermal assembly are not designed.
- Collimator diameter stays 12.7 mm. The CivilLaser hex body will not fit it, and whether a collimator is needed at all is an open question.
- Lamp wiring exit, fibre strain relief and the electronics enclosure are not drawn.
- Sponge silicone is not yet in the sourced BOM.

## Printing

Black PETG, 0.2 mm layers, four perimeters. Hinge knuckles overhang and will need local support. Drill or ream the hinge bores after printing if tight.

## Export

`part` accepts `assembly`, `open`, `exploded`, `section`, `clash`, `lower`, `upper`, `source`, `collector`, `pin` or `gasket`.
