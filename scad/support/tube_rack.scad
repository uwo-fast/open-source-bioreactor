/**
 * @file support/tube_rack.scad
 * @brief A bench rack for conical centrifuge tubes, in blocks that key together, and a light sock
 * that goes on the tube
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * Each cell holds one tube on its own cone, so the tube centres itself and its tip stays clear of
 * the floor, with a drain under the tip. The bore follows the tube's taper with the same
 * clearance all the way up. A window, open at the top on the front face, shows the tube's label
 * and graduations and lets fingers reach the tube.
 *
 * A block is columns x rows cells on one plate (custom/bench_tile.scad). A cell takes as many grid
 * units as its holder and the tube's cap need, so a 15 mL cell is one unit and a 50 mL cell is two
 * by two, and blocks of either line up and key together. A single 15 mL cell is tall for its
 * footprint: key it to others, or print a block.
 *
 * For contents that must stay dark, print the sock in an opaque filament and set sleeved: the sock
 * covers the tube from its tip to under the cap, on the bench as well as in the rack, and a
 * sleeved cell takes the tube in its sock on a flat floor.
 *
 * The tube is designated by name from purchased/conical_tubes.scad, and a row missing a dimension
 * the rack needs fails naming it. Print the fit gauge before a full rack.
 *
 * DATUM: z = 0 is the underside of the plate.
 */

include <../purchased/conical_tubes.scad>;
use <../purchased/conical_tube.scad>;
use <../custom/bench_tile.scad>;

$fn = $preview ? 48 : 96;

/* [Tube] */

// the registered tube; this list mirrors purchased/conical_tubes.scad
tube_name = "VWR 50 mL"; // [VWR 15 mL, VWR 50 mL, Corning Falcon 352096, Corning Falcon 352070]

/* [Output] */

// a block of cells, the key that joins blocks, the fit gauge, or the light sock
part = "rack"; // [rack, key, fit_gauge, sock]
// cells across the block
columns = 2;
// cells front to back
rows = 1;

/* [Cell] */

// an open-topped window in the front face; a sleeved cell has none
window = true;
// take the tube in its light sock
sleeved = false;
// how much of the tube's length the holder covers
hold_fraction = 0.4;
// between the tube (or the sock) and the bore, per side
clearance = 0.4;
// holder wall
wall = 1.8;
// between two neighbouring caps
cap_gap = 1;
// kept under the tip once the tube has settled onto its cone
tip_margin = 1;
// hole through the floor under the tip; 0 for none
drain_diameter = 3;
// window width, as a fraction of the bore
window_fraction = 0.45;
// how far above the top of the cone the window starts
window_rise = 3;

/* [Light sock] */

// sock wall; print at least two perimeters of an opaque filament
sock_wall = 1;
// between the tube and the sock, per side
sock_clearance = 0.3;
// sock floor
sock_floor = 1.2;
// where the sock stops below the tube's rim, while the cap's skirt is not registered
sock_below_rim = 12;

/* [Display] */

// show the tubes in the rack, in preview
show_tubes = false;

module dummy() {
  // stop the customizer detection from here onwards
}

tube = conical_tube_by_name(tube_name);
assert(!is_undef(tube), str("no conical tube is registered as \"", tube_name, "\""));
assert(
  len(conical_tube_missing(tube)) == 0,
  str(tube_name, ": the rack needs the ", conical_tube_missing(tube), ", which the registry does not have; measure them")
);

u = bench_unit();
floor_z = bench_tile_height();
length = conical_tube_length(tube);
cone = conical_tube_cone_length(tube);
angle = conical_tube_cone_angle(tube);

// The light sock: a cup to just under the cap.
skirt = conical_tube_cap_skirt(tube);
sock_stop = is_undef(skirt) ? sock_below_rim : skirt + 1;
sock_id = conical_tube_top_od(tube) + 2 * sock_clearance;
sock_od = sock_id + 2 * sock_wall;
sock_height = sock_floor + length - sock_stop;

