/**
 * @file support/slide_clamp.scad
 * @brief A slide clamp for flexible tubing: a flat plate with a keyhole slot
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * The tube passes through the plate. In the round end of the slot it runs free; slide the plate
 * along the tube's side and the taper flattens the tube into the narrow end, which closes it. The
 * narrow end's width is the closing gap of the class's thinnest wall, so the closure is set by
 * the print, not by how hard the plate is pushed. Thread the tube through the round end before
 * fitting the tube's ends, or slip it in from the side through the slot's mouth if `open_end` is
 * set.
 *
 * The class is named from custom/tube_pinch.scad. Rendering reports the gap, how hard it squeezes
 * the class's thickest wall, and which of the line's tubes the class takes.
 *
 * DATUM: z = 0 is the underside of the plate; the slot runs along +x from the round end.
 */

include <../custom/tube_pinch.scad>;

$fn = $preview ? 48 : 96;

/* [Class] */

// the tube class; this list mirrors custom/tube_pinch.scad
class_name = "5-8.5 mm 1/16 wall"; // [5-8.5 mm 1/16 wall, 8-10 mm 3/32 wall, 12-15 mm 1/16 wall, 12-15 mm 3/32 wall]

/* [Plate] */

// plate thickness, the length of tube it closes on
thickness = 5;
// solid plate beside the slot
rail = 5;
// solid plate beyond each end of the slot
end = 5;
// added to the round end's diameter over the largest OD
clearance = 1;
// leave the round end open to the plate's edge, so the clamp fits onto a tube already in place
open_end = false;

module dummy() {
  // stop the customizer detection from here onwards
}

class = pinch_class_by_name(class_name);
assert(!is_undef(class), str("no tube class is registered as \"", class_name, "\""));

od = pinch_class_od(class);
wall = pinch_class_wall(class);
hole = od[1] + clearance;
gap = pinch_closed_gap(wall[0]);
// the taper flattens the tube over a run as long as the hole
taper = hole;
// the narrow end holds the whole flattened tube
closed_length = pinch_flat_width(od[1]) + 1;
slot_length = hole / 2 + taper + closed_length;
size = [hole / 2 + slot_length + 2 * end, hole + 2 * rail];

assert(gap > 0 && gap < hole, "the closing gap must be narrower than the round end");

echo(str(
  "slide clamp: ", class_name, ", ", od[0], "-", od[1], " mm OD in a ", hole, " mm round end; closes walls ", wall[0],
  "-", wall[1], " mm in a ", gap, " mm slot ", closed_length, " mm long, squeezing the thickest to ",
  gap / (2 * wall[1]), " of its two walls; takes ", pinch_class_covers(class)
));

module slot_2d() {
  hull() {
    circle(d=hole);
    translate([hole / 2 + taper, -gap / 2]) square([0.01, gap]);
  }
  translate([hole / 2 + taper, -gap / 2]) square([closed_length, gap]);
  if (open_end) translate([-size[0], -gap / 2]) square([size[0], gap]);
}

module plate_2d() {
  translate([-hole / 2 - end, -size[1] / 2])
    offset(r=2) offset(delta=-2) square(size);
}

linear_extrude(thickness)
  difference() {
    plate_2d();
    slot_2d();
  }
