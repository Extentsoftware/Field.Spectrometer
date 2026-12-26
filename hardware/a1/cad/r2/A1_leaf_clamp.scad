/*
  A-1 HYD1 Leaf Transmission Clamp - Concept CAD R2 (DRAFT)
  Units: millimetres

  Status: not yet rendered or printed. Review concept only.
  Do not energise a lamp in any printed part.

  Frames:
    lower jaw: leaf face at z = 0, body below.
    upper jaw: leaf face at z = 0, body above; placed at z = closed_leaf_gap.
    cartridges: spigot tip at z = 0, body towards +z.

  Export example:
    openscad -D 'part="lower"' -o A1_lower.stl A1_leaf_clamp.scad
  part="clash" must produce an empty model (jaw interference check).
*/

$fn = 72;

part = "assembly"; // [assembly,open,exploded,section,clash,lower,upper,source,collector,pin,gasket]

// Jaws
jaw_width = 70;
jaw_depth = 72;
corner_radius = 7;
plate_thickness = 10;
closed_leaf_gap = 0.8;
optical_y = -7;
aperture_diameter = 10;

// Gaskets: closed-cell silicone SPONGE. Protrusion per face = thickness - pocket depth.
// Two protrusions of 0.4 meet with the jaws on their stops, so any leaf is gripped.
gasket_outer_diameter = 22;
gasket_inner_diameter = 12;
gasket_thickness = 1.5;
gasket_pocket_depth = 1.1;

// Diffuser: Edmund 63-224
diffuser_diameter = 12.5;
diffuser_thickness = 1.6;

// Cartridge seats
boss_height = 4;
socket_depth = 3;
spigot_length = 2.9;      // short of socket_depth so the flange lands first
socket_clearance = 0.4;   // on diameter
flange_thickness = 4;
insert_hole_diameter = 4.0; // provisional: confirm with a fit coupon
insert_hole_depth = 5;
screw_clearance_diameter = 3.4;

// Source cartridge (provisional MR8 envelope, cool fit check only)
lamp_diameter = 25.4;
lamp_clearance = 0.8;
source_spigot_diameter = 30;
source_body_diameter = 30;
source_height = 36;
source_flange_diameter = 44;
source_screw_radius = 19;

// Collector cartridge (provisional collimator diameter)
collimator_diameter = 12.7;
collimator_clearance = 0.5;
collector_spigot_diameter = 20;
collector_body_diameter = 20;
collector_length = 34;
collector_flange_diameter = 36;
collector_screw_radius = 14;

// Hinge: one shared axis, behind the jaws, at mid leaf gap
hinge_y = jaw_depth/2 + 5;
hinge_barrel_diameter = 9;
upper_knuckle_half = 18;
knuckle_side_clearance = 0.4;
lower_knuckle_outer = 30;
pin_diameter = 3.0;
pin_press_bore = 2.9;     // left lower knuckle retains the pin
pin_free_bore = 3.3;
pin_end_wall = 1.5;       // right lower knuckle is blind
pin_length = lower_knuckle_outer*2 - pin_end_wall - 0.5;

// Closure
magnet_diameter = 6.2;
magnet_depth = 3.2;
magnet_x = 22;
magnet_y = -jaw_depth/2 + 10;

// Hard stops: clear of magnet pockets, gasket and cartridge boss
stop_positions = [[-29,-18], [29,-18], [-29,14], [29,14]];
stop_diameter = 5;

open_angle = 30;
eps = 0.05;

lower_knuckle_inner = upper_knuckle_half + knuckle_side_clearance;

module rounded_box(size, r) {
    hull()
        for (x=[-size[0]/2+r, size[0]/2-r], y=[-size[1]/2+r, size[1]/2-r])
            translate([x,y,0]) cylinder(r=r, h=size[2]);
}

module x_cylinder(x0, x1, y, z, d) {
    translate([x0,y,z]) rotate([0,90,0]) cylinder(d=d, h=x1-x0);
}

// Barrel plus web back to the rear face of its own jaw
module knuckle(x0, x1, axis_z, web_z0) {
    hull() {
        x_cylinder(x0, x1, hinge_y, axis_z, hinge_barrel_diameter);
        translate([x0, jaw_depth/2-0.1, web_z0]) cube([x1-x0, 0.1, plate_thickness]);
    }
}