// A clearance c beside a cone of half angle a lets the tube sink c / tan(a) before the cone bears,
// so the tip sits that much, and a margin, above the floor.
settle = sleeved ? 0 : clearance / tan(angle);
tip_z = floor_z + (sleeved ? sock_floor : settle + tip_margin);
rest_z = tip_z - settle; // where the tube's tip comes to rest
height = tip_z + hold_fraction * length;
// The bore's diameter at height z above the tube's tip.
function bore(z) = sleeved ? sock_od + 2 * clearance : conical_tube_od(tube, z) + 2 * clearance;
holder_od = bore(height - tip_z) + 2 * wall;
cell_units = ceil(max(holder_od, conical_tube_cap_od(tube) + cap_gap) / u);
pitch = cell_units * u;

assert(holder_od <= pitch, "the holder is wider than its cell");
assert(hold_fraction > 0 && hold_fraction < 1, "hold_fraction is a fraction of the tube's length");
assert(drain_diameter < conical_tube_tip(tube), "the drain is wider than the tip, so the tip would drop into it");
assert(sock_stop < length - cone, "the sock stops below the top of the cone");

echo(str(
  "tube rack: ", tube_name, ", cone ", angle, " deg each side; ", cell_units, " x ", cell_units, " unit cell (",
  pitch, " mm); holder ", holder_od, " mm across and ", height, " mm tall, holding ", height - rest_z,
  " mm of the tube's ", length, sleeved ? " in its sock" : str(
    "; the tube settles ", settle, " mm onto its cone and keeps ", tip_margin, " mm under its tip"
  )
));
echo(str(
  "light sock: ", sock_id, " mm bore, ", sock_od, " mm outside, ", sock_height, " mm tall, stopping ", sock_stop,
  " mm under the rim", is_undef(skirt) ? "; the cap's skirt is not registered, so sock_below_rim sets that" : ""
));

module holder_void() {
  if (sleeved) {
    translate([0, 0, floor_z]) cylinder(d=bore(0), h=height);
  } else {
    // the bore, following the tube up from its tip
    zs = [0, cone, height - tip_z + 0.01];
    translate([0, 0, tip_z])
      rotate_extrude()
        polygon(concat([[0, zs[0]]], [for (z = zs) [bore(z) / 2, z]], [[0, zs[2]]]));
    // the space under the tip
    translate([0, 0, floor_z]) cylinder(d=bore(0), h=tip_z - floor_z + 0.01);
  }
  if (drain_diameter > 0)
    translate([0, 0, -0.01]) cylinder(d=drain_diameter, h=floor_z + 0.02);
  if (window && !sleeved) {
    w = window_fraction * bore(cone);
    bottom = tip_z + cone + window_rise;
    rotate([90, 0, 0])
      linear_extrude(holder_od)
        hull() {
          translate([0, bottom + w / 2]) circle(d=w);
          translate([-w / 2, height]) square([w, 1]);
        }
  }
}

function cell_centre(i, j) = [(i - (columns - 1) / 2) * pitch, (j - (rows - 1) / 2) * pitch];

module rack() {
  assert(columns >= 1 && rows >= 1);
  difference() {
    union() {
      bench_tile([columns, rows] * cell_units);
      for (i = [0:columns - 1], j = [0:rows - 1])
        translate(cell_centre(i, j)) cylinder(d=holder_od, h=height);
    }
    for (i = [0:columns - 1], j = [0:rows - 1])
      translate(cell_centre(i, j)) holder_void();
  }
  if ($preview && show_tubes)
    for (i = [0:columns - 1], j = [0:rows - 1])
      %translate([each cell_centre(i, j), rest_z]) conical_tube(tube);
}

// Three short bores, 0.2 mm under, at and over the cell's bore, at the bottom of the straight
// wall, from left to right.
module fit_gauge() {
  d = bore(cone);
  for (i = [-1:1])
    translate([i * (d + 2 * wall + 4), 0, 0])
      difference() {
        cylinder(d=d + 2 * wall, h=6);
        translate([0, 0, -0.01]) cylinder(d=d + i * 0.2, h=6.02);
      }
}

module sock() {
  difference() {
    cylinder(d=sock_od, h=sock_height);
    translate([0, 0, sock_floor]) cylinder(d=sock_id, h=sock_height);
  }
}

if (part == "rack") rack();
else if (part == "key") bench_key();
else if (part == "fit_gauge") fit_gauge();
else if (part == "sock") sock();
else assert(false, str("unknown part \"", part, "\""));
