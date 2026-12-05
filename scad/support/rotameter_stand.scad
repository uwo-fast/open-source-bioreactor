/**
 * @file support/rotameter_stand.scad
 * @brief A bench stand that holds the gas line's rotameter upright
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * A tapered block with rounded corners, cut by the meter's own drawing (purchased/gas_meter.scad)
 * grown by a clearance. The valve and the inlet are swept up through the top, so the meter drops
 * in from above, and their cuts run out through the sides, so the knob can be turned and the hose
 * reaches the inlet. The meter's rounded lower end seats on the floor of the cut.
 *
 * The meter's dimensions come from its registry row. Where the row has none (the face depth, the
 * knob, the inlet hex and the inlet's axis), this file supplies the value, and the render says
 * which. These are the values the printed stand was cut with, and it fits the bench meter.
 *
 * DATUM: z = 0 is the underside of the stand.
 */

include <../purchased/gas_meters.scad>;
use <../purchased/gas_meter.scad>;

$fn = 64;

/* [Meter] */

// the registered rotameter the stand holds
meter_name = "Dwyer RMB-51-SSV"; // [Dwyer RMB-51-SSV]

/* [Meter values the registry does not have] */

// depth of the clear face plate
face_depth = 10.5;
// valve knob diameter
knob_diameter = 25;
// valve knob length, out from the stem
knob_length = 18;
// length of the inlet hex
inlet_hex_length = 8;
// height of the inlet's axis above the centre of the rounded lower end; 0 is concentric
inlet_axis_offset = 0;
// what is fitted to the inlet (hose barb and clamp): diameter, and reach from the back face
inlet_fitting = [20, 30];

/* [Stand] */

// side of the stand's square footprint
base_size = 95;
// side of its square top
top_size = 50;
// corner radius of the footprint
base_corner_radius = 8;
// floor under the meter
floor_thickness = 5;
// how far up the meter the stand reaches, above the floor
engagement_height = 36;
// grown on every surface of the meter
clearance = 0.6;
// grown on the valve and the inlet, in addition to the clearance
hardware_clearance = 1.4;

/* [Display] */

// show the meter in the stand, in preview
show_meter = false;

module dummy() {
  // stop the customizer detection from here onwards
}

meter = gas_meter_by_name(meter_name);
assert(!is_undef(meter), str("no gas meter is registered as \"", meter_name, "\""));

height = floor_thickness + engagement_height;
seat_z = floor_thickness + clearance;

// Resolved as the drawing resolves them, for the checks and the report below.
face = gas_meter_or(gas_meter_face_depth(meter), face_depth, "face depth");
knob_d = gas_meter_or(gas_meter_knob_diameter(meter), knob_diameter, "knob diameter");
hex_length = gas_meter_or(gas_meter_inlet_hex_length(meter), inlet_hex_length, "inlet hex length");
inlet_z = gas_meter_or(gas_meter_inlet_height(meter), gas_meter_rear_radius(meter) + inlet_axis_offset, "inlet height");
valve_z = gas_meter_stem_height(meter) + gas_meter_stem_diameter(meter) / 2;

assert(base_size >= top_size, "the stand's top is wider than its footprint");
assert(
  top_size > max(gas_meter_body_width(meter), gas_meter_body_depth(meter)) + 2 * clearance,
  "the meter does not fit inside the stand's top"
);
assert(base_corner_radius > 0 && base_corner_radius < base_size / 2);
assert(floor_thickness > 0 && engagement_height > 0 && clearance >= 0 && hardware_clearance >= 0);
assert(
  valve_z >= max(knob_d, gas_meter_stem_diameter(meter)) / 2 + hardware_clearance,
  "the valve cut reaches through the floor"
);
assert(
  inlet_z >= max(inlet_fitting[0], gas_meter_inlet_hex(meter) / cos(30)) / 2 + hardware_clearance,
  "the inlet cut reaches through the floor"
);
assert(face > 0 && inlet_fitting[1] > hex_length);

echo(str(
  "rotameter stand: ", gas_meter_name(meter), ", ", engagement_height, " mm of it held; the stand supplies ",
  [
    for (
      f = [
        ["face depth", gas_meter_face_depth(meter)],
        ["knob diameter", gas_meter_knob_diameter(meter)],
        ["knob length", gas_meter_knob_length(meter)],
        ["inlet hex length", gas_meter_inlet_hex_length(meter)],
        ["inlet height", gas_meter_inlet_height(meter)],
      ]
    ) if (is_undef(f[1])) f[0],
  ],
  ", which the registry does not have"
));

module meter(c = 0, hc = 0, lift = 0, access = 0) {
  gas_meter_lower_end(
    meter, height=max(80, height + 10), face_depth=face_depth, knob=[knob_diameter, knob_length],
    inlet_hex_length=inlet_hex_length, inlet_height=inlet_z, inlet_fitting=inlet_fitting,
    clearance=c, hardware_clearance=hc, lift=lift, access=access
  );
}

module blank() {
  linear_extrude(height=height, scale=top_size / base_size, convexity=6)
    offset(r=base_corner_radius)
      square(base_size - 2 * base_corner_radius, center=true);
}

difference() {
  blank();
  translate([0, 0, seat_z])
    meter(c=clearance, hc=hardware_clearance, lift=height, access=base_size);
}

if ($preview && show_meter)
  %translate([0, 0, seat_z]) meter();