module gasket_pocket(z) {
    translate([0,optical_y,z])
        difference() {
            cylinder(d=gasket_outer_diameter+0.4, h=gasket_pocket_depth+eps);
            translate([0,0,-eps])
                cylinder(d=gasket_inner_diameter-0.4, h=gasket_pocket_depth+3*eps);
        }
}

module lower_jaw() {
    axis_z = closed_leaf_gap/2;
    boss_z = -plate_thickness - boss_height;
    difference() {
        union() {
            translate([0,0,-plate_thickness])
                rounded_box([jaw_width,jaw_depth,plate_thickness], corner_radius);
            translate([0,optical_y,boss_z])
                cylinder(d=collector_flange_diameter+4, h=boss_height+eps);
            for (p=stop_positions)
                translate([p[0],p[1],-eps]) cylinder(d=stop_diameter, h=closed_leaf_gap+eps);
            knuckle(-lower_knuckle_outer, -lower_knuckle_inner, axis_z, -plate_thickness);
            knuckle(lower_knuckle_inner, lower_knuckle_outer, axis_z, -plate_thickness);
        }

        // Optical aperture
        translate([0,optical_y,boss_z-eps])
            cylinder(d=aperture_diameter, h=plate_thickness+boss_height+2*eps);

        gasket_pocket(-gasket_pocket_depth);

        // Collector socket and insert holes, from the underside
        translate([0,optical_y,boss_z-eps])
            cylinder(d=collector_spigot_diameter+socket_clearance, h=socket_depth+eps);
        for (x=[-collector_screw_radius, collector_screw_radius])
            translate([x,optical_y,boss_z-eps])
                cylinder(d=insert_hole_diameter, h=insert_hole_depth+eps);

        for (x=[-magnet_x, magnet_x])
            translate([x,magnet_y,-magnet_depth])
                cylinder(d=magnet_diameter, h=magnet_depth+eps);

        // Hinge bores: press fit left, blind right
        x_cylinder(-lower_knuckle_outer-eps, -lower_knuckle_inner+eps, hinge_y, axis_z, pin_press_bore);
        x_cylinder(lower_knuckle_inner-eps, lower_knuckle_outer-pin_end_wall, hinge_y, axis_z, pin_free_bore);
    }
}

module upper_jaw() {
    axis_z = -closed_leaf_gap/2;
    boss_top = plate_thickness + boss_height;
    socket_floor = boss_top - socket_depth;
    difference() {
        union() {
            rounded_box([jaw_width,jaw_depth,plate_thickness], corner_radius);
            translate([0,optical_y,plate_thickness-eps])
                cylinder(d=source_flange_diameter+4, h=boss_height+eps);
            knuckle(-upper_knuckle_half, upper_knuckle_half, axis_z, 0);
            // Front thumb tab
            translate([0,-jaw_depth/2-5,0]) rounded_box([30,12,6], 3);
        }

        translate([0,optical_y,-eps])
            cylinder(d=aperture_diameter, h=boss_top+2*eps);

        gasket_pocket(-eps);

        // Source socket, with the diffuser seat below its floor
        translate([0,optical_y,socket_floor])
            cylinder(d=source_spigot_diameter+socket_clearance, h=socket_depth+eps);
        translate([0,optical_y,socket_floor-diffuser_thickness-0.1])
            cylinder(d=diffuser_diameter+0.4, h=diffuser_thickness+0.1+eps);
        for (x=[-source_screw_radius, source_screw_radius])
            translate([x,optical_y,boss_top-insert_hole_depth])
                cylinder(d=insert_hole_diameter, h=insert_hole_depth+eps);

        for (x=[-magnet_x, magnet_x])
            translate([x,magnet_y,-eps])
                cylinder(d=magnet_diameter, h=magnet_depth+eps);

        x_cylinder(-upper_knuckle_half-eps, upper_knuckle_half+eps, hinge_y, axis_z, pin_free_bore);
    }
}

