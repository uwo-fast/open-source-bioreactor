// parameters for physical realization of sterile gas-line filters
// DO NOT FORMAT THIS FILE, as it is manually spaced out for readability

// A filter is registered by its pressure drop in kPa per L/min. The drop is linear because
// membrane flow at these pressures is viscous (Darcy).

//                              ["name"        part_no     slope  micron  area_cm2]

// Slope is MEASURED, AS AN UPPER BOUND, from a rotameter reading on the pump (2026-11-29).
// Cole-Parmer publish no curve. One ReSun 35W on the full line - the Dwyer RMB-51-SSV with its
// valve wide open, the 5011521 check valve, one 1594522, the 500 mL humidifier, and the riser to the
// loop with jar_10L sealed and full - held the meter at the top of its 2-20 SCFH scale, so it
// delivered at least 20 SCFH, 9.44 L/min. head() settles that pump at 9.44 L/min on this line with
// a slope of 1.509 at the 1 vvm settings; 1.50 is that rounded down, so the model still reaches
// 9.44. The flow was at least that, and the meter read at line pressure, where it reads under the
// standard flow, so the true slope is lower. The meter's open valve and its adapters, which the
// model does not carry, are inside it too.
gas_filter_cp_1594522        = ["Cole-Parmer 1594522", "1594522",  1.50,  0.2,    16.2    ];

gas_filters = [gas_filter_cp_1594522];

function gas_filter_name(type) = type[0];
function gas_filter_part_number(type) = type[1];
function gas_filter_drop_slope(type) = type[2]; // kPa per L/min
function gas_filter_micron(type) = type[3]; // absolute rating
function gas_filter_area(type) = type[4]; // cm2 of membrane

use <../utils/registries.scad>;
function gas_filter_by_name(name) = registry_by_name(gas_filters, name, "ssnnn");
