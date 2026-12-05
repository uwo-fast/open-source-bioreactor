// parameters for physical realization of gas flow meters
// DO NOT FORMAT THIS FILE, as it is manually spaced out for readability

// A rotameter is registered by the scale printed on it, in the unit printed on it, and the
// accuracy its maker states as a fraction of full scale. valve is true where the meter carries its
// own metering valve, so the line needs no separate throttle.

// The last three fields describe the meter's lower end, which is what a stand holds: the body, the
// valve on its front face and the inlet fitting on its back. The meter stands upright with its
// valve toward -y, and every height is from the bottom of the body. A value nobody has measured is
// undef, and a stand supplies its own clearance for it.
//
// body  [width, depth, rear width, rear bottom radius, face depth]: the clear acrylic is a full
//       width face plate on a narrower rear block, whose lower end is rounded at that radius.
// valve [stem diameter, stem underside height, stem length, knob diameter, knob length]
// inlet [hex across flats, hex length, axis height]

//                              ["name"             part_no       unit    scale     accuracy  valve
//                               body                                    valve                               inlet]

// Dwyer Rate-Master RMB-51-SSV, from Global Test Supply's listing (read 2026-11-29): 2-20 SCFH of
// air, +/-3 % of full scale, a stainless steel metering valve at its inlet (bottom), 100 psi and
// 130 F, 1/4 in connections on the RMB body. The lower end was measured with calipers on the bench
// meter for its stand; the face depth, the knob, the hex length and the inlet's axis were not.
gas_meter_dwyer_rmb_51_ssv     = ["Dwyer RMB-51-SSV", "RMB-51-SSV", "SCFH", [2, 20],  0.03,     true,
                                  [37.95, 37.98, 32.19, 16.02, undef],  [17.53, 10.30, 10.00, undef, undef], [13.19, undef, undef]];

gas_meters = [gas_meter_dwyer_rmb_51_ssv];

function gas_meter_name(type) = type[0];
function gas_meter_part_number(type) = type[1];
function gas_meter_unit(type) = type[2]; // "SCFH" or "L/min", as printed on the scale
function gas_meter_scale(type) = type[3]; // [low, high] in that unit
function gas_meter_accuracy(type) = type[4]; // fraction of full scale
function gas_meter_has_valve(type) = type[5];
function gas_meter_body_width(type) = type[6][0];
function gas_meter_body_depth(type) = type[6][1];
function gas_meter_rear_width(type) = type[6][2];
function gas_meter_rear_radius(type) = type[6][3];
function gas_meter_face_depth(type) = type[6][4];
function gas_meter_stem_diameter(type) = type[7][0];
function gas_meter_stem_height(type) = type[7][1]; // its underside
function gas_meter_stem_length(type) = type[7][2];
function gas_meter_knob_diameter(type) = type[7][3];
function gas_meter_knob_length(type) = type[7][4];
function gas_meter_inlet_hex(type) = type[8][0]; // across flats
function gas_meter_inlet_hex_length(type) = type[8][1];
function gas_meter_inlet_height(type) = type[8][2]; // of its axis

use <../utils/gas_supply.scad>;
// L/min per unit of the scale.
function gas_meter_lpm_per_unit(type) =
  gas_meter_unit(type) == "SCFH" ? gas_lpm_per_scfh()
  : assert(gas_meter_unit(type) == "L/min", str(gas_meter_name(type), ": no conversion for a scale in ", gas_meter_unit(type)))
    1;
function gas_meter_scale_lpm(type) = gas_meter_scale(type) * gas_meter_lpm_per_unit(type);

use <../utils/registries.scad>;
function gas_meter_by_name(name) = registry_by_name(gas_meters, name, "ssslnblll");