module source_cartridge() {
    flange_z = spigot_length;
    difference() {
        union() {
            cylinder(d=source_spigot_diameter, h=spigot_length+eps);
            translate([0,0,flange_z]) cylinder(d=source_flange_diameter, h=flange_thickness);
            translate([0,0,flange_z]) cylinder(d=source_body_diameter, h=source_height);
        }
        // Output aperture through spigot and floor; spigot rim retains the diffuser
        translate([0,0,-eps]) cylinder(d=aperture_diameter, h=flange_z+3+2*eps);
        translate([0,0,flange_z+3])
            cylinder(d=lamp_diameter+lamp_clearance, h=source_height);
        for (a=[0:60:300])
            rotate([0,0,a]) translate([source_body_diameter/2-2,0,flange_z+source_height-9])
                cube([5,4,12], center=true);
        for (x=[-source_screw_radius, source_screw_radius])
            translate([x,0,flange_z-eps])
                cylinder(d=screw_clearance_diameter, h=flange_thickness+2*eps);
    }
}

module collector_cartridge() {
    flange_z = spigot_length;
    end_z = flange_z + collector_length;
    difference() {
        union() {
            cylinder(d=collector_spigot_diameter, h=spigot_length+eps);
            translate([0,0,flange_z]) cylinder(d=collector_flange_diameter, h=flange_thickness);
            translate([0,0,flange_z]) cylinder(d=collector_body_diameter, h=collector_length);
        }
        translate([0,0,-eps])
            cylinder(d=collimator_diameter+collimator_clearance, h=end_z+2*eps);
        for (x=[-collector_screw_radius, collector_screw_radius])
            translate([x,0,flange_z-eps])
                cylinder(d=screw_clearance_diameter, h=flange_thickness+2*eps);
        // M3 grub screw, self-tapped, through one wall
        translate([0,0,end_z-6]) rotate([90,0,0])
            cylinder(d=2.6, h=collector_body_diameter/2+1);
    }
}

module hinge_pin() {
    x_cylinder(-lower_knuckle_outer, -lower_knuckle_outer+pin_length, 0, 0, pin_diameter);
}

module gasket() {
    color([0.05,0.05,0.05])
    difference() {
        cylinder(d=gasket_outer_diameter, h=gasket_thickness);
        translate([0,0,-eps]) cylinder(d=gasket_inner_diameter, h=gasket_thickness+2*eps);
    }
}

// Places upper-jaw geometry in the assembly, rotated about the hinge axis
module upper_pose(angle=0, lift=0) {
    translate([0, hinge_y, closed_leaf_gap/2 + lift])
        rotate([-angle,0,0])
            translate([0, -hinge_y, -closed_leaf_gap/2])
                translate([0,0,closed_leaf_gap]) children();
}

// Gaskets are drawn uncompressed, so they overlap by design when closed
module assembly(angle=0, exploded=0) {
    color([0.12,0.15,0.16]) lower_jaw();
    translate([0,optical_y,-gasket_pocket_depth]) gasket();

    upper_pose(angle, exploded*20) {
        color([0.16,0.19,0.20]) upper_jaw();
        translate([0,optical_y,gasket_pocket_depth-gasket_thickness]) gasket();
        color([0.9,0.9,0.8,0.7])
            translate([0,optical_y,plate_thickness+boss_height-socket_depth-diffuser_thickness + exploded*10])
                cylinder(d=diffuser_diameter, h=diffuser_thickness);
        color([0.18,0.22,0.23])
            translate([0,optical_y,plate_thickness+boss_height-spigot_length + exploded*25])
                source_cartridge();
    }

    color([0.25,0.28,0.30])
        translate([0,optical_y,-plate_thickness-boss_height+spigot_length - exploded*20])
            rotate([180,0,0]) collector_cartridge();

    color("silver") translate([-exploded*40, hinge_y, closed_leaf_gap/2]) hinge_pin();
}

if (part == "none") {}
else if (part == "lower") lower_jaw();
else if (part == "upper") upper_jaw();
else if (part == "source") source_cartridge();
else if (part == "collector") collector_cartridge();
else if (part == "pin") hinge_pin();
else if (part == "gasket") gasket();
else if (part == "clash") intersection() { lower_jaw(); upper_pose() upper_jaw(); }
else if (part == "open") assembly(open_angle);
else if (part == "exploded") assembly(0,1);
else if (part == "section")
    difference() {
        assembly();
        translate([0,-100,-100]) cube([100,200,200]);
    }
else assembly();
