/**
 * @file gas_meter.scad
 * @brief The lower end of a registered rotameter, standing upright: the body, the valve on its
 * front face and the inlet fitting on its back
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * Front is -y, the body is centred on x and y, and z = 0 is the bottom of the body. The drawing
 * also cuts a stand: with a clearance it grows every surface, and with a lift it sweeps the valve
 * and the inlet straight up so the meter drops in from above. Where the row leaves a dimension
 * undef, the caller supplies one, and the stand reports that it did.
 */

use <gas_meters.scad>;

// The row's value, or the caller's where the row has none.
function gas_meter_or(registered, given, what) =
  let (v = is_undef(registered) ? given : registered)
  assert(!is_undef(v), str("gas meter: no ", what, " is registered, so the caller must give one"))
  v;

/**
 * @brief Draws, or cuts a stand for, a registered rotameter's lower end (see gas_meters.scad)
 * @param type Registered meter
 * @param height Height drawn; the body continues upward as its lower-end section
 * @param face_depth Face plate depth, where the row has none
 * @param knob [diameter, length] of the valve knob, where the row has none
 * @param inlet_hex_length Length of the inlet hex, where the row has none
 * @param inlet_height Height of the inlet's axis, where the row has none
 * @param inlet_fitting [diameter, reach from the back face] of what is fitted to the inlet (the
 *        hose barb and its clamp), or undef for the bare meter
 * @param clearance Grown on every surface
 * @param hardware_clearance Grown on the valve and the inlet, in addition
 * @param lift Height the valve and the inlet are swept up through
 * @param access Length the knob and the inlet fitting are extended outward through
 */
module gas_meter_lower_end(
  type,
  height = 80,
  face_depth = undef,
  knob = [undef, undef],
  inlet_hex_length = undef,
  inlet_height = undef,
  inlet_fitting = undef,
  clearance = 0,
  hardware_clearance = 0,
  lift = 0,
  access = 0
) {
  width = gas_meter_body_width(type);
  depth = gas_meter_body_depth(type);
  rear_width = gas_meter_rear_width(type);
  rear_radius = gas_meter_rear_radius(type);
  face = gas_meter_or(gas_meter_face_depth(type), face_depth, "face depth");
  stem_d = gas_meter_stem_diameter(type);
  stem_length = gas_meter_stem_length(type);
  knob_d = gas_meter_or(gas_meter_knob_diameter(type), knob[0], "knob diameter");
  knob_length = gas_meter_or(gas_meter_knob_length(type), knob[1], "knob length");
  hex_length = gas_meter_or(gas_meter_inlet_hex_length(type), inlet_hex_length, "inlet hex length");
  inlet_z = gas_meter_or(gas_meter_inlet_height(type), inlet_height, "inlet height");
  assert(rear_radius > 0 && 2 * rear_radius <= rear_width, "gas meter: the rear radius does not fit the rear width");
  assert(depth > face && face > 0, "gas meter: the face plate must be thinner than the body");

  front = -depth / 2;
  rear = depth / 2;
  valve_z = gas_meter_stem_height(type) + stem_d / 2;
  c = clearance;
  hc = c + hardware_clearance;

  // A cylinder along y, swept up by sweep so a cut stays open above it.
  module axial(d, y, len, dir = 1, sweep = 0, n = 64, z0 = valve_z) {
    hull() for (z = [z0, z0 + sweep])
      translate([0, y, z]) rotate([-90 * dir, 0, 0])
          cylinder(d=d, h=len, $fn=n);
  }

  // face plate, full width and full height
  translate([-width / 2 - c, front - c, -c])
    cube([width + 2 * c, face + 2 * c, height + 2 * c]);
  // rear block, its lower end rounded and its bottom on z = 0
  hull() for (x = [-(rear_width / 2 - rear_radius), rear_width / 2 - rear_radius])
    for (z = [rear_radius, height - rear_radius])
      translate([x, front + face - c, z])
        rotate([-90, 0, 0]) cylinder(r=rear_radius + c, h=depth - face + 2 * c, $fn=64);
  // valve stem and knob
  axial(stem_d + 2 * hc, front + hc, stem_length + 2 * hc, -1, lift);
  axial(knob_d + 2 * hc, front - stem_length + hc, knob_length + 2 * hc + access, -1, lift);
  // inlet hex, drawn as a hex and cut as its round envelope, which clears the corners
  hex_d = gas_meter_inlet_hex(type) / cos(30);
  axial(hex_d + 2 * hc, rear - hc, hex_length + 2 * hc, 1, lift, (lift > 0 || hc > 0) ? 64 : 6, z0=inlet_z);
  if (!is_undef(inlet_fitting))
    axial(
      inlet_fitting[0] + 2 * hc, rear + hex_length - hc,
      inlet_fitting[1] - hex_length + 2 * hc + access, 1, lift, z0=inlet_z
    );
}
